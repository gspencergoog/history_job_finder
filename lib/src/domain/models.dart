/// Core domain models and enums for the History Job Explorer PWA.
///
/// This library is pure Dart with no Flutter or browser dependencies.
library;

/// Canonical domain identifier guarding History snapshots and bundles.
const String kHistoryDomainId = 'history';

/// Current supported wire and local-storage schema version.
const int kCurrentSchemaVersion = 1;

/// Hard character cap enforced on `UserState.writingSampleNote`.
const int kMaxWritingSampleChars = 1500;

/// Hard character cap enforced on each note in `UserState.actionNotes`.
const int kMaxActionNoteChars = 500;

/// Maximum length accepted for a persisted action ID or note key.
const int kMaxActionIdChars = 64;

/// Maximum number of completed action leaf IDs decoded into `UserState`.
const int kMaxCompletedActionIds = 200;

/// Maximum number of per-item action notes decoded into `UserState`.
const int kMaxActionNoteEntries = 50;

/// Clamps [text] to [kMaxWritingSampleChars] code units.
String clampWritingSampleNote(String text) {
  if (text.length <= kMaxWritingSampleChars) return text;
  return text.substring(0, kMaxWritingSampleChars);
}

/// Clamps [text] to [kMaxActionNoteChars] code units.
String clampActionNote(String text) {
  if (text.length <= kMaxActionNoteChars) return text;
  return text.substring(0, kMaxActionNoteChars);
}

/// The eight non-defense History BA career tracks.
enum CareerTrackId {
  maritimeHeritage('Maritime Museums & Coastal Heritage'),
  medicalHistoryHealth('Medical History, Bioethics & Health Museums'),
  publicHistoryParks('Public History, Historic Sites & NPS'),
  archivesDigitalHumanities(
    'Archives, Special Collections & Digital Humanities',
  ),
  preservationCrm('Historic Preservation & CRM'),
  documentaryPublishingMedia('Documentary, Publishing & Historical Media'),
  policyLegalAdvocacy('Progressive Policy, Health Research & Legal'),
  museumOpsDevelopment('Museum Operations, Education & Grants');

  const CareerTrackId(this.displayName);

  /// Human-readable display title for the career track.
  final String displayName;

  /// Parses a serialized track name, defaulting to [maritimeHeritage] if unknown.
  static CareerTrackId fromWire(Object? raw) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    return maritimeHeritage;
  }
}

/// User reaction bucket for a concrete job role.
enum ReactionVerdict {
  unrated('Unrated'),
  wouldTry('Would try'),
  maybe('Maybe'),
  hardNo('Hard no');

  const ReactionVerdict(this.label);

  /// Display label shown on reaction controls.
  final String label;

  /// Parses a serialized verdict name, defaulting to [unrated] if unknown.
  static ReactionVerdict fromWire(Object? raw) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    return unrated;
  }
}

/// Highlight state for an individual duty, fit, or tradeoff statement chip.
enum ChipSentiment {
  neutral('Neutral'),
  liked('Sounds good'),
  disliked('No thanks');

  const ChipSentiment(this.label);

  /// Accessibility and tooltip label for the chip state.
  final String label;

  /// Cycles `neutral -> liked -> disliked -> neutral`.
  ChipSentiment next() => switch (this) {
    ChipSentiment.neutral => ChipSentiment.liked,
    ChipSentiment.liked => ChipSentiment.disliked,
    ChipSentiment.disliked => ChipSentiment.neutral,
  };

  /// Parses a serialized sentiment name, mapping unknown values to [neutral].
  static ChipSentiment fromWire(Object? raw) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    return neutral;
  }
}

/// Optional reasons explaining why a role was marked Maybe or Hard no.
enum RejectionReason {
  payTooLow('Below pay floor'),
  gradSchoolGate('Needs MA/MLIS to grow'),
  tooPublicFacing('Too much public / tour fatigue'),
  tooDeskBound('Too desk-bound / screen-heavy'),
  seasonalOrTemp('Seasonal or fixed-term'),
  locationOrPolitics('Location or regional fit'),
  militaryAdjacent('Too military-adjacent'),
  weekendOrTravel('Weekends or heavy travel'),
  other('Other');

  const RejectionReason(this.label);

  /// Short chip label displayed in the rejection reason tray.
  final String label;

  /// Parses a serialized reason name, mapping unknown values to [other].
  static RejectionReason fromWire(Object? raw) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    return other;
  }
}

/// Five practical History BA preference spectrums decoded from role reactions.
///
/// Positions run from `0.0` ([lowPoleLabel]) to `1.0` ([highPoleLabel]).
enum PreferenceAxis {
  dailyMedium(
    'Daily Medium',
    'Physical Sites & Artifacts',
    'Archival Texts & Memos',
  ),
  publicIntensity(
    'Public Interaction',
    'Behind-the-Scenes Research',
    'Front-Line Tours & Events',
  ),
  workSetting(
    'Work Setting',
    'On-Site Museums & Fieldwork',
    'M-F Office / Hybrid Desk',
  ),
  careerHorizon(
    'Runway & Credential Gate',
    'Permanent BA Ladder',
    'Seasonal / Fellowship / Grad Path',
  ),
  subjectVsPay(
    'Subject Focus vs. Pay Floor',
    'Direct WWII / Medical / Maritime',
    'Adjacent Policy / CRM / Grants Pay',
  );

  const PreferenceAxis(this.title, this.lowPoleLabel, this.highPoleLabel);

  /// Heading for the preference spectrum.
  final String title;

  /// Label representing values near `0.0`.
  final String lowPoleLabel;

  /// Label representing values near `1.0`.
  final String highPoleLabel;

  /// Parses a serialized axis name, returning `null` if unknown.
  static PreferenceAxis? tryFromWire(Object? raw) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    return null;
  }
}

/// Section grouping for statements inside a role card.
enum StatementCategory {
  typicalTuesday('Typical Tuesday'),
  whyYouFit('Why You Fit'),
  honestTradeoff('Honest Tradeoff');

  const StatementCategory(this.heading);

  /// Section title displayed above statement chips.
  final String heading;

  /// Parses a serialized category name, defaulting to [typicalTuesday].
  static StatementCategory fromWire(Object? raw) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    return typicalTuesday;
  }
}

/// Regional filter bucket for progressive U.S. geographic hubs.
enum HubRegion {
  eastCoast('East Coast'),
  westCoast('West Coast'),
  midwestMountain('Midwest / Mountain');

  const HubRegion(this.label);

  /// Display label used on filter chips and hub badges.
  final String label;
}

/// Persistence health tracked orthogonally from the active view mode.
enum StorageHealth {
  normal,
  memoryFallback,
  corruptBackupReady,
  unsupportedFutureVersion,
}

/// Structured error kinds returned by envelope validation and snapshot codecs.
enum CodecErrorKind {
  invalidEncoding,
  payloadTooLarge,
  invalidJson,
  unsupportedVersion,
  wrongDomain,
}

/// Career portal or job-board query link attached to a role.
class RolePortal {
  const RolePortal({
    required this.label,
    required this.url,
    this.isSearchQuery = false,
  });

  /// Button or chip text shown for this link.
  final String label;

  /// Target `http://` or `https://` URL.
  final String url;

  /// Whether [url] opens a pre-filled job-board search instead of an employer page.
  final bool isSearchQuery;

  /// Serializes this portal using compact wire keys.
  Map<String, Object?> toJson() => <String, Object?>{
    'l': label,
    'u': url,
    if (isSearchQuery) 'q': true,
  };

  /// Deserializes a portal, ignoring unknown keys.
  factory RolePortal.fromJson(Map<String, Object?> json) {
    return RolePortal(
      label: _readString(json['l'], fallback: 'Careers'),
      url: _readString(json['u']),
      isSearchQuery: json['q'] == true,
    );
  }
}

/// A single tappable statement chip on a role card.
class StatementItem {
  const StatementItem({
    required this.id,
    required this.category,
    required this.text,
    this.taggedAxes = const <PreferenceAxis>[],
  });

  /// Stable statement identifier unique within its [RoleEntry].
  final String id;

  /// Card section where this statement renders.
  final StatementCategory category;

  /// Short concrete statement describing a duty, fit point, or tradeoff.
  final String text;

  /// Preference axes refined when the user marks this chip liked or disliked.
  final List<PreferenceAxis> taggedAxes;

  /// Serializes this statement using compact wire keys.
  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'c': category.name,
    't': text,
    if (taggedAxes.isNotEmpty) 'a': taggedAxes.map((a) => a.name).toList(),
  };

  /// Deserializes a statement, ignoring unknown keys or unrecognized axes.
  factory StatementItem.fromJson(Map<String, Object?> json) {
    final rawAxes = json['a'];
    final axes = <PreferenceAxis>[];
    if (rawAxes is List) {
      for (final entry in rawAxes) {
        final axis = PreferenceAxis.tryFromWire(entry);
        if (axis != null) axes.add(axis);
      }
    }
    return StatementItem(
      id: _readString(json['id'], fallback: 'st'),
      category: StatementCategory.fromWire(json['c']),
      text: _readString(json['t']),
      taggedAxes: List<PreferenceAxis>.unmodifiable(axes),
    );
  }
}

/// A concrete entry-level History BA role, either seeded or custom-added.
class RoleEntry {
  const RoleEntry({
    required this.id,
    required this.track,
    required this.title,
    required this.company,
    required this.location,
    required this.isDirectSubjectMatch,
    required this.isPermanentFullTime,
    required this.hasBaGrowthPath,
    required this.portals,
    required this.axisPositions,
    required this.statements,
    this.salaryRange = '',
    this.workSetting = '',
    this.typicalSchedule = '',
    this.hiringWindow = '',
    this.keySkills = const <String>[],
    this.isOpenListing = false,
    this.isCustom = false,
  });

  /// Immutable lowercase hyphenated slug identifier.
  final String id;

  /// Career track grouping this role.
  final CareerTrackId track;

  /// Concrete entry-level job title.
  final String title;

  /// Employer name or employer group.
  final String company;

  /// Metro areas or regional summary.
  final String location;

  /// Whether this role directly touches WWII, medical, or maritime subjects.
  final bool isDirectSubjectMatch;

  /// Whether this role is permanent year-round rather than seasonal or fixed-term.
  final bool isPermanentFullTime;

  /// Whether a BA can advance in this track without hitting an MA/MLIS gate.
  final bool hasBaGrowthPath;

  /// One or more verified career portal or job-board links.
  final List<RolePortal> portals;

  /// Normalized positions (`0.0..1.0`) across the five preference axes.
  final Map<PreferenceAxis, double> axisPositions;

  /// Tappable duty, fit, and tradeoff statements shown on the card.
  final List<StatementItem> statements;

  /// Estimated entry-level pay range (e.g. `$42k-$52k/yr (est.)`).
  final String salaryRange;

  /// Typical physical work setting (e.g. `On-site museum & galleries`).
  final String workSetting;

  /// Typical schedule cadence (e.g. `Tue-Sat with weekend tours`).
  final String typicalSchedule;

  /// Primary recruiting window (e.g. `Oct-Jan Federal Seasonal`).
  final String hiringWindow;

  /// Key historical, communication, or workflow skills highlighted in postings.
  final List<String> keySkills;

  /// Whether this entry links to a verified, currently open listing to apply to
  /// now rather than a general target-employer role archetype.
  final bool isOpenListing;

  /// Whether this role was created by the user or imported via a `#b=` bundle.
  final bool isCustom;

  /// First portal URL normalized for deduplication, or empty if none exist.
  String get firstPortalUrlOrEmpty =>
      portals.isEmpty ? '' : portals.first.url.trim().toLowerCase();

  /// Serializes this role using compact wire keys.
  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'tr': track.name,
    'ti': title,
    'co': company,
    'lo': location,
    'ds': isDirectSubjectMatch,
    'pf': isPermanentFullTime,
    'bg': hasBaGrowthPath,
    'po': portals.map((p) => p.toJson()).toList(),
    'ax': <String, double>{
      for (final entry in axisPositions.entries) entry.key.name: entry.value,
    },
    'st': statements.map((s) => s.toJson()).toList(),
    if (salaryRange.isNotEmpty) 'sr': salaryRange,
    if (workSetting.isNotEmpty) 'ws': workSetting,
    if (typicalSchedule.isNotEmpty) 'sc': typicalSchedule,
    if (hiringWindow.isNotEmpty) 'hw': hiringWindow,
    if (keySkills.isNotEmpty) 'ks': keySkills,
    if (isOpenListing) 'ol': true,
    if (isCustom) 'cu': true,
  };

  /// Deserializes a role with Postel defaults (`ds: false`, `pf: true`, `bg: true`).
  factory RoleEntry.fromJson(
    Map<String, Object?> json, {
    Map<PreferenceAxis, double>? fallbackAxes,
  }) {
    final portals = _parsePortals(json['po']);
    final statements = _parseStatements(json['st']);
    final axes = _parseAxisPositions(json['ax'], fallbackAxes);
    final skills = _parseStringList(json['ks']);
    return RoleEntry(
      id: _readString(json['id'], fallback: 'custom-role'),
      track: CareerTrackId.fromWire(json['tr']),
      title: _readString(json['ti'], fallback: 'Untitled Role'),
      company: _readString(json['co'], fallback: 'Unknown Employer'),
      location: _readString(json['lo']),
      isDirectSubjectMatch: json['ds'] == true,
      isPermanentFullTime: json['pf'] != false,
      hasBaGrowthPath: json['bg'] != false,
      portals: List<RolePortal>.unmodifiable(portals),
      axisPositions: Map<PreferenceAxis, double>.unmodifiable(axes),
      statements: List<StatementItem>.unmodifiable(statements),
      salaryRange: _readString(json['sr']),
      workSetting: _readString(json['ws']),
      typicalSchedule: _readString(json['sc']),
      hiringWindow: _readString(json['hw']),
      keySkills: List<String>.unmodifiable(skills),
      isOpenListing: json['ol'] == true,
      isCustom: json['cu'] != false,
    );
  }
}

/// Recorded user reaction, statement highlights, rejection tags, and note.
class RoleReaction {
  const RoleReaction({
    this.verdict = ReactionVerdict.unrated,
    this.chips = const <String, ChipSentiment>{},
    this.reasons = const <RejectionReason>{},
    this.note = '',
  });

  /// Overall verdict for the role.
  final ReactionVerdict verdict;

  /// Map of `statementId -> sentiment` for non-neutral highlights.
  final Map<String, ChipSentiment> chips;

  /// Optional reasons selected when [verdict] is `maybe` or `hardNo`.
  final Set<RejectionReason> reasons;

  /// Free-text note attached to the role.
  final String note;

  /// Whether any reaction data has been entered for this role.
  bool get isEmpty =>
      verdict == ReactionVerdict.unrated &&
      chips.values.every((s) => s == ChipSentiment.neutral) &&
      reasons.isEmpty &&
      note.trim().isEmpty;

  /// Returns a copy with updated fields.
  RoleReaction copyWith({
    ReactionVerdict? verdict,
    Map<String, ChipSentiment>? chips,
    Set<RejectionReason>? reasons,
    String? note,
  }) {
    return RoleReaction(
      verdict: verdict ?? this.verdict,
      chips: chips ?? this.chips,
      reasons: reasons ?? this.reasons,
      note: note ?? this.note,
    );
  }

  /// Serializes this reaction using compact wire keys.
  Map<String, Object?> toJson() {
    final activeChips = <String, String>{
      for (final entry in chips.entries)
        if (entry.value != ChipSentiment.neutral) entry.key: entry.value.name,
    };
    return <String, Object?>{
      'v': verdict.name,
      if (activeChips.isNotEmpty) 'ch': activeChips,
      if (reasons.isNotEmpty) 're': reasons.map((r) => r.name).toList(),
      if (note.isNotEmpty) 'no': note,
    };
  }

  /// Deserializes a reaction with Postel fallbacks.
  ///
  /// Unknown [ChipSentiment] values are dropped; unknown [RejectionReason]
  /// values map to [RejectionReason.other].
  factory RoleReaction.fromJson(Map<String, Object?> json) {
    final chips = _parseChips(json['ch']);
    final reasons = _parseReasons(json['re']);
    return RoleReaction(
      verdict: ReactionVerdict.fromWire(json['v']),
      chips: Map<String, ChipSentiment>.unmodifiable(chips),
      reasons: Set<RejectionReason>.unmodifiable(reasons),
      note: _readString(json['no']),
    );
  }
}

/// Persisted and shareable state envelope (`sv == 1`, `dm == 'history'`).
class UserState {
  /// Current supported schema version.
  static const int currentSchemaVersion = kCurrentSchemaVersion;

  /// Canonical domain identifier for History Job Explorer.
  static const String currentDomainId = kHistoryDomainId;

  UserState({
    this.schemaVersion = kCurrentSchemaVersion,
    this.domainId = kHistoryDomainId,
    Map<String, RoleReaction> reactions = const <String, RoleReaction>{},
    List<RoleEntry> customRoles = const <RoleEntry>[],
    Map<String, String> resumeEdits = const <String, String>{},
    String writingSampleNote = '',
    Set<String> completedActionIds = const <String>{},
    Map<String, String> actionNotes = const <String, String>{},
    DateTime? updatedAtUtc,
  }) : reactions = Map<String, RoleReaction>.unmodifiable(reactions),
       customRoles = List<RoleEntry>.unmodifiable(customRoles),
       resumeEdits = Map<String, String>.unmodifiable(resumeEdits),
       writingSampleNote = clampWritingSampleNote(writingSampleNote),
       completedActionIds = Set<String>.unmodifiable(completedActionIds),
       actionNotes = Map<String, String>.unmodifiable(actionNotes),
       updatedAtUtc = (updatedAtUtc ?? DateTime.now().toUtc()).toUtc();

  /// Wire and storage schema version (must equal `1`).
  final int schemaVersion;

  /// Wire domain tag (must equal `'history'`).
  final String domainId;

  /// Reactions keyed by immutable `role.id`.
  final Map<String, RoleReaction> reactions;

  /// User-created or `#b=`-imported live postings.
  final List<RoleEntry> customRoles;

  /// Locally edited resume bullet overrides keyed by template ID.
  final Map<String, String> resumeEdits;

  /// Locally editable writing-sample preparation notepad (`<= 1,500` chars).
  final String writingSampleNote;

  /// Completed leaf action IDs persisted in sorted wire key `"ac"`.
  final Set<String> completedActionIds;

  /// Private per-item Action Plan notes (`<= 500` chars each), wire key `"an"`.
  final Map<String, String> actionNotes;

  /// Last mutation timestamp in UTC.
  final DateTime updatedAtUtc;

  /// Returns an empty v1 History state stamped at [timestampUtc].
  factory UserState.empty({DateTime? timestampUtc}) =>
      UserState(updatedAtUtc: timestampUtc ?? DateTime.now().toUtc());

  /// Returns a copy with updated fields.
  UserState copyWith({
    Map<String, RoleReaction>? reactions,
    List<RoleEntry>? customRoles,
    Map<String, String>? resumeEdits,
    String? writingSampleNote,
    Set<String>? completedActionIds,
    Map<String, String>? actionNotes,
    DateTime? updatedAtUtc,
  }) {
    return UserState(
      schemaVersion: schemaVersion,
      domainId: domainId,
      reactions: reactions ?? this.reactions,
      customRoles: customRoles ?? this.customRoles,
      resumeEdits: resumeEdits ?? this.resumeEdits,
      writingSampleNote: writingSampleNote ?? this.writingSampleNote,
      completedActionIds: completedActionIds ?? this.completedActionIds,
      actionNotes: actionNotes ?? this.actionNotes,
      updatedAtUtc: updatedAtUtc ?? DateTime.now().toUtc(),
    );
  }

  /// Serializes this state using compact wire keys.
  ///
  /// When [includePersonalEdits] is `false`, [resumeEdits] (`"rm"`),
  /// [writingSampleNote] (`"wn"`), and [actionNotes] (`"an"`) are omitted so
  /// personal drafts stay local unless explicitly shared. Completed action
  /// leaf IDs (`"ac"`) remain included when non-empty.
  Map<String, Object?> toJson({bool includePersonalEdits = true}) {
    final compactReactions = <String, Object?>{
      for (final entry in reactions.entries)
        if (!entry.value.isEmpty) entry.key: entry.value.toJson(),
    };
    final sortedCompleted = completedActionIds.toList()..sort();
    return <String, Object?>{
      'sv': schemaVersion,
      'dm': domainId,
      'rx': compactReactions,
      if (customRoles.isNotEmpty)
        'cr': customRoles.map((r) => r.toJson()).toList(),
      if (includePersonalEdits && resumeEdits.isNotEmpty) 'rm': resumeEdits,
      if (includePersonalEdits && writingSampleNote.isNotEmpty)
        'wn': writingSampleNote,
      if (sortedCompleted.isNotEmpty) 'ac': sortedCompleted,
      if (includePersonalEdits && actionNotes.isNotEmpty) 'an': actionNotes,
      'ts': updatedAtUtc.toUtc().toIso8601String(),
    };
  }

  /// Deserializes a v1 History state map, ignoring unknown keys and clamping
  /// `"wn"`, `"ac"`, and `"an"` to their configured bounds.
  factory UserState.fromJson(
    Map<String, Object?> json, {
    Map<CareerTrackId, Map<PreferenceAxis, double>>? trackDefaults,
  }) {
    final sv = _readInt(json['sv'], fallback: kCurrentSchemaVersion);
    final dm = _readString(json['dm'], fallback: kHistoryDomainId);
    final parsedTs = DateTime.tryParse(_readString(json['ts']))?.toUtc();
    return UserState(
      schemaVersion: sv,
      domainId: dm,
      reactions: _parseReactions(json['rx']),
      customRoles: _parseCustomRoles(json['cr'], trackDefaults),
      resumeEdits: _parseResumeEdits(json['rm']),
      writingSampleNote: clampWritingSampleNote(_readString(json['wn'])),
      completedActionIds: _parseCompletedActionIds(json['ac']),
      actionNotes: _parseActionNotes(json['an']),
      updatedAtUtc:
          parsedTs ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

/// Shareable bundle of curated postings encoded into `#b=` URL hashes.
class RoleBundle {
  const RoleBundle({
    this.schemaVersion = kCurrentSchemaVersion,
    this.domainId = kHistoryDomainId,
    required this.bundleTitle,
    required this.roles,
  });

  /// Wire schema version (must equal `1`).
  final int schemaVersion;

  /// Wire domain tag (must equal `'history'`).
  final String domainId;

  /// Human-readable title describing the curated batch.
  final String bundleTitle;

  /// Curated roles to append into `UserState.customRoles`.
  final List<RoleEntry> roles;

  /// Serializes this bundle using compact wire keys.
  Map<String, Object?> toJson() => <String, Object?>{
    'sv': schemaVersion,
    'dm': domainId,
    'bt': bundleTitle,
    'ro': roles.map((r) => r.toJson()).toList(),
  };

  /// Deserializes a v1 role bundle, ignoring unknown keys.
  factory RoleBundle.fromJson(
    Map<String, Object?> json, {
    Map<CareerTrackId, Map<PreferenceAxis, double>>? trackDefaults,
  }) {
    final roles = _parseCustomRoles(json['ro'], trackDefaults);
    return RoleBundle(
      schemaVersion: _readInt(json['sv'], fallback: kCurrentSchemaVersion),
      domainId: _readString(json['dm'], fallback: kHistoryDomainId),
      bundleTitle: _readString(json['bt'], fallback: 'Shared History Roles'),
      roles: List<RoleEntry>.unmodifiable(roles),
    );
  }
}

/// Computed score and tie-break metadata for a single career track.
class TrackRanking {
  const TrackRanking({
    required this.track,
    required this.score,
    required this.ratedCount,
    required this.totalCount,
    required this.wouldTryCount,
    required this.maybeCount,
    required this.hardNoCount,
    required this.likedChipCount,
  });

  final CareerTrackId track;
  final double score;
  final int ratedCount;
  final int totalCount;
  final int wouldTryCount;
  final int maybeCount;
  final int hardNoCount;
  final int likedChipCount;
}

/// Aggregated preference signals computed by `PreferenceDecoder`.
class PreferenceProfile {
  const PreferenceProfile({
    required this.ratedCount,
    required this.totalCount,
    required this.hasClearPattern,
    required this.axisScores,
    required this.trackRankings,
    required this.guardrails,
  });

  final int ratedCount;
  final int totalCount;
  final bool hasClearPattern;

  /// Normalized score (`0.0..1.0`) per preference axis.
  final Map<PreferenceAxis, double> axisScores;

  /// All 8 tracks sorted from strongest to weakest signal.
  final List<TrackRanking> trackRankings;

  /// Non-axis dealbreakers (`locationOrPolitics`, `militaryAdjacent`,
  /// `weekendOrTravel`, `other`) mapped to flagged role labels.
  final Map<RejectionReason, List<String>> guardrails;
}

/// Generic, PII-free resume bullet template editable locally per finalist track.
class ResumeTemplate {
  const ResumeTemplate({
    required this.id,
    required this.trackAngle,
    required this.defaultBullet,
    required this.skillsToHighlight,
  });

  final String id;
  final String trackAngle;
  final String defaultBullet;
  final List<String> skillsToHighlight;
}

/// Static guidance checklist item for preparing a History BA writing sample.
class WritingSampleGuideItem {
  const WritingSampleGuideItem({required this.title, required this.detail});

  final String title;
  final String detail;
}

/// External job board or pre-filled boolean query shown in `SearchTab`.
class SearchResource {
  const SearchResource({
    required this.title,
    required this.subtitle,
    required this.url,
    required this.category,
    this.isBooleanQuery = false,
  });

  final String title;
  final String subtitle;
  final String url;
  final String category;
  final bool isBooleanQuery;
}

/// Progressive U.S. geographic hiring hub shown in `SearchTab`.
class GeographicHub {
  const GeographicHub({
    required this.name,
    required this.states,
    required this.region,
    required this.strengths,
  });

  final String name;
  final String states;
  final HubRegion region;
  final String strengths;
}

/// High-level hiring wave summary covering employers and posting windows.
class HiringWave {
  const HiringWave({
    required this.title,
    required this.employers,
    required this.peakWindow,
    required this.notes,
  });

  final String title;
  final String employers;
  final String peakWindow;
  final String notes;
}

/// Monthly milestone in the December 2026 to June 2027 hiring calendar.
class HiringWaveMilestone {
  const HiringWaveMilestone({
    required this.timeframe,
    required this.goal,
    required this.actions,
  });

  final String timeframe;
  final String goal;
  final String actions;
}

/// Target employer career board to monitor for future openings (not a live
/// currently open BA job listing).
class TargetEmployer {
  const TargetEmployer({
    required this.name,
    required this.location,
    required this.track,
    required this.focus,
    required this.statusNote,
    required this.careersUrl,
    required this.careersLabel,
  });

  final String name;
  final String location;
  final CareerTrackId track;
  final String focus;
  final String statusNote;
  final String careersUrl;
  final String careersLabel;
}

/// Phase grouping for the interactive Winter Break and Spring 2027 Action Plan.
enum ActionPhase {
  sprint1Setup('Sprint 1', 'Dec 18 to Jan 2'),
  sprint2Resumes('Sprint 2', 'Jan 3 to Jan 18'),
  sprint3Outreach('Sprint 3', 'Jan 19 to Jan 31'),
  spring2027('Spring 2027', 'Feb to Jun 2027');

  const ActionPhase(this.label, this.window);

  /// Short chip and section label.
  final String label;

  /// Human-readable date range for the sprint or phase.
  final String window;
}

/// Checkable sub-step belonging to a top-level [ActionPlanItem].
class ActionSubStep {
  const ActionSubStep({required this.id, required this.label});

  /// Immutable slug persisted inside `UserState.completedActionIds` (`"ac"`).
  final String id;

  /// Concise description of the concrete sub-step.
  final String label;
}

/// Copyable PII-free template snippet embedded inside an [ActionPlanItem].
class ActionCopyTemplate {
  const ActionCopyTemplate({required this.title, required this.body});

  /// Heading displayed above the template box.
  final String title;

  /// Ready-to-copy PII-free template text.
  final String body;
}

/// Checkable Action Plan item rendered in the `Plan` tab.
class ActionPlanItem {
  const ActionPlanItem({
    required this.id,
    required this.phase,
    required this.title,
    required this.timeframe,
    required this.summary,
    required this.details,
    this.subSteps = const <ActionSubStep>[],
    this.links = const <RolePortal>[],
    this.templates = const <ActionCopyTemplate>[],
  });

  /// Immutable slug for the item (also used as the key in `actionNotes`).
  final String id;

  /// Phase grouping for filter chips and section headers.
  final ActionPhase phase;

  /// Short actionable item title.
  final String title;

  /// Target date or sprint window badge.
  final String timeframe;

  /// One-line summary visible before expanding the card.
  final String summary;

  /// Practical bullet points shown when expanded.
  final List<String> details;

  /// Granular checkable sub-steps; when empty, [id] acts as the single leaf.
  final List<ActionSubStep> subSteps;

  /// Verified external portal links relevant to this item.
  final List<RolePortal> links;

  /// Optional PII-free copyable message or resume templates.
  final List<ActionCopyTemplate> templates;

  /// Leaf completion IDs persisted in `UserState.completedActionIds` (`"ac"`).
  Iterable<String> get leafIds =>
      subSteps.isEmpty ? <String>[id] : subSteps.map((s) => s.id);
}

Map<String, ChipSentiment> _parseChips(Object? rawChips) {
  final chips = <String, ChipSentiment>{};
  if (rawChips is! Map) return chips;
  for (final entry in rawChips.entries) {
    if (entry.key is! String) continue;
    final sentiment = ChipSentiment.fromWire(entry.value);
    if (sentiment != ChipSentiment.neutral) {
      chips[entry.key as String] = sentiment;
    }
  }
  return chips;
}

Set<RejectionReason> _parseReasons(Object? rawReasons) {
  final reasons = <RejectionReason>{};
  if (rawReasons is! List) return reasons;
  for (final item in rawReasons) {
    reasons.add(RejectionReason.fromWire(item));
  }
  return reasons;
}

Map<String, RoleReaction> _parseReactions(Object? rawRx) {
  final reactions = <String, RoleReaction>{};
  if (rawRx is! Map) return reactions;
  for (final entry in rawRx.entries) {
    if (entry.key is! String || entry.value is! Map) continue;
    final parsed = RoleReaction.fromJson(_toStringKeyMap(entry.value as Map));
    if (!parsed.isEmpty) {
      reactions[entry.key as String] = parsed;
    }
  }
  return reactions;
}

List<RoleEntry> _parseCustomRoles(
  Object? rawCr,
  Map<CareerTrackId, Map<PreferenceAxis, double>>? trackDefaults,
) {
  final customRoles = <RoleEntry>[];
  if (rawCr is! List) return customRoles;
  for (final item in rawCr) {
    if (item is! Map) continue;
    final map = _toStringKeyMap(item);
    final track = CareerTrackId.fromWire(map['tr']);
    customRoles.add(
      RoleEntry.fromJson(map, fallbackAxes: trackDefaults?[track]),
    );
  }
  return customRoles;
}

Map<String, String> _parseResumeEdits(Object? rawRm) {
  final resumeEdits = <String, String>{};
  if (rawRm is! Map) return resumeEdits;
  for (final entry in rawRm.entries) {
    if (entry.key is String && entry.value is String) {
      resumeEdits[entry.key as String] = entry.value as String;
    }
  }
  return resumeEdits;
}

Set<String> _parseCompletedActionIds(Object? rawAc) {
  final ids = <String>{};
  if (rawAc is! List) return ids;
  for (final item in rawAc) {
    if (ids.length >= kMaxCompletedActionIds) break;
    if (item is! String) continue;
    final trimmed = item.trim();
    if (trimmed.isNotEmpty && trimmed.length <= kMaxActionIdChars) {
      ids.add(trimmed);
    }
  }
  return ids;
}

Map<String, String> _parseActionNotes(Object? rawAn) {
  final notes = <String, String>{};
  if (rawAn is! Map) return notes;
  for (final entry in rawAn.entries) {
    if (notes.length >= kMaxActionNoteEntries) break;
    if (entry.key is! String || entry.value is! String) continue;
    final key = (entry.key as String).trim();
    if (key.isEmpty || key.length > kMaxActionIdChars) continue;
    final clamped = clampActionNote(entry.value as String);
    if (clamped.trim().isNotEmpty) {
      notes[key] = clamped;
    }
  }
  return notes;
}

Map<String, Object?> _toStringKeyMap(Map<dynamic, dynamic> raw) =>
    <String, Object?>{
      for (final entry in raw.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };

String _readString(Object? value, {String fallback = ''}) =>
    value is String ? value : fallback;

int _readInt(Object? value, {required int fallback}) =>
    value is int ? value : fallback;

List<String> _parseStringList(Object? raw) {
  final result = <String>[];
  if (raw is! List) return result;
  for (final item in raw) {
    if (item is String && item.trim().isNotEmpty) {
      result.add(item.trim());
    }
  }
  return result;
}

List<RolePortal> _parsePortals(Object? raw) {
  final result = <RolePortal>[];
  if (raw is! List) return result;
  for (final item in raw) {
    if (item is Map) {
      result.add(RolePortal.fromJson(_toStringKeyMap(item)));
    }
  }
  return result;
}

List<StatementItem> _parseStatements(Object? raw) {
  final result = <StatementItem>[];
  if (raw is! List) return result;
  for (final item in raw) {
    if (item is Map) {
      result.add(StatementItem.fromJson(_toStringKeyMap(item)));
    }
  }
  return result;
}

Map<PreferenceAxis, double> _parseAxisPositions(
  Object? raw,
  Map<PreferenceAxis, double>? fallback,
) {
  final result = <PreferenceAxis, double>{
    for (final axis in PreferenceAxis.values)
      axis: (fallback?[axis] ?? 0.5).clamp(0.0, 1.0),
  };
  if (raw is! Map) return result;
  for (final entry in raw.entries) {
    final axis = PreferenceAxis.tryFromWire(entry.key);
    if (axis != null && entry.value is num) {
      result[axis] = (entry.value as num).toDouble().clamp(0.0, 1.0);
    }
  }
  return result;
}
