/// Single-writer application state controller constructed via explicit DI.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/history_seed_catalog.dart';
import '../domain/models.dart';
import '../domain/preference_decoder.dart';
import '../domain/snapshot_codec.dart';
import '../storage/local_state_store.dart';
import '../storage/url_fragment_adapter.dart';

/// Active top-level interaction mode tracked orthogonally from [StorageHealth].
enum AppViewMode { interactive, snapshotViewer, bundleImportPrompt }

class _UndoVerdictEntry {
  const _UndoVerdictEntry({
    required this.roleId,
    required this.previousReaction,
    required this.previousDeckIndex,
  });

  final String roleId;
  final RoleReaction previousReaction;
  final int previousDeckIndex;
}

/// Owns all mutations to [UserState], storage health, snapshot viewing,
/// custom role bundles, and preference decoding.
class AppController extends ChangeNotifier {
  AppController({
    required this._store,
    required this._urlFragmentAdapter,
    this._codec = const DefaultSnapshotCodec(),
    this._decoder = const PreferenceDecoder(),
    this._catalog = HistorySeedCatalog.instance,
  });

  /// Validation bounds shared with custom-role intake forms.
  static const int maxTitleChars = 120;
  static const int maxCompanyChars = 80;
  static const int maxLocationChars = 80;
  static const int maxSalaryRangeChars = 40;
  static const int maxDutyBullets = 6;
  static const int maxBulletChars = 180;

  /// Returns `true` when [rawUrl] is a valid `http://` or `https://` URL
  /// with a host and no parentheses (matching seed catalog safety rules).
  static bool isValidPortalUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return false;
    if (trimmed.contains('(') || trimmed.contains(')')) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;
    final schemeOk = uri.scheme == 'https' || uri.scheme == 'http';
    return schemeOk && uri.host.isNotEmpty;
  }

  LocalStateStore _store;
  final UrlFragmentAdapter _urlFragmentAdapter;
  final SnapshotCodec _codec;
  final PreferenceDecoder _decoder;
  final HistorySeedCatalog _catalog;

  StreamSubscription<String>? _fragmentSub;
  UserState _localState = UserState.empty();
  UserState? _viewedSnapshot;
  RoleBundle? _pendingBundle;
  StorageHealth _storageHealth = StorageHealth.normal;
  AppViewMode _viewMode = AppViewMode.interactive;
  String? _rawCorruptOrFutureJson;
  bool _corruptBackupSaved = false;
  int? _unsupportedFoundVersion;
  String? _statusNotice;
  int _currentDeckIndex = 0;
  bool _tapHintDismissed = false;
  bool _initialized = false;
  _UndoVerdictEntry? _lastUndo;

  /// Bundled anonymous History seed catalog.
  HistorySeedCatalog get catalog => _catalog;

  /// Active codec used for `#s=`, `#b=`, and clipboard JSON export/import.
  SnapshotCodec get codec => _codec;

  /// Whether [initialize] has completed.
  bool get isInitialized => _initialized;

  /// Current storage health (orthogonal to [viewMode]).
  StorageHealth get storageHealth => _storageHealth;

  /// Current active view mode.
  AppViewMode get viewMode => _viewMode;

  /// True while inspecting a shared `#s=` or pasted JSON snapshot read-only.
  bool get isViewingSnapshot => _viewMode == AppViewMode.snapshotViewer;

  /// Whether local persistence is unlocked for writes.
  ///
  /// Returns `false` during both [StorageHealth.corruptBackupReady] and
  /// [StorageHealth.unsupportedFutureVersion] so local data is never
  /// overwritten while storage is in a recovery or future-version state.
  bool get canMutateLocal =>
      _storageHealth != StorageHealth.corruptBackupReady &&
      _storageHealth != StorageHealth.unsupportedFutureVersion;

  /// Whether interactive editing of the currently displayed state is permitted.
  bool get canEditActive => !isViewingSnapshot && canMutateLocal;

  /// Whether a corrupt-storage backup was written to `localStorage`.
  bool get corruptBackupSaved => _corruptBackupSaved;

  /// The state currently rendered by UI views (snapshot if viewing, else local).
  UserState get activeState => _viewedSnapshot ?? _localState;

  /// Local persisted state (untouched while inspecting a snapshot).
  UserState get localState => _localState;

  /// Pending `#b=` bundle awaiting user confirmation.
  RoleBundle? get pendingBundle => _pendingBundle;

  /// Raw stored JSON preserved in memory when corrupt or future-version occurs.
  String? get recoveryRawJson => _rawCorruptOrFutureJson;

  /// Newer schema version discovered in storage when [storageHealth] is
  /// [StorageHealth.unsupportedFutureVersion].
  int? get unsupportedFoundVersion => _unsupportedFoundVersion;

  /// Latest non-fatal notice for snackbars or inline feedback.
  String? get statusNotice => _statusNotice;

  /// Active role card index inside `TastingDeckView`.
  int get currentDeckIndex => _currentDeckIndex;

  /// Whether the first-card statement-chip tap hint was dismissed.
  bool get tapHintDismissed => _tapHintDismissed;

  /// Whether a previous verdict change can be undone.
  bool get canUndo => canEditActive && _lastUndo != null;

  /// Combined seeded + custom roles visible in the active state.
  List<RoleEntry> get allRoles => List<RoleEntry>.unmodifiable(<RoleEntry>[
    ..._catalog.roles,
    ...activeState.customRoles,
  ]);

  /// Computed 5-axis profile, ranked tracks, and non-axis guardrails.
  PreferenceProfile get profile =>
      _decoder.decode(allRoles, activeState.reactions);

  /// Loads persisted state, inspects any initial `#s=` or `#b=` fragment,
  /// and subscribes to in-session `hashchange` updates.
  Future<void> initialize() async {
    if (_initialized) return;
    await _loadInitialStorage();
    _handleIncomingFragment(_urlFragmentAdapter.currentFragment());
    _fragmentSub = _urlFragmentAdapter.onFragmentChanged().listen(
      _handleIncomingFragment,
    );
    _selectFirstUnratedIndex();
    _initialized = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _fragmentSub?.cancel();
    super.dispose();
  }

  /// Clears [statusNotice] after the UI displays it.
  void clearStatusNotice() {
    if (_statusNotice == null) return;
    _statusNotice = null;
    notifyListeners();
  }

  /// Dismisses the first-card chip tap hint.
  void dismissTapHint() {
    if (_tapHintDismissed) return;
    _tapHintDismissed = true;
    notifyListeners();
  }

  /// Moves the Tasting Deck to [index] clamped within [allRoles].
  void setDeckIndex(int index) {
    final roles = allRoles;
    if (roles.isEmpty) return;
    final clamped = index.clamp(0, roles.length - 1);
    if (clamped == _currentDeckIndex) return;
    _currentDeckIndex = clamped;
    notifyListeners();
  }

  /// Moves the Tasting Deck to the role matching [roleId], if present.
  void openRoleInDeck(String roleId) {
    final index = allRoles.indexWhere((r) => r.id == roleId);
    if (index >= 0) {
      setDeckIndex(index);
    }
  }

  /// Advances the Tasting Deck by one card.
  void nextCard() => setDeckIndex(_currentDeckIndex + 1);

  /// Moves the Tasting Deck back by one card.
  void previousCard() => setDeckIndex(_currentDeckIndex - 1);

  /// Returns the reaction recorded for [roleId] in [activeState].
  RoleReaction reactionFor(String roleId) =>
      activeState.reactions[roleId] ?? const RoleReaction();

  /// Sets [verdict] for [roleId] without auto-advancing the card.
  Future<void> setVerdict(String roleId, ReactionVerdict verdict) async {
    if (!canEditActive) return;
    final previous = reactionFor(roleId);
    _lastUndo = _UndoVerdictEntry(
      roleId: roleId,
      previousReaction: previous,
      previousDeckIndex: _currentDeckIndex,
    );
    final clearedReasons =
        verdict == ReactionVerdict.wouldTry ||
            verdict == ReactionVerdict.unrated
        ? const <RejectionReason>{}
        : previous.reasons;
    final updated = previous.copyWith(
      verdict: verdict,
      reasons: clearedReasons,
    );
    await _saveReaction(roleId, updated);
  }

  /// Reverts the most recent verdict change.
  Future<void> undoLastVerdict() async {
    final undo = _lastUndo;
    if (undo == null || !canEditActive) return;
    _lastUndo = null;
    _currentDeckIndex = undo.previousDeckIndex.clamp(
      0,
      allRoles.isEmpty ? 0 : allRoles.length - 1,
    );
    await _saveReaction(undo.roleId, undo.previousReaction);
  }

  /// Cycles a statement chip `neutral -> liked -> disliked -> neutral`.
  Future<void> cycleChip(String roleId, String statementId) async {
    if (!canEditActive) return;
    final current = reactionFor(roleId);
    final nextSentiment = (current.chips[statementId] ?? ChipSentiment.neutral)
        .next();
    final chips = Map<String, ChipSentiment>.from(current.chips);
    if (nextSentiment == ChipSentiment.neutral) {
      chips.remove(statementId);
    } else {
      chips[statementId] = nextSentiment;
    }
    await _saveReaction(roleId, current.copyWith(chips: chips));
  }

  /// Toggles a [RejectionReason] tag for [roleId].
  Future<void> toggleReason(String roleId, RejectionReason reason) async {
    if (!canEditActive) return;
    final current = reactionFor(roleId);
    final reasons = Set<RejectionReason>.from(current.reasons);
    if (!reasons.remove(reason)) {
      reasons.add(reason);
    }
    await _saveReaction(roleId, current.copyWith(reasons: reasons));
  }

  /// Updates the free-text note attached to [roleId].
  Future<void> setNote(String roleId, String note) async {
    if (!canEditActive) return;
    final current = reactionFor(roleId);
    if (current.note == note) return;
    await _saveReaction(roleId, current.copyWith(note: note));
  }

  /// Updates a locally editable resume bullet template.
  Future<void> setResumeEdit(String templateId, String text) async {
    if (!canEditActive) return;
    final edits = Map<String, String>.from(_localState.resumeEdits);
    final template = _catalog.resumeTemplates.where((t) => t.id == templateId);
    final defaultText = template.isEmpty ? '' : template.first.defaultBullet;
    if (text.trim().isEmpty || text == defaultText) {
      edits.remove(templateId);
    } else {
      edits[templateId] = text;
    }
    await _persistLocalState(_localState.copyWith(resumeEdits: edits));
  }

  /// Returns the effective text for resume template [template].
  String resumeTextFor(ResumeTemplate template) =>
      activeState.resumeEdits[template.id] ?? template.defaultBullet;

  /// Updates the locally editable writing-sample notepad, clamped to
  /// [kMaxWritingSampleChars] (`1,500`) characters and isolated from
  /// [undoLastVerdict].
  Future<void> setWritingSampleNote(String text) async {
    if (!canEditActive) return;
    final clamped = clampWritingSampleNote(text);
    if (clamped == _localState.writingSampleNote) return;
    await _persistLocalState(_localState.copyWith(writingSampleNote: clamped));
  }

  /// Whether every leaf ID of [item] is checked in [activeState].
  bool isActionItemCompleted(ActionPlanItem item) =>
      item.leafIds.every(activeState.completedActionIds.contains);

  /// Whether a specific action sub-step leaf ID is checked in [activeState].
  bool isActionSubStepCompleted(String subStepId) =>
      activeState.completedActionIds.contains(subStepId);

  /// Count of completed sub-steps for [item] in [activeState].
  int completedSubStepCount(ActionPlanItem item) => item.subSteps
      .where((sub) => activeState.completedActionIds.contains(sub.id))
      .length;

  /// Number of seeded top-level [ActionPlanItem]s currently complete.
  int get completedActionCount =>
      _catalog.actionPlanItems.where(isActionItemCompleted).length;

  /// Local private note recorded for [itemId] in [activeState], or empty.
  String actionNoteFor(String itemId) => activeState.actionNotes[itemId] ?? '';

  /// Toggles all leaf IDs for [itemId] on when incomplete, or off when
  /// complete. No-op when [!canEditActive] or [itemId] is unknown.
  Future<void> toggleActionItem(String itemId) async {
    if (!canEditActive) return;
    final item = _findActionItem(itemId);
    if (item == null) return;
    final updated = Set<String>.from(_localState.completedActionIds);
    final isComplete = item.leafIds.every(updated.contains);
    if (isComplete) {
      updated.removeAll(item.leafIds);
    } else {
      updated.addAll(item.leafIds);
    }
    await _persistLocalState(_localState.copyWith(completedActionIds: updated));
  }

  /// Toggles a single [subStepId] belonging to [itemId]. No-op when
  /// [!canEditActive] or the `(itemId, subStepId)` pair is unknown.
  Future<void> toggleActionSubStep(String itemId, String subStepId) async {
    if (!canEditActive) return;
    final item = _findActionItem(itemId);
    if (item == null) return;
    if (!item.subSteps.any((sub) => sub.id == subStepId)) return;
    final updated = Set<String>.from(_localState.completedActionIds);
    if (!updated.remove(subStepId)) {
      updated.add(subStepId);
    }
    await _persistLocalState(_localState.copyWith(completedActionIds: updated));
  }

  /// Updates the local private note for [itemId], rejecting unknown item IDs,
  /// clamping to [kMaxActionNoteChars], removing empty keys, and skipping
  /// writes when unchanged.
  Future<void> setActionNote(String itemId, String note) async {
    if (!canEditActive) return;
    if (_findActionItem(itemId) == null) return;
    final clamped = clampActionNote(note);
    final normalized = clamped.trim().isEmpty ? '' : clamped;
    final current = _localState.actionNotes[itemId] ?? '';
    if (normalized == current) return;
    final notes = Map<String, String>.from(_localState.actionNotes);
    if (normalized.isEmpty) {
      notes.remove(itemId);
    } else {
      notes[itemId] = normalized;
    }
    await _persistLocalState(_localState.copyWith(actionNotes: notes));
  }

  ActionPlanItem? _findActionItem(String itemId) {
    for (final item in _catalog.actionPlanItems) {
      if (item.id == itemId) return item;
    }
    return null;
  }

  /// Validates and adds a user-created custom role with track-default axes
  /// and History statement tags (`[dailyMedium, workSetting]` on duties and
  /// `[careerHorizon]` on the tradeoff bullet).
  Future<RoleEntry?> addCustomRole({
    required String title,
    required String company,
    required CareerTrackId track,
    String location = '',
    bool isDirectSubjectMatch = false,
    bool isPermanentFullTime = true,
    bool hasBaGrowthPath = true,
    String portalUrl = '',
    String salaryRange = '',
    String workSetting = '',
    String typicalSchedule = '',
    String hiringWindow = '',
    List<String> keySkills = const <String>[],
    List<String> dutyBullets = const <String>[],
    String tradeoffBullet = '',
  }) async {
    if (!canEditActive) return null;
    final cleanTitle = title.trim();
    final cleanCompany = company.trim();
    final cleanLocation = location.trim();
    final cleanSalary = salaryRange.trim();
    final cleanPortal = portalUrl.trim();
    final cleanTradeoff = tradeoffBullet.trim();
    final cleanDuties = dutyBullets
        .map((b) => b.trim())
        .where((b) => b.isNotEmpty)
        .toList();

    if (!_validateCustomRoleInputs(
      title: cleanTitle,
      company: cleanCompany,
      location: cleanLocation,
      salaryRange: cleanSalary,
      portalUrl: cleanPortal,
      dutyBullets: cleanDuties,
      tradeoffBullet: cleanTradeoff,
    )) {
      return null;
    }

    final slug = _buildCustomSlug(cleanCompany, cleanTitle);
    final statements = _buildCustomStatements(
      slug: slug,
      dutyBullets: cleanDuties,
      tradeoffBullet: cleanTradeoff,
    );
    final portals = <RolePortal>[
      if (cleanPortal.isNotEmpty)
        RolePortal(label: 'Job Posting', url: cleanPortal),
    ];
    final role = RoleEntry(
      id: slug,
      track: track,
      title: cleanTitle,
      company: cleanCompany,
      location: cleanLocation,
      isDirectSubjectMatch: isDirectSubjectMatch,
      isPermanentFullTime: isPermanentFullTime,
      hasBaGrowthPath: hasBaGrowthPath,
      portals: portals,
      axisPositions:
          HistorySeedCatalog.trackDefaults[track] ??
          HistorySeedCatalog.trackDefaults[CareerTrackId.maritimeHeritage]!,
      statements: statements,
      salaryRange: cleanSalary,
      workSetting: workSetting.trim(),
      typicalSchedule: typicalSchedule.trim(),
      hiringWindow: hiringWindow.trim(),
      keySkills: keySkills
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      isCustom: true,
    );
    final updatedRoles = <RoleEntry>[..._localState.customRoles, role];
    await _persistLocalState(_localState.copyWith(customRoles: updatedRoles));
    return role;
  }

  /// Encodes the active state into a `#s=` URL fragment or JSON overflow.
  EncodeResult encodeCurrentSnapshot({bool includePersonalEdits = false}) =>
      _codec.encodeSnapshot(
        activeState,
        includePersonalEdits: includePersonalEdits,
      );

  /// Encodes all custom roles into a shareable `#b=` bundle.
  EncodeResult encodeCustomRoleBundle({
    String bundleTitle = 'Shared History Roles',
  }) {
    final bundle = RoleBundle(
      bundleTitle: bundleTitle,
      roles: activeState.customRoles,
    );
    return _codec.encodeBundle(bundle);
  }

  /// Encodes the active state as canonical JSON for clipboard email sharing
  /// or `.json` backup export.
  String encodeCurrentJson({bool includePersonalEdits = false}) =>
      _codec.encodeJson(
        activeState,
        includePersonalEdits: includePersonalEdits,
        pretty: true,
      );

  /// Parses pasted JSON text from an email and opens non-destructive
  /// [AppViewMode.snapshotViewer] on success.
  DecodeResult<UserState> pasteJsonSnapshot(String rawText) {
    final decoded = _codec.decodeJson(rawText);
    if (decoded is DecodeOk<UserState>) {
      _viewedSnapshot = decoded.value;
      _viewMode = AppViewMode.snapshotViewer;
      _currentDeckIndex = 0;
      notifyListeners();
    }
    return decoded;
  }

  /// Exits [AppViewMode.snapshotViewer] without altering local state or
  /// [storageHealth].
  void dismissSnapshotViewer() {
    if (_viewMode != AppViewMode.snapshotViewer) return;
    _viewedSnapshot = null;
    _viewMode = AppViewMode.interactive;
    _urlFragmentAdapter.clearFragment();
    _selectFirstUnratedIndex();
    notifyListeners();
  }

  /// Imports the currently viewed snapshot into local storage after user
  /// confirmation.
  ///
  /// No-op when [!canMutateLocal]. Preserves local `resumeEdits`,
  /// `writingSampleNote`, `completedActionIds`, and `actionNotes` whenever the
  /// imported snapshot leaves them empty.
  Future<void> importViewedSnapshotIntoLocal() async {
    final snapshot = _viewedSnapshot;
    if (snapshot == null || !canMutateLocal) return;
    _viewedSnapshot = null;
    _viewMode = AppViewMode.interactive;
    _urlFragmentAdapter.clearFragment();
    final mergedEdits = snapshot.resumeEdits.isEmpty
        ? _localState.resumeEdits
        : snapshot.resumeEdits;
    final mergedWritingNote = snapshot.writingSampleNote.isEmpty
        ? _localState.writingSampleNote
        : snapshot.writingSampleNote;
    final mergedCompletedActions = snapshot.completedActionIds.isEmpty
        ? _localState.completedActionIds
        : snapshot.completedActionIds;
    final mergedActionNotes = snapshot.actionNotes.isEmpty
        ? _localState.actionNotes
        : snapshot.actionNotes;
    await _persistLocalState(
      snapshot.copyWith(
        resumeEdits: mergedEdits,
        writingSampleNote: mergedWritingNote,
        completedActionIds: mergedCompletedActions,
        actionNotes: mergedActionNotes,
      ),
    );
    _selectFirstUnratedIndex();
    notifyListeners();
  }

  /// Merges [pendingBundle] roles into `localState.customRoles`, deduplicating
  /// by `role.id` or normalized `(company, title, firstPortalUrlOrEmpty)`.
  ///
  /// When [!canMutateLocal], sets a read-only [statusNotice] and returns `0`
  /// without mutating local storage.
  Future<int> confirmBundleImport() async {
    final bundle = _pendingBundle;
    if (bundle == null) return 0;
    _pendingBundle = null;
    _viewMode = AppViewMode.interactive;
    _urlFragmentAdapter.clearFragment();

    if (!canMutateLocal) {
      _statusNotice =
          'Local storage is read-only until recovered. Download a backup or '
          'reset storage before importing shared roles.';
      notifyListeners();
      return 0;
    }

    final existingRoles = <RoleEntry>[
      ..._catalog.roles,
      ..._localState.customRoles,
    ];
    final existingIds = existingRoles.map((r) => r.id).toSet();
    final existingKeys = existingRoles.map(_dedupKey).toSet();

    final added = <RoleEntry>[];
    for (final role in bundle.roles) {
      final key = _dedupKey(role);
      if (existingIds.contains(role.id) || existingKeys.contains(key)) {
        continue;
      }
      existingIds.add(role.id);
      existingKeys.add(key);
      added.add(role);
    }

    if (added.isNotEmpty) {
      await _persistLocalState(
        _localState.copyWith(
          customRoles: <RoleEntry>[..._localState.customRoles, ...added],
        ),
      );
    } else {
      notifyListeners();
    }
    return added.length;
  }

  /// Cancels a pending `#b=` bundle import prompt.
  void cancelBundleImport() {
    if (_viewMode != AppViewMode.bundleImportPrompt) return;
    _pendingBundle = null;
    _viewMode = AppViewMode.interactive;
    _urlFragmentAdapter.clearFragment();
    notifyListeners();
  }

  /// Resets corrupted storage to a fresh v1 History state after the user
  /// chooses `"Reset Fresh"`.
  Future<void> resetCorruptStorageFresh() async {
    await _store.clearState();
    _localState = UserState.empty();
    _rawCorruptOrFutureJson = null;
    _corruptBackupSaved = false;
    _unsupportedFoundVersion = null;
    _storageHealth = StorageHealth.normal;
    _viewMode = AppViewMode.interactive;
    _currentDeckIndex = 0;
    await _persistLocalState(_localState);
  }

  /// Builds a concise, human-readable Markdown summary of the active state.
  String buildMarkdownSummary() {
    final currentProfile = profile;
    final buffer = StringBuffer()
      ..writeln('# History Job Explorer Summary')
      ..writeln()
      ..writeln(
        'Rated ${currentProfile.ratedCount} of ${currentProfile.totalCount} roles.',
      )
      ..writeln();

    _appendTopTracksMarkdown(buffer, currentProfile.trackRankings);
    _appendGuardrailsMarkdown(buffer, currentProfile.guardrails);
    _appendWouldTryMarkdown(buffer);
    _appendActionPlanMarkdown(buffer);
    return buffer.toString().trimRight();
  }

  void _appendActionPlanMarkdown(StringBuffer buffer) {
    final completedItems = _catalog.actionPlanItems
        .where(isActionItemCompleted)
        .toList();
    if (completedItems.isEmpty) return;
    buffer
      ..writeln()
      ..writeln('## Action Plan Progress')
      ..writeln(
        'Completed ${completedItems.length} of ${_catalog.actionPlanItems.length} items.',
      );
    for (final item in completedItems) {
      buffer.writeln('- ${item.title}');
    }
  }

  void _appendTopTracksMarkdown(
    StringBuffer buffer,
    List<TrackRanking> rankings,
  ) {
    buffer.writeln('## Top Tracks');
    for (final ranking in rankings.take(3)) {
      if (ranking.ratedCount == 0) continue;
      buffer.writeln(
        '- ${ranking.track.displayName}: ${ranking.wouldTryCount} Would try, '
        '${ranking.maybeCount} Maybe, ${ranking.hardNoCount} Hard no',
      );
    }
  }

  void _appendGuardrailsMarkdown(
    StringBuffer buffer,
    Map<RejectionReason, List<String>> guardrails,
  ) {
    if (guardrails.isEmpty) return;
    buffer
      ..writeln()
      ..writeln('## Guardrails & Dealbreakers');
    for (final entry in guardrails.entries) {
      buffer.writeln('- ${entry.key.label}: ${entry.value.join(', ')}');
    }
  }

  void _appendWouldTryMarkdown(StringBuffer buffer) {
    final wouldTryRoles = allRoles
        .where((r) => reactionFor(r.id).verdict == ReactionVerdict.wouldTry)
        .toList();
    if (wouldTryRoles.isEmpty) return;
    buffer
      ..writeln()
      ..writeln('## Would Try Roles');
    for (final role in wouldTryRoles) {
      final paySuffix = role.salaryRange.isEmpty
          ? ''
          : ' [${role.salaryRange}]';
      final termTag = role.isPermanentFullTime ? 'Permanent' : 'Seasonal/Term';
      final degreeTag = role.hasBaGrowthPath ? 'BA Growth' : 'MA/MLIS Gate';
      buffer.writeln(
        '- ${role.title} (${role.company}) - ${role.location} '
        '($termTag, $degreeTag)$paySuffix',
      );
    }
  }

  bool _validateCustomRoleInputs({
    required String title,
    required String company,
    required String location,
    required String salaryRange,
    required String portalUrl,
    required List<String> dutyBullets,
    required String tradeoffBullet,
  }) {
    if (title.isEmpty || title.length > maxTitleChars) return false;
    if (company.isEmpty || company.length > maxCompanyChars) return false;
    if (location.length > maxLocationChars) return false;
    if (salaryRange.length > maxSalaryRangeChars) return false;
    if (portalUrl.isNotEmpty && !isValidPortalUrl(portalUrl)) return false;
    if (dutyBullets.length > maxDutyBullets) return false;
    if (dutyBullets.any((b) => b.length > maxBulletChars)) return false;
    if (tradeoffBullet.length > maxBulletChars) return false;
    return true;
  }

  List<StatementItem> _buildCustomStatements({
    required String slug,
    required List<String> dutyBullets,
    required String tradeoffBullet,
  }) {
    final statements = <StatementItem>[];
    for (var i = 0; i < dutyBullets.length; i++) {
      statements.add(
        StatementItem(
          id: '$slug-d${i + 1}',
          category: StatementCategory.typicalTuesday,
          text: dutyBullets[i],
          taggedAxes: const <PreferenceAxis>[
            PreferenceAxis.dailyMedium,
            PreferenceAxis.workSetting,
          ],
        ),
      );
    }
    if (tradeoffBullet.isNotEmpty) {
      statements.add(
        StatementItem(
          id: '$slug-tr1',
          category: StatementCategory.honestTradeoff,
          text: tradeoffBullet,
          taggedAxes: const <PreferenceAxis>[PreferenceAxis.careerHorizon],
        ),
      );
    }
    return statements;
  }

  Future<void> _loadInitialStorage() async {
    final result = await _store.load();
    switch (result) {
      case LoadOk(:final state):
        _localState = state;
        _storageHealth = StorageHealth.normal;
      case LoadEmpty():
        _localState = UserState.empty();
        _storageHealth = StorageHealth.normal;
      case LoadCorrupt(:final rawJson):
        _localState = UserState.empty();
        _rawCorruptOrFutureJson = rawJson;
        try {
          _corruptBackupSaved = await _store.saveCorruptBackupIfEmpty(rawJson);
        } on Object {
          _corruptBackupSaved = false;
        }
        _storageHealth = StorageHealth.corruptBackupReady;
      case LoadUnsupportedVersion(:final foundVersion, :final rawJson):
        _localState = UserState.empty();
        _rawCorruptOrFutureJson = rawJson;
        _unsupportedFoundVersion = foundVersion;
        _storageHealth = StorageHealth.unsupportedFutureVersion;
      case LoadUnavailable():
        _localState = UserState.empty();
        _store = InMemoryStateStore(initialState: _localState);
        _storageHealth = StorageHealth.memoryFallback;
    }
  }

  void _handleIncomingFragment(String rawFragment) {
    final trimmed = rawFragment.trim();
    if (trimmed.isEmpty || trimmed == '#') return;

    if (trimmed.startsWith(DefaultSnapshotCodec.snapshotPrefix)) {
      final decoded = _codec.decodeSnapshot(trimmed);
      switch (decoded) {
        case DecodeOk<UserState>(:final value):
          _viewedSnapshot = value;
          _viewMode = AppViewMode.snapshotViewer;
          _currentDeckIndex = 0;
        case DecodeErr<UserState>(:final message):
          _statusNotice = message;
          _urlFragmentAdapter.clearFragment();
      }
      notifyListeners();
      return;
    }

    if (trimmed.startsWith(DefaultSnapshotCodec.bundlePrefix)) {
      final decoded = _codec.decodeBundle(trimmed);
      switch (decoded) {
        case DecodeOk<RoleBundle>(:final value):
          _pendingBundle = value;
          _viewMode = AppViewMode.bundleImportPrompt;
        case DecodeErr<RoleBundle>(:final message):
          _statusNotice = message;
          _urlFragmentAdapter.clearFragment();
      }
      notifyListeners();
    }
  }

  Future<void> _saveReaction(String roleId, RoleReaction reaction) async {
    final reactions = Map<String, RoleReaction>.from(_localState.reactions);
    if (reaction.isEmpty) {
      reactions.remove(roleId);
    } else {
      reactions[roleId] = reaction;
    }
    await _persistLocalState(_localState.copyWith(reactions: reactions));
  }

  Future<void> _persistLocalState(UserState nextState) async {
    _localState = nextState.copyWith(updatedAtUtc: DateTime.now().toUtc());
    final saveResult = await _store.save(_localState);
    if (saveResult is SaveQuotaExceeded || saveResult is SaveUnavailable) {
      _store = InMemoryStateStore(initialState: _localState);
      _storageHealth = StorageHealth.memoryFallback;
    }
    notifyListeners();
  }

  void _selectFirstUnratedIndex() {
    final roles = allRoles;
    if (roles.isEmpty) {
      _currentDeckIndex = 0;
      return;
    }
    final unratedIdx = roles.indexWhere(
      (r) => reactionFor(r.id).verdict == ReactionVerdict.unrated,
    );
    _currentDeckIndex = unratedIdx >= 0 ? unratedIdx : 0;
  }

  String _dedupKey(RoleEntry role) =>
      '${role.company.trim().toLowerCase()}|'
      '${role.title.trim().toLowerCase()}|'
      '${role.firstPortalUrlOrEmpty}';

  String _buildCustomSlug(String company, String title) {
    final base = '$company-$title'
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final prefix = base.isEmpty ? 'custom-role' : base;
    final trimmed = prefix.length > 40 ? prefix.substring(0, 40) : prefix;
    var candidate = 'custom-$trimmed';
    var suffix = 2;
    final existing = allRoles.map((r) => r.id).toSet();
    while (existing.contains(candidate)) {
      candidate = 'custom-$trimmed-$suffix';
      suffix++;
    }
    return candidate;
  }
}
