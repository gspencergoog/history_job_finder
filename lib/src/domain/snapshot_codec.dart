/// Compressed URL-hash and JSON snapshot codec with strict size bounds and
/// History domain guarding.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'envelope_validator.dart';
import 'history_seed_catalog.dart';
import 'models.dart';

export 'envelope_validator.dart'
    show DecodeErr, DecodeOk, DecodeResult, kMaxPayloadBytes;

/// Result of encoding a state or role bundle into a URL fragment.
sealed class EncodeResult {
  const EncodeResult();
}

/// Encoding fit within [DefaultSnapshotCodec.maxUrlFragmentChars].
final class EncodeUrlOk extends EncodeResult {
  const EncodeUrlOk(this.hashFragment);

  /// Encoded hash fragment starting with `#s=` or `#b=`.
  final String hashFragment;
}

/// Encoded URL exceeded [DefaultSnapshotCodec.maxUrlFragmentChars].
final class EncodeOverflowToJson extends EncodeResult {
  const EncodeOverflowToJson({
    required this.jsonFallback,
    required this.encodedChars,
  });

  /// Canonical JSON fallback for clipboard copy or `.json` file export.
  final String jsonFallback;

  /// Length of the encoded URL fragment that exceeded the limit.
  final int encodedChars;
}

/// Wire contract for URL-hash snapshots (`#s=`), role bundles (`#b=`),
/// and clipboard/email JSON blobs.
abstract interface class SnapshotCodec {
  EncodeResult encodeSnapshot(
    UserState state, {
    bool includePersonalEdits = false,
  });

  DecodeResult<UserState> decodeSnapshot(String hashPayload);

  EncodeResult encodeBundle(RoleBundle bundle);

  DecodeResult<RoleBundle> decodeBundle(String hashPayload);

  String encodeJson(
    UserState state, {
    bool includePersonalEdits = false,
    bool pretty = true,
  });

  DecodeResult<UserState> decodeJson(String rawText);
}

/// Default zlib + unpadded base64url + JSON codec using `package:archive`
/// bounded inflation (`maxOutputSize: 262144`) and [validateHistoryEnvelope].
class DefaultSnapshotCodec implements SnapshotCodec {
  const DefaultSnapshotCodec();

  /// Maximum encoded `#s=` or `#b=` fragment length before falling back to JSON.
  static const int maxUrlFragmentChars = 2000;

  /// Pre-decode character ceiling on incoming raw URL hash strings.
  static const int maxIncomingHashChars = 4096;

  /// Hard byte limit for inflated zlib payloads and raw JSON strings (256 KB).
  static const int maxPayloadBytes = kMaxPayloadBytes;

  static const String snapshotPrefix = '#s=';
  static const String bundlePrefix = '#b=';

  @override
  EncodeResult encodeSnapshot(
    UserState state, {
    bool includePersonalEdits = false,
  }) {
    final compactJson = encodeJson(
      state,
      includePersonalEdits: includePersonalEdits,
      pretty: false,
    );
    return _encodeToHash(
      prefix: snapshotPrefix,
      compactJson: compactJson,
      prettyFallbackJson: encodeJson(
        state,
        includePersonalEdits: includePersonalEdits,
        pretty: true,
      ),
    );
  }

  @override
  DecodeResult<UserState> decodeSnapshot(String hashPayload) {
    final inflated = _decodeHashPayload(hashPayload, prefix: snapshotPrefix);
    return switch (inflated) {
      DecodeErr<String>(:final kind, :final message, :final foundVersion) =>
        DecodeErr<UserState>(kind, message, foundVersion: foundVersion),
      DecodeOk<String>(:final value) => decodeJson(value),
    };
  }

  @override
  EncodeResult encodeBundle(RoleBundle bundle) {
    final compact = jsonEncode(bundle.toJson());
    final pretty = const JsonEncoder.withIndent('  ').convert(bundle.toJson());
    return _encodeToHash(
      prefix: bundlePrefix,
      compactJson: compact,
      prettyFallbackJson: pretty,
    );
  }

  @override
  DecodeResult<RoleBundle> decodeBundle(String hashPayload) {
    final inflated = _decodeHashPayload(hashPayload, prefix: bundlePrefix);
    return switch (inflated) {
      DecodeErr<String>(:final kind, :final message, :final foundVersion) =>
        DecodeErr<RoleBundle>(kind, message, foundVersion: foundVersion),
      DecodeOk<String>(:final value) => _parseBundleJson(value),
    };
  }

  @override
  String encodeJson(
    UserState state, {
    bool includePersonalEdits = false,
    bool pretty = true,
  }) {
    final map = state.toJson(includePersonalEdits: includePersonalEdits);
    if (pretty) {
      return const JsonEncoder.withIndent('  ').convert(map);
    }
    return jsonEncode(map);
  }

  @override
  DecodeResult<UserState> decodeJson(String rawText) {
    final cleaned = _stripCodeFences(rawText);
    if (cleaned.isEmpty) {
      return const DecodeErr<UserState>(
        CodecErrorKind.invalidJson,
        'Input is empty. Paste a History Job Explorer JSON snapshot to inspect it.',
      );
    }
    final validated = validateHistoryEnvelope(
      cleaned,
      requiredPayloadKey: 'rx',
      expectMap: true,
    );
    return switch (validated) {
      DecodeErr<Map<String, dynamic>>(
        :final kind,
        :final message,
        :final foundVersion,
      ) =>
        DecodeErr<UserState>(kind, message, foundVersion: foundVersion),
      DecodeOk<Map<String, dynamic>>(:final value) => DecodeOk<UserState>(
        UserState.fromJson(
          value,
          trackDefaults: HistorySeedCatalog.trackDefaults,
        ),
      ),
    };
  }

  EncodeResult _encodeToHash({
    required String prefix,
    required String compactJson,
    required String prettyFallbackJson,
  }) {
    final utf8Bytes = utf8.encode(compactJson);
    final compressed = const ZLibEncoder().encodeBytes(utf8Bytes);
    final encoded = base64UrlEncode(compressed).replaceAll('=', '');
    final fragment = '$prefix$encoded';
    if (fragment.length > maxUrlFragmentChars) {
      return EncodeOverflowToJson(
        jsonFallback: prettyFallbackJson,
        encodedChars: fragment.length,
      );
    }
    return EncodeUrlOk(fragment);
  }

  DecodeResult<String> _decodeHashPayload(
    String rawFragment, {
    required String prefix,
  }) {
    final trimmed = rawFragment.trim();
    if (trimmed.length > maxIncomingHashChars) {
      return const DecodeErr<String>(
        CodecErrorKind.payloadTooLarge,
        'Shared URL fragment exceeds the 4,096-character limit.',
      );
    }
    final token = trimmed.startsWith(prefix)
        ? trimmed.substring(prefix.length)
        : trimmed;
    if (token.isEmpty) {
      return const DecodeErr<String>(
        CodecErrorKind.invalidEncoding,
        'Shared link payload is empty.',
      );
    }
    final Uint8List compressed;
    try {
      compressed = base64Url.decode(base64Url.normalize(token));
    } on FormatException {
      return const DecodeErr<String>(
        CodecErrorKind.invalidEncoding,
        'Shared link appears truncated or invalid.',
      );
    }
    return _inflatePayload(compressed);
  }

  DecodeResult<String> _inflatePayload(Uint8List compressed) {
    try {
      final inflated = const ZLibDecoder().decodeBytes(
        compressed,
        verify: true,
        throwOnError: true,
        maxOutputSize: maxPayloadBytes,
      );
      return DecodeOk<String>(utf8.decode(inflated));
    } on ArchiveLimitException {
      return const DecodeErr<String>(
        CodecErrorKind.payloadTooLarge,
        'Shared payload exceeds the 256 KB decompressed limit.',
      );
    } on Object {
      return const DecodeErr<String>(
        CodecErrorKind.invalidEncoding,
        'Shared link data is corrupted and could not be decompressed.',
      );
    }
  }

  DecodeResult<RoleBundle> _parseBundleJson(String rawJson) {
    final validated = validateHistoryEnvelope(
      rawJson,
      requiredPayloadKey: 'ro',
      expectMap: false,
    );
    return switch (validated) {
      DecodeErr<Map<String, dynamic>>(
        :final kind,
        :final message,
        :final foundVersion,
      ) =>
        DecodeErr<RoleBundle>(kind, message, foundVersion: foundVersion),
      DecodeOk<Map<String, dynamic>>(:final value) => DecodeOk<RoleBundle>(
        RoleBundle.fromJson(
          value,
          trackDefaults: HistorySeedCatalog.trackDefaults,
        ),
      ),
    };
  }

  String _stripCodeFences(String rawText) {
    var trimmed = rawText.trim();
    if (!trimmed.startsWith('```')) return trimmed;
    final firstNewline = trimmed.indexOf('\n');
    if (firstNewline == -1) return trimmed;
    trimmed = trimmed.substring(firstNewline + 1);
    if (trimmed.endsWith('```')) {
      trimmed = trimmed.substring(0, trimmed.length - 3);
    }
    return trimmed.trim();
  }
}
