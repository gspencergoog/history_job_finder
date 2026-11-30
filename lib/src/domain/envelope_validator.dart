/// Shared JSON envelope validation for History Job Explorer snapshots, bundles,
/// and `localStorage` persistence.
///
/// Enforces strict validation precedence:
/// 1. UTF-8 byte cap (`262,144` bytes) -> [CodecErrorKind.payloadTooLarge]
/// 2. Valid JSON object map -> [CodecErrorKind.invalidJson]
/// 3. Domain match (`dm == 'history'`) -> [CodecErrorKind.wrongDomain]
/// 4. Schema version (`sv == 1`) -> [CodecErrorKind.unsupportedVersion] /
///    [CodecErrorKind.invalidJson]
/// 5. Required payload key type (`rx` Map or `ro` List) ->
///    [CodecErrorKind.invalidJson]
library;

import 'dart:convert';

import 'models.dart';

/// Hard UTF-8 byte ceiling for raw JSON payloads and inflated zlib streams.
const int kMaxPayloadBytes = 262144;

/// Typed result of decoding a URL fragment, clipboard JSON, or stored payload.
sealed class DecodeResult<T> {
  const DecodeResult();
}

/// Decoding succeeded and produced a validated [value].
final class DecodeOk<T> extends DecodeResult<T> {
  const DecodeOk(this.value);

  final T value;
}

/// Decoding failed with a structured [kind], user-facing [message], and
/// optional [foundVersion] when [kind] is [CodecErrorKind.unsupportedVersion].
final class DecodeErr<T> extends DecodeResult<T> {
  const DecodeErr(this.kind, this.message, {this.foundVersion});

  final CodecErrorKind kind;
  final String message;
  final int? foundVersion;
}

/// Validates [rawJson] against the History Job Explorer v1 wire envelope.
///
/// Both [DefaultSnapshotCodec] and `WebLocalStateStore` call this single
/// validator so domain-tag checks, version guards, and payload-type checks
/// cannot drift.
DecodeResult<Map<String, dynamic>> validateHistoryEnvelope(
  String rawJson, {
  required String requiredPayloadKey,
  required bool expectMap,
}) {
  if (utf8.encode(rawJson).length > kMaxPayloadBytes) {
    return const DecodeErr<Map<String, dynamic>>(
      CodecErrorKind.payloadTooLarge,
      'Snapshot exceeds the 256 KB size limit.',
    );
  }

  final mapResult = _parseJsonMap(rawJson);
  if (mapResult is DecodeErr<Map<String, dynamic>>) return mapResult;
  final map = (mapResult as DecodeOk<Map<String, dynamic>>).value;

  final domainError = _validateDomainTag(map);
  if (domainError != null) return domainError;

  final versionError = _validateSchemaVersion(map);
  if (versionError != null) return versionError;

  final payloadError = _validatePayloadKey(
    map,
    requiredPayloadKey: requiredPayloadKey,
    expectMap: expectMap,
  );
  if (payloadError != null) return payloadError;

  return DecodeOk<Map<String, dynamic>>(map);
}

DecodeResult<Map<String, dynamic>> _parseJsonMap(String rawJson) {
  try {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map) {
      return const DecodeErr<Map<String, dynamic>>(
        CodecErrorKind.invalidJson,
        'Expected a JSON object.',
      );
    }
    final map = <String, dynamic>{
      for (final entry in decoded.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };
    return DecodeOk<Map<String, dynamic>>(map);
  } on FormatException {
    return const DecodeErr<Map<String, dynamic>>(
      CodecErrorKind.invalidJson,
      'JSON could not be parsed. Check that the entire block was copied.',
    );
  }
}

DecodeErr<Map<String, dynamic>>? _validateDomainTag(Map<String, dynamic> map) {
  final dm = map['dm'];
  if (dm == kHistoryDomainId) return null;
  if (dm == null) {
    return const DecodeErr<Map<String, dynamic>>(
      CodecErrorKind.wrongDomain,
      'This snapshot is missing the History Job Explorer domain tag '
      '("dm": "history") and may be from another app.',
    );
  }
  return DecodeErr<Map<String, dynamic>>(
    CodecErrorKind.wrongDomain,
    'This snapshot belongs to domain "$dm", not History Job Explorer '
    '("$kHistoryDomainId").',
  );
}

DecodeErr<Map<String, dynamic>>? _validateSchemaVersion(
  Map<String, dynamic> map,
) {
  final sv = map['sv'];
  if (sv is! int) {
    return const DecodeErr<Map<String, dynamic>>(
      CodecErrorKind.invalidJson,
      'Missing or invalid schemaVersion ("sv").',
    );
  }
  if (sv > kCurrentSchemaVersion) {
    return DecodeErr<Map<String, dynamic>>(
      CodecErrorKind.unsupportedVersion,
      'This snapshot uses schema v$sv, which requires a newer version of '
      'History Job Explorer.',
      foundVersion: sv,
    );
  }
  if (sv < 1) {
    return DecodeErr<Map<String, dynamic>>(
      CodecErrorKind.unsupportedVersion,
      'Unsupported schema version v$sv.',
      foundVersion: sv,
    );
  }
  return null;
}

DecodeErr<Map<String, dynamic>>? _validatePayloadKey(
  Map<String, dynamic> map, {
  required String requiredPayloadKey,
  required bool expectMap,
}) {
  final payload = map[requiredPayloadKey];
  if (expectMap && payload is! Map) {
    return DecodeErr<Map<String, dynamic>>(
      CodecErrorKind.invalidJson,
      'Missing or invalid "$requiredPayloadKey" object. '
      'Check that you pasted a snapshot rather than a role bundle.',
    );
  }
  if (!expectMap && payload is! List) {
    return DecodeErr<Map<String, dynamic>>(
      CodecErrorKind.invalidJson,
      'Missing or invalid "$requiredPayloadKey" list in role bundle.',
    );
  }
  return null;
}
