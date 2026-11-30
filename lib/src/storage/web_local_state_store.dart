/// Browser `window.localStorage` implementation of [LocalStateStore].
///
/// Import this file only from web entrypoints (`lib/main.dart`) so VM tests
/// never import `package:web`.
library;

import 'dart:convert';

import 'package:web/web.dart' as web;

import '../domain/envelope_validator.dart';
import '../domain/history_seed_catalog.dart';
import '../domain/models.dart';
import 'local_state_store.dart';

/// Persists [UserState] under origin-isolated `history_job_finder_v1_` keys
/// and validates stored JSON through [validateHistoryEnvelope].
class WebLocalStateStore implements LocalStateStore {
  const WebLocalStateStore();

  /// Primary persisted state key isolated on shared `github.io` origin.
  static const String stateKey = 'history_job_finder_v1_state';

  /// Backup key holding raw malformed JSON if a corrupt read ever occurs.
  static const String corruptBackupKey = 'history_job_finder_v1_corrupt_backup';

  @override
  Future<StateLoadResult> load() async {
    final String? raw;
    try {
      raw = web.window.localStorage.getItem(stateKey);
    } on Object catch (error) {
      return LoadUnavailable('Browser storage unavailable: $error');
    }
    if (raw == null || raw.trim().isEmpty) {
      return const LoadEmpty();
    }
    return _decodeStoredJson(raw);
  }

  @override
  Future<StateSaveResult> save(UserState state) async {
    final payload = jsonEncode(state.toJson(includePersonalEdits: true));
    try {
      web.window.localStorage.setItem(stateKey, payload);
      return const SaveOk();
    } on Object catch (error) {
      final text = error.toString().toLowerCase();
      if (text.contains('quota')) {
        return const SaveQuotaExceeded();
      }
      return SaveUnavailable('Could not write browser storage: $error');
    }
  }

  @override
  Future<bool> saveCorruptBackupIfEmpty(String rawJson) async {
    if (rawJson.isEmpty) return false;
    try {
      final existing = web.window.localStorage.getItem(corruptBackupKey);
      if (existing == null || existing.isEmpty) {
        web.window.localStorage.setItem(corruptBackupKey, rawJson);
      }
      return true;
    } on Object {
      return false;
    }
  }

  @override
  Future<void> clearState() async {
    try {
      web.window.localStorage.removeItem(stateKey);
    } on Object {
      // Ignore storage removal errors during reset.
    }
  }

  StateLoadResult _decodeStoredJson(String raw) {
    final validated = validateHistoryEnvelope(
      raw,
      requiredPayloadKey: 'rx',
      expectMap: true,
    );
    return switch (validated) {
      DecodeOk<Map<String, dynamic>>(:final value) => LoadOk(
        UserState.fromJson(
          value,
          trackDefaults: HistorySeedCatalog.trackDefaults,
        ),
      ),
      DecodeErr<Map<String, dynamic>>(
        kind: CodecErrorKind.unsupportedVersion,
        :final foundVersion,
      ) =>
        LoadUnsupportedVersion(
          foundVersion: foundVersion ?? (kCurrentSchemaVersion + 1),
          rawJson: raw,
        ),
      DecodeErr<Map<String, dynamic>>() => LoadCorrupt(rawJson: raw),
    };
  }
}
