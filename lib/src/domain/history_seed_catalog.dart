/// Bundled anonymous seed catalog for entry-level History BA roles and search
/// tools across non-defense employers in progressive U.S. regions.
///
/// Contains zero personal, university, or identifying local employer details.
library;

import 'models.dart';

/// Immutable bundled dataset covering 24 concrete non-defense roles (16 career
/// archetypes plus 8 verified open Summer/Post-Grad 2027 listings), 8 tracks,
/// 4 resume templates, 4 writing-sample guide items, 5 alumni prompts,
/// 21 boards plus 5 boolean queries, 10 target employers to watch,
/// 10 progressive hubs, 4 hiring waves, and 6 monthly milestones.
class HistorySeedCatalog {
  const HistorySeedCatalog();

  /// Shared singleton instance for production boot and tests.
  static const HistorySeedCatalog instance = HistorySeedCatalog();

  /// Default normalized axis positions inherited by custom roles per track.
  static const Map<CareerTrackId, Map<PreferenceAxis, double>> trackDefaults =
      <CareerTrackId, Map<PreferenceAxis, double>>{
        CareerTrackId.maritimeHeritage: <PreferenceAxis, double>{
          PreferenceAxis.dailyMedium: 0.15,
          PreferenceAxis.publicIntensity: 0.85,
          PreferenceAxis.workSetting: 0.10,
          PreferenceAxis.careerHorizon: 0.55,
          PreferenceAxis.subjectVsPay: 0.10,
        },
        CareerTrackId.medicalHistoryHealth: <PreferenceAxis, double>{
          PreferenceAxis.dailyMedium: 0.55,
          PreferenceAxis.publicIntensity: 0.45,
          PreferenceAxis.workSetting: 0.50,
          PreferenceAxis.careerHorizon: 0.55,
          PreferenceAxis.subjectVsPay: 0.25,
        },
        CareerTrackId.publicHistoryParks: <PreferenceAxis, double>{
          PreferenceAxis.dailyMedium: 0.20,
          PreferenceAxis.publicIntensity: 0.90,
          PreferenceAxis.workSetting: 0.10,
          PreferenceAxis.careerHorizon: 0.70,
          PreferenceAxis.subjectVsPay: 0.20,
        },
        CareerTrackId.archivesDigitalHumanities: <PreferenceAxis, double>{
          PreferenceAxis.dailyMedium: 0.80,
          PreferenceAxis.publicIntensity: 0.20,
          PreferenceAxis.workSetting: 0.55,
          PreferenceAxis.careerHorizon: 0.50,
          PreferenceAxis.subjectVsPay: 0.35,
        },
        CareerTrackId.preservationCrm: <PreferenceAxis, double>{
          PreferenceAxis.dailyMedium: 0.55,
          PreferenceAxis.publicIntensity: 0.35,
          PreferenceAxis.workSetting: 0.55,
          PreferenceAxis.careerHorizon: 0.25,
          PreferenceAxis.subjectVsPay: 0.65,
        },
        CareerTrackId.documentaryPublishingMedia: <PreferenceAxis, double>{
          PreferenceAxis.dailyMedium: 0.90,
          PreferenceAxis.publicIntensity: 0.25,
          PreferenceAxis.workSetting: 0.85,
          PreferenceAxis.careerHorizon: 0.45,
          PreferenceAxis.subjectVsPay: 0.35,
        },
        CareerTrackId.policyLegalAdvocacy: <PreferenceAxis, double>{
          PreferenceAxis.dailyMedium: 0.95,
          PreferenceAxis.publicIntensity: 0.25,
          PreferenceAxis.workSetting: 0.95,
          PreferenceAxis.careerHorizon: 0.15,
          PreferenceAxis.subjectVsPay: 0.90,
        },
        CareerTrackId.museumOpsDevelopment: <PreferenceAxis, double>{
          PreferenceAxis.dailyMedium: 0.65,
          PreferenceAxis.publicIntensity: 0.60,
          PreferenceAxis.workSetting: 0.70,
          PreferenceAxis.careerHorizon: 0.15,
          PreferenceAxis.subjectVsPay: 0.70,
        },
      };

  /// All 24 seeded non-defense roles across the 8 History BA career tracks
  /// (16 sample role archetypes plus 8 verified currently open 2027 listings).
  List<RoleEntry> get roles => _seededRoles;

  /// Four PII-free resume bullet translation templates editable locally.
  List<ResumeTemplate> get resumeTemplates => _resumeTemplates;

  /// Static guidance checklist for preparing a 3-to-5-page writing sample.
  List<WritingSampleGuideItem> get writingSampleGuideItems =>
      _writingSampleGuideItems;

  /// Practical questions for 15-minute alumni informational chats.
  List<String> get alumniChatPrompts => _alumniChatPrompts;

  /// Twenty-one verified niche boards plus five boolean query launchers.
  List<SearchResource> get searchResources => _searchResources;

  /// Ten target museums, archives, and heritage employers to monitor for future
  /// openings (distinct from currently open listings).
  List<TargetEmployer> get targetEmployers => _targetEmployers;

  /// Ten progressive U.S. geographic hubs tagged by [HubRegion].
  List<GeographicHub> get geographicHubs => _geographicHubs;

  /// Four distinct hiring waves across federal, museum, CRM, and nonprofit sectors.
  List<HiringWave> get hiringWaves => _hiringWaves;

  /// Six monthly milestones spanning December 2026 through June 2027.
  List<HiringWaveMilestone> get hiringMilestones => _hiringMilestones;

  /// Fourteen interactive Winter Break and Spring 2027 Action Plan items.
  List<ActionPlanItem> get actionPlanItems => _actionPlanItems;
}

const List<RoleEntry> _seededRoles = <RoleEntry>[
  // Track 1: Maritime Museums and Coastal Heritage
  RoleEntry(
    id: 'mystic-seaport-interpreter',
    track: CareerTrackId.maritimeHeritage,
    title: 'Historical Interpreter or Collections Assistant',
    company: 'Mystic Seaport Museum',
    location: 'Mystic, CT',
    isDirectSubjectMatch: true,
    isPermanentFullTime: false,
    hasBaGrowthPath: false,
    salaryRange: r'$38k-$48k/yr (est.)',
    workSetting: 'On-site vessels & museum village',
    typicalSchedule: 'Seasonal or Wed-Sun shifts',
    hiringWindow: 'Jan-Apr (Spring & Summer)',
    keySkills: <String>[
      'Public Interpretation',
      'Maritime Research',
      'Cataloging',
      'Audience Q&A',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Mystic Seaport Museum Jobs',
        url: 'https://www.mysticseaport.org/location/mystic-seaport-jobs-employment/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.10,
      PreferenceAxis.publicIntensity: 0.85,
      PreferenceAxis.workSetting: 0.05,
      PreferenceAxis.careerHorizon: 0.80,
      PreferenceAxis.subjectVsPay: 0.05,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't1-r1-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Walk visitors through historic wooden vessels and waterfront trade shops, translating 19th- and 20th-century maritime life into clear stories.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.publicIntensity,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't1-r1-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Research ship logs, crew manifests, and maritime artifacts in the collections library to update gallery scripts.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.subjectVsPay,
        ],
      ),
      StatementItem(
        id: 't1-r1-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Assist collections staff with object intake, basic cataloging, and exhibit prep between tour groups.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't1-r1-s4',
        category: StatementCategory.whyYouFit,
        text: 'Direct match for an interest in maritime history and working around real historic vessels instead of a generic office.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.subjectVsPay,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't1-r1-s5',
        category: StatementCategory.whyYouFit,
        text: 'Uses your ability to turn primary-source research into engaging narratives for non-specialist audiences.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 't1-r1-s6',
        category: StatementCategory.whyYouFit,
        text: 'Builds hands-on museum credentials at the largest independent maritime museum in the United States.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't1-r1-s7',
        category: StatementCategory.honestTradeoff,
        text: 'Entry pay is modest, and front-line interpreter positions often require weekend shifts and standing outdoors in New England weather.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.subjectVsPay,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't1-r1-s8',
        category: StatementCategory.honestTradeoff,
        text: 'Many first roles are seasonal rather than year-round, and moving into senior curatorial jobs usually requires a graduate degree.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
    ],
  ),
  RoleEntry(
    id: 'crmm-educator',
    track: CareerTrackId.maritimeHeritage,
    title: 'Museum Educator or Visitor Experience Specialist',
    company: 'Columbia River Maritime Museum',
    location: 'Astoria, OR',
    isDirectSubjectMatch: true,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    salaryRange: r'$40k-$50k/yr (est.)',
    workSetting: 'On-site coastal museum galleries',
    typicalSchedule: 'Full-time with peak-season weekends',
    hiringWindow: 'Rolling & Spring (Feb-Jun)',
    keySkills: <String>[
      'School Group Programs',
      'Interpretive Kits',
      'Volunteer Coordination',
      'Gallery Operations',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'CRMM Current Openings',
        url: 'https://www.crmm.org/current-job-openings.html',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.20,
      PreferenceAxis.publicIntensity: 0.85,
      PreferenceAxis.workSetting: 0.15,
      PreferenceAxis.careerHorizon: 0.25,
      PreferenceAxis.subjectVsPay: 0.15,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't1-r2-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Lead school groups and adult visitors through galleries covering Pacific Northwest shipping, shipwrecks, and maritime rescue history.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.publicIntensity,
          PreferenceAxis.dailyMedium,
        ],
      ),
      StatementItem(
        id: 't1-r2-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Prepare hands-on education kits and update interpretive materials using regional maritime archives.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.subjectVsPay,
        ],
      ),
      StatementItem(
        id: 't1-r2-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Coordinate daily gallery operations, volunteer docents, and special waterfront events with a tight-knit museum staff.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.publicIntensity,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't1-r2-s4',
        category: StatementCategory.whyYouFit,
        text: 'Connects maritime history directly to public teaching in a progressive Pacific Northwest coastal community.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.subjectVsPay,
          PreferenceAxis.publicIntensity,
        ],
      ),
      StatementItem(
        id: 't1-r2-s5',
        category: StatementCategory.whyYouFit,
        text: 'Small-to-mid-sized museum staffing lets a BA wear multiple hats across education, exhibits, and outreach early on.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't1-r2-s6',
        category: StatementCategory.whyYouFit,
        text: 'Clear stepping stone into museum education management without needing an immediate master\'s degree.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't1-r2-s7',
        category: StatementCategory.honestTradeoff,
        text: 'Smaller coastal town setting with a smaller young-adult social scene than Portland or Seattle.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 't1-r2-s8',
        category: StatementCategory.honestTradeoff,
        text: 'High daily public interaction and regular weekend scheduling during peak tourist months.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.publicIntensity,
          PreferenceAxis.workSetting,
        ],
      ),
    ],
  ),

  // Track 2: Medical History, Bioethics, and Health Museums
  RoleEntry(
    id: 'mutter-museum-educator',
    track: CareerTrackId.medicalHistoryHealth,
    title: 'Museum Educator or Historical Medical Library Assistant',
    company: 'Mutter Museum / College of Physicians of Philadelphia',
    location: 'Philadelphia, PA',
    isDirectSubjectMatch: true,
    isPermanentFullTime: true,
    hasBaGrowthPath: false,
    salaryRange: r'$42k-$52k/yr (est.)',
    workSetting: 'On-site medical museum & rare-book library',
    typicalSchedule: 'Full-time with weekend gallery coverage',
    hiringWindow: 'Rolling & Spring (Feb-Jun)',
    keySkills: <String>[
      'Medical History',
      'Rare Book Reference',
      'Public Lectures',
      'Sensitive Topic Framing',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'College of Physicians Careers',
        url: 'https://collegeofphysicians.org/about/work-with-us',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.30,
      PreferenceAxis.publicIntensity: 0.75,
      PreferenceAxis.workSetting: 0.25,
      PreferenceAxis.careerHorizon: 0.75,
      PreferenceAxis.subjectVsPay: 0.10,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't2-r3-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Guide visitors and medical students through exhibits on historical surgery, wartime trauma care, and public health history.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.publicIntensity,
          PreferenceAxis.subjectVsPay,
        ],
      ),
      StatementItem(
        id: 't2-r3-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Field reference inquiries or assist staff in the Historical Medical Library with rare books, case notebooks, and medical artifacts.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't2-r3-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Help develop public lecture programs that connect historical medicine to contemporary ethics and patient care.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 't2-r3-s4',
        category: StatementCategory.whyYouFit,
        text: 'Rare independent institutional home where wartime field medicine and medical history are the core civilian mission.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 't2-r3-s5',
        category: StatementCategory.whyYouFit,
        text: 'Combines primary-source historical literacy with clear, respectful public communication around sensitive medical topics.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.publicIntensity,
          PreferenceAxis.dailyMedium,
        ],
      ),
      StatementItem(
        id: 't2-r3-s6',
        category: StatementCategory.whyYouFit,
        text: 'Based in Philadelphia, one of the strongest and most affordable progressive East Coast hubs for medical history.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 't2-r3-s7',
        category: StatementCategory.honestTradeoff,
        text: 'Museum educator and visitor-facing roles start on nonprofit museum pay scales and include weekend gallery coverage.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.subjectVsPay,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't2-r3-s8',
        category: StatementCategory.honestTradeoff,
        text: 'Moving from assistant roles into professional medical librarian or curator titles requires an MLIS or graduate degree.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
    ],
  ),
  RoleEntry(
    id: 'hastings-center-research',
    track: CareerTrackId.medicalHistoryHealth,
    title: 'Research Assistant or Project Associate (Bioethics)',
    company: 'The Hastings Center',
    location: 'Garrison, NY (Hudson Valley)',
    isDirectSubjectMatch: true,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    salaryRange: r'$48k-$60k/yr (est.)',
    workSetting: 'Hybrid office & research campus',
    typicalSchedule: 'Monday-Friday ~40 hrs/wk',
    hiringWindow: 'Winter & Spring (Jan-May)',
    keySkills: <String>[
      'Literature Synthesis',
      'Citation Fact-Checking',
      'Grant Reporting',
      'Bioethics Research',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'The Hastings Center Jobs',
        url: 'https://www.thehastingscenter.org/jobs-fellowships/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.90,
      PreferenceAxis.publicIntensity: 0.20,
      PreferenceAxis.workSetting: 0.85,
      PreferenceAxis.careerHorizon: 0.40,
      PreferenceAxis.subjectVsPay: 0.45,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't2-r4-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Conduct literature and historical background research on medical ethics, triage standards, clinical research rules, and health equity.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.subjectVsPay,
        ],
      ),
      StatementItem(
        id: 't2-r4-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Draft meeting summaries, edit grant reports, and check citations for senior bioethics scholars and journal editors.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.publicIntensity,
        ],
      ),
      StatementItem(
        id: 't2-r4-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Coordinate working groups of clinicians, historians, and policy experts meeting remotely or on campus.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 't2-r4-s4',
        category: StatementCategory.whyYouFit,
        text: 'Connects an interest in field medicine and medical history to active questions about medical ethics and health policy.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 't2-r4-s5',
        category: StatementCategory.whyYouFit,
        text: 'Rewards careful reading, synthesis of complex arguments, and clear academic or public-facing writing.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 't2-r4-s6',
        category: StatementCategory.whyYouFit,
        text: 'Strong launchpad if you later consider an MA, MPH, or JD, while paying a full-time research salary now.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.careerHorizon,
          PreferenceAxis.subjectVsPay,
        ],
      ),
      StatementItem(
        id: 't2-r4-s7',
        category: StatementCategory.honestTradeoff,
        text: 'Heavily desk-based reading, editing, and project coordination with very little physical artifact or museum-floor work.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.workSetting,
          PreferenceAxis.dailyMedium,
        ],
      ),
      StatementItem(
        id: 't2-r4-s8',
        category: StatementCategory.honestTradeoff,
        text: 'Small research institute in the Hudson Valley, so openings appear sporadically rather than on a high-volume hiring schedule.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
    ],
  ),

  // Track 3: Public History, Historic Sites, and NPS Interpretation
  RoleEntry(
    id: 'nps-interpretive-ranger',
    track: CareerTrackId.publicHistoryParks,
    title: 'Interpretive Park Ranger or Park Guide (GS-5)',
    company: 'National Park Service (WWII Home Front & Maritime Parks)',
    location: 'SF Bay Area, CA; Boston, MA; Seattle, WA',
    isDirectSubjectMatch: true,
    isPermanentFullTime: false,
    hasBaGrowthPath: true,
    salaryRange: r'$41k-$52k/yr equiv. (GS-5)',
    workSetting: 'On-site historic piers, shipyards & visitor centers',
    typicalSchedule: 'Seasonal (1,039 hrs), weekends included',
    hiringWindow: 'Oct-Jan (24-48 hr applicant caps)',
    keySkills: <String>[
      'Public Speaking',
      'Federal Resume',
      'Oral History',
      'Visitor Orientation',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'NPS Work With Us',
        url: 'https://www.nps.gov/aboutus/workwithus.htm',
      ),
      RolePortal(
        label: 'USAJOBS Portal',
        url: 'https://www.usajobs.gov/',
        isSearchQuery: true,
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.15,
      PreferenceAxis.publicIntensity: 0.95,
      PreferenceAxis.workSetting: 0.05,
      PreferenceAxis.careerHorizon: 0.75,
      PreferenceAxis.subjectVsPay: 0.15,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't3-r5-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Deliver 45-minute ranger talks at historic WWII shipyards, piers, or visitor centers, answering unplanned questions from diverse audiences.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.publicIntensity,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't3-r5-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Staff the visitor center desk, orient families to historic vessels or exhibits, and keep daily interpretive logs.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.publicIntensity,
          PreferenceAxis.dailyMedium,
        ],
      ),
      StatementItem(
        id: 't3-r5-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Research oral histories and park archives during quiet hours to design a new thematic walking tour.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.subjectVsPay,
        ],
      ),
      StatementItem(
        id: 't3-r5-s4',
        category: StatementCategory.whyYouFit,
        text: 'A History BA with 24+ semester hours directly qualifies you for civilian Department of the Interior GS-5 interpretive roles without a graduate degree.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't3-r5-s5',
        category: StatementCategory.whyYouFit,
        text: 'Puts WWII home-front and maritime heritage sites right at the center of your workday in major progressive metros.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.subjectVsPay,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't3-r5-s6',
        category: StatementCategory.whyYouFit,
        text: 'Builds federal service credit and a clear internal merit path toward permanent GS-7/9 park interpretation or cultural resource careers.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't3-r5-s7',
        category: StatementCategory.honestTradeoff,
        text: 'Federal seasonal appointments typically last six months (1,039 hours), requiring off-season temporary work until you win a permanent slot.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't3-r5-s8',
        category: StatementCategory.honestTradeoff,
        text: 'Navigating USAJOBS federal resume rules and tight 24-to-48-hour applicant caps takes early winter prep and patience with slow HR timelines.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
    ],
  ),
  RoleEntry(
    id: 'historic-new-england-site',
    track: CareerTrackId.publicHistoryParks,
    title: 'Museum Guide, Site Operations, or Preservation Assistant',
    company: 'Historic New England',
    location: 'Boston, MA & New England Properties',
    isDirectSubjectMatch: false,
    isPermanentFullTime: false,
    hasBaGrowthPath: true,
    salaryRange: r'$40k-$50k/yr (est.)',
    workSetting: 'On-site historic properties & Boston HQ',
    typicalSchedule: 'May-Oct seasonal sites or HQ full-time',
    hiringWindow: 'Feb-May (Spring Site Season)',
    keySkills: <String>[
      'Historic House Tours',
      'Environmental Monitoring',
      'Program Logistics',
      'Community Outreach',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Historic New England Careers',
        url: 'https://www.historicnewengland.org/get-involved/career-opportunities/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.25,
      PreferenceAxis.publicIntensity: 0.80,
      PreferenceAxis.workSetting: 0.15,
      PreferenceAxis.careerHorizon: 0.65,
      PreferenceAxis.subjectVsPay: 0.30,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't3-r6-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Open a historic property, check environmental humidity monitors, and lead small-group tours grounded in social and material history.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.publicIntensity,
        ],
      ),
      StatementItem(
        id: 't3-r6-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Assist regional site managers with public program logistics, school visits, and community partnerships.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.publicIntensity,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't3-r6-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Log visitor feedback and help document conservation needs or archival research requests from the central office.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 't3-r6-s4',
        category: StatementCategory.whyYouFit,
        text: 'Lets you work inside authentic historic spaces while learning how a major regional heritage nonprofit operates behind the scenes.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 't3-r6-s5',
        category: StatementCategory.whyYouFit,
        text: 'Ideal test bed for deciding whether you enjoy live public interpretation, site management, or collections work most.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.publicIntensity,
          PreferenceAxis.careerHorizon,
        ],
      ),
      StatementItem(
        id: 't3-r6-s6',
        category: StatementCategory.whyYouFit,
        text: 'Strong network across New England museums, archives, and preservation groups.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't3-r6-s7',
        category: StatementCategory.honestTradeoff,
        text: 'Entry-level property roles are frequently part-time or seasonal (May through October) with weekend hours required.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.careerHorizon,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't3-r6-s8',
        category: StatementCategory.honestTradeoff,
        text: 'Full-time salaried roles at the Boston headquarters are competitive and often go to candidates with prior seasonal site experience.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
    ],
  ),

  // Track 4: Archives, Special Collections, and Digital Humanities
  RoleEntry(
    id: 'nara-archives-technician',
    track: CareerTrackId.archivesDigitalHumanities,
    title: 'Archives Technician (GS-5)',
    company: 'National Archives and Records Administration (NARA)',
    location: 'College Park, MD; DC; San Bruno, CA; Seattle, WA; Boston, MA',
    isDirectSubjectMatch: true,
    isPermanentFullTime: true,
    hasBaGrowthPath: false,
    salaryRange: r'$42k-$54k/yr (GS-5 locality)',
    workSetting: 'On-site archival stacks & research rooms',
    typicalSchedule: 'Monday-Friday 40 hrs/wk',
    hiringWindow: 'Rolling via USAJOBS',
    keySkills: <String>[
      'Archival Finding Aids',
      'Document Rehousing',
      'Catalog Entry',
      'Researcher Support',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'NARA Careers',
        url: 'https://www.archives.gov/careers',
      ),
      RolePortal(
        label: 'NARA USAJOBS',
        url: 'https://nara.usajobs.gov/',
        isSearchQuery: true,
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.70,
      PreferenceAxis.publicIntensity: 0.25,
      PreferenceAxis.workSetting: 0.45,
      PreferenceAxis.careerHorizon: 0.75,
      PreferenceAxis.subjectVsPay: 0.25,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't4-r7-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Pull archival record boxes, including 20th-century federal, maritime, and wartime medical records, from climate-controlled stacks for researchers.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.subjectVsPay,
        ],
      ),
      StatementItem(
        id: 't4-r7-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Rehouse fragile documents in acid-free folders, verify box inventories, and enter item-level descriptions into the NARA catalog.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.publicIntensity,
        ],
      ),
      StatementItem(
        id: 't4-r7-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Help genealogists, journalists, and historians navigate finding aids in the research room.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 't4-r7-s4',
        category: StatementCategory.whyYouFit,
        text: 'Direct daily contact with authentic primary sources at an independent civilian federal agency, including WWII and maritime federal records.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.subjectVsPay,
          PreferenceAxis.dailyMedium,
        ],
      ),
      StatementItem(
        id: 't4-r7-s5',
        category: StatementCategory.whyYouFit,
        text: 'Any bachelor\'s degree qualifies you for GS-5 entry, giving you stable federal benefits and a predictable 40-hour schedule.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 't4-r7-s6',
        category: StatementCategory.whyYouFit,
        text: 'Lets you test archival work from the inside before deciding whether to invest in an MLIS degree.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't4-r7-s7',
        category: StatementCategory.honestTradeoff,
        text: 'Early technician work includes repetitive box shelving, filing, and physical cart handling in chilly archival stacks.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 't4-r7-s8',
        category: StatementCategory.honestTradeoff,
        text: 'Advancing beyond technician grades (GS-5 to GS-7) into senior Archivist roles usually requires graduate coursework or an MLIS.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
    ],
  ),
  RoleEntry(
    id: 'internet-archive-digitization',
    track: CareerTrackId.archivesDigitalHumanities,
    title: 'Archival Digitization or Metadata Specialist',
    company: 'Internet Archive',
    location: 'San Francisco, CA & Regional Scanning Centers',
    isDirectSubjectMatch: false,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    salaryRange: r'$48k-$58k/yr (est.)',
    workSetting: 'On-site scanning center or hybrid desk',
    typicalSchedule: 'Monday-Friday 40 hrs/wk',
    hiringWindow: 'Rolling (Year-Round)',
    keySkills: <String>[
      'Metadata Cleanup',
      'Digital Preservation',
      'Quality Control',
      'Catalog Workflows',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Internet Archive Jobs',
        url: 'https://archive.org/about/jobs.php',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.85,
      PreferenceAxis.publicIntensity: 0.15,
      PreferenceAxis.workSetting: 0.65,
      PreferenceAxis.careerHorizon: 0.25,
      PreferenceAxis.subjectVsPay: 0.50,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't4-r8-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Digitize historical books, pamphlets, or microfilm using specialized book-scanning stations and inspect image quality.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't4-r8-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Clean bibliographic metadata, verify publication dates, and tag digital collections so researchers can search them accurately.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.publicIntensity,
        ],
      ),
      StatementItem(
        id: 't4-r8-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Collaborate with partner libraries and digital humanities teams to troubleshoot cataloging scripts or ingestion queues.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 't4-r8-s4',
        category: StatementCategory.whyYouFit,
        text: 'Combines historical literacy and love of primary texts with practical digital preservation skills valued across libraries and tech.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 't4-r8-s5',
        category: StatementCategory.whyYouFit,
        text: 'Progressive, mission-driven Bay Area nonprofit workplace that hires BAs directly without requiring an MLIS upfront.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't4-r8-s6',
        category: StatementCategory.whyYouFit,
        text: 'Builds technical metadata and workflow skills that open doors in digital humanities and information management.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't4-r8-s7',
        category: StatementCategory.honestTradeoff,
        text: 'Scanning and metadata cleanup can feel repetitive and production-oriented compared to original historical research.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 't4-r8-s8',
        category: StatementCategory.honestTradeoff,
        text: 'Nonprofit tech salaries in San Francisco are tighter against local housing costs than commercial tech jobs.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
    ],
  ),

  // Track 5: Historic Preservation and Cultural Resource Management
  RoleEntry(
    id: 'esa-cultural-resources',
    track: CareerTrackId.preservationCrm,
    title: 'Assistant Architectural Historian or Cultural Resources Tech',
    company: 'Environmental Science Associates (ESA)',
    location: 'San Francisco, LA, Seattle, or Portland',
    isDirectSubjectMatch: false,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    salaryRange: r'$50k-$62k/yr (est.)',
    workSetting: 'Hybrid office + regional site surveys',
    typicalSchedule: 'Monday-Friday with occasional field travel',
    hiringWindow: 'Jan-May (CRM Field Season)',
    keySkills: <String>[
      'Sanborn Map Research',
      'Section 106 / CEQA',
      'Historic Context Reports',
      'Field Photography',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'ESA Job Openings',
        url: 'https://esassoc.com/job-openings/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.55,
      PreferenceAxis.publicIntensity: 0.25,
      PreferenceAxis.workSetting: 0.45,
      PreferenceAxis.careerHorizon: 0.25,
      PreferenceAxis.subjectVsPay: 0.70,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't5-r9-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Research historic Sanborn fire insurance maps, city directories, and archival photos to document buildings, bridges, or waterfront structures.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 't5-r9-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Visit project sites with senior historians to photograph historic architecture and verify field conditions for Section 106 or CEQA reviews.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 't5-r9-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Draft historic context statements and National Register eligibility sections in clear, structured compliance reports.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.publicIntensity,
        ],
      ),
      StatementItem(
        id: 't5-r9-s4',
        category: StatementCategory.whyYouFit,
        text: 'Uses primary-source archival digging and clear historical writing every day on civilian public infrastructure and waterfront projects.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 't5-r9-s5',
        category: StatementCategory.whyYouFit,
        text: 'Pays better than most entry-level museum jobs and offers full-time salaried roles with employee ownership benefits.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 't5-r9-s6',
        category: StatementCategory.whyYouFit,
        text: 'Under federal 36 CFR Part 61 rules, two years of full-time experience lets a BA qualify professionally even without an MA.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't5-r9-s7',
        category: StatementCategory.honestTradeoff,
        text: 'Client-driven consulting pace with strict billable-hour tracking and tight regulatory deadlines.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 't5-r9-s8',
        category: StatementCategory.honestTradeoff,
        text: 'Compliance writing follows formal legal templates rather than open-ended narrative storytelling, and site visits involve regional travel.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
    ],
  ),
  RoleEntry(
    id: 'national-trust-preservation',
    track: CareerTrackId.preservationCrm,
    title: 'Preservation Associate or Grants & Programs Coordinator',
    company: 'National Trust for Historic Preservation',
    location: 'Washington, D.C. (or SF, Chicago, Boston field offices)',
    isDirectSubjectMatch: false,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    salaryRange: r'$46k-$58k/yr (est.)',
    workSetting: 'Hybrid nonprofit office',
    typicalSchedule: 'Monday-Friday 40 hrs/wk',
    hiringWindow: 'Feb-Jun (Just-in-Time)',
    keySkills: <String>[
      'Grant Review',
      'Policy Briefs',
      'Partner Coordination',
      'Advocacy Toolkits',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'National Trust Jobs',
        url: 'https://savingplaces.org/jobs',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.70,
      PreferenceAxis.publicIntensity: 0.45,
      PreferenceAxis.workSetting: 0.80,
      PreferenceAxis.careerHorizon: 0.20,
      PreferenceAxis.subjectVsPay: 0.60,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't5-r10-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Review grant applications from local historical societies and community preservation groups seeking funds to restore threatened sites.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 't5-r10-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Research the historical significance of nominated landmarks and draft short policy briefs or public campaign summaries.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 't5-r10-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Coordinate webinars, partner calls, and advocacy toolkits with regional preservation officers across multiple states.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.publicIntensity,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't5-r10-s4',
        category: StatementCategory.whyYouFit,
        text: 'Connects historical research directly to progressive community advocacy and saving physical heritage sites.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 't5-r10-s5',
        category: StatementCategory.whyYouFit,
        text: 'Values strong writing, organization, and historical judgment over specialized graduate credentials at entry level.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't5-r10-s6',
        category: StatementCategory.whyYouFit,
        text: 'Offers hybrid office flexibility in major progressive metro hubs and strong visibility into the broader preservation field.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 't5-r10-s7',
        category: StatementCategory.honestTradeoff,
        text: 'More program administration, grant tracking, and coalition emails than hands-on archival or fieldwork time.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't5-r10-s8',
        category: StatementCategory.honestTradeoff,
        text: 'National nonprofit budgets mean modest starting pay relative to D.C. or Bay Area living costs.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
    ],
  ),

  // Track 6: Documentary, Publishing, and Historical Media
  RoleEntry(
    id: 'gbh-archival-producer',
    track: CareerTrackId.documentaryPublishingMedia,
    title: 'Production Assistant or Archival Researcher',
    company: 'GBH / WGBH (American Experience, NOVA, FRONTLINE)',
    location: 'Boston, MA',
    isDirectSubjectMatch: true,
    isPermanentFullTime: false,
    hasBaGrowthPath: true,
    salaryRange: r'$48k-$58k/yr (project term)',
    workSetting: 'Hybrid studio & archival research',
    typicalSchedule: '6-12 mo film contracts, deadline peaks',
    hiringWindow: 'Rolling & Spring (Feb-Jun)',
    keySkills: <String>[
      'Archival Footage Research',
      'Fact-Checking',
      'Rights Clearance',
      'Interview Prep',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'GBH Careers',
        url: 'https://www.gbh.org/about/careers',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.85,
      PreferenceAxis.publicIntensity: 0.30,
      PreferenceAxis.workSetting: 0.80,
      PreferenceAxis.careerHorizon: 0.65,
      PreferenceAxis.subjectVsPay: 0.30,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't6-r11-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Search NARA film vaults, university archives, and historical photo libraries for authentic footage matching a documentary script.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.subjectVsPay,
        ],
      ),
      StatementItem(
        id: 't6-r11-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Fact-check interview transcripts, verify dates and historical claims, and log archival licensing clearances in production spreadsheets.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't6-r11-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Prep interview briefing packets for producers and coordinate logistics for historian interviews.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 't6-r11-s4',
        category: StatementCategory.whyYouFit,
        text: 'Turns historical research, WWII/medical/maritime curiosity, and archival detective work into stories seen by millions.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 't6-r11-s5',
        category: StatementCategory.whyYouFit,
        text: 'Zero graduate-degree gate; producers care about accuracy, resourcefulness, and crisp research memos.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't6-r11-s6',
        category: StatementCategory.whyYouFit,
        text: 'Mission-driven public media environment in a progressive, museum-rich East Coast city.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 't6-r11-s7',
        category: StatementCategory.honestTradeoff,
        text: 'Many entry roles are project-funded contracts (6 to 12 months) tied to a specific film grant cycle rather than permanent staff seats.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't6-r11-s8',
        category: StatementCategory.honestTradeoff,
        text: 'Tight broadcast deadlines and detail-heavy rights/clearance spreadsheets take up more time than glamorous shoot days.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
    ],
  ),
  RoleEntry(
    id: 'ww-norton-editorial',
    track: CareerTrackId.documentaryPublishingMedia,
    title: 'Editorial Assistant (History & Trade Nonfiction)',
    company: 'W. W. Norton & Company',
    location: 'New York, NY',
    isDirectSubjectMatch: true,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    salaryRange: r'$50k-$54k/yr (est.)',
    workSetting: 'Hybrid NYC publishing office',
    typicalSchedule: 'Monday-Friday 40 hrs/wk',
    hiringWindow: 'Feb-Jun (Just-in-Time)',
    keySkills: <String>[
      'Reader Reports',
      'Footnote Checking',
      'Author Coordination',
      'Copywriting',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'W. W. Norton Careers',
        url: 'https://wwnorton.atsondemand.com/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.95,
      PreferenceAxis.publicIntensity: 0.25,
      PreferenceAxis.workSetting: 0.90,
      PreferenceAxis.careerHorizon: 0.20,
      PreferenceAxis.subjectVsPay: 0.35,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't6-r12-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Read incoming nonfiction history proposals and write concise reader reports evaluating argument, sources, and audience appeal.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.subjectVsPay,
        ],
      ),
      StatementItem(
        id: 't6-r12-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Check manuscript footnotes, map captions, and photo permissions while coordinating schedules between authors and copyeditors.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't6-r12-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Manage an acquiring editor inbox, draft jacket copy, and sit in on weekly editorial board meetings.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.workSetting,
          PreferenceAxis.publicIntensity,
        ],
      ),
      StatementItem(
        id: 't6-r12-s4',
        category: StatementCategory.whyYouFit,
        text: 'Surrounds you with serious historical writing, including maritime and WWII nonfiction, while rewarding sharp editorial judgment.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 't6-r12-s5',
        category: StatementCategory.whyYouFit,
        text: 'No graduate school required to climb from Editorial Assistant to Associate Editor and Acquiring Editor.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't6-r12-s6',
        category: StatementCategory.whyYouFit,
        text: 'Independent, employee-owned structure avoids corporate conglomerate churn and values long-term literary quality.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't6-r12-s7',
        category: StatementCategory.honestTradeoff,
        text: r'Entry-level NYC publishing salaries cluster around $50,000 to $53,000, which requires careful budgeting or roommates in New York.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 't6-r12-s8',
        category: StatementCategory.honestTradeoff,
        text: 'The first 18 months involve heavy administrative support (schedules, contracts, mailings) alongside reading and editing.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
    ],
  ),

  // Track 7: Progressive Policy, Health Research, and Legal Advocacy
  RoleEntry(
    id: 'kff-health-policy-ra',
    track: CareerTrackId.policyLegalAdvocacy,
    title: 'Research Assistant (Health Policy & Communications)',
    company: 'KFF (Kaiser Family Foundation)',
    location: 'San Francisco, CA or Washington, D.C.',
    isDirectSubjectMatch: true,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    salaryRange: r'$58k-$80k/yr (SF/DC)',
    workSetting: 'Hybrid policy research office',
    typicalSchedule: 'Monday-Friday 40 hrs/wk',
    hiringWindow: 'Feb-Jun (Just-in-Time)',
    keySkills: <String>[
      'Policy Briefs',
      'Regulatory Research',
      'Spreadsheet Analysis',
      'Plain-English Explainers',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'KFF Employment',
        url: 'https://www.kff.org/about-us/employment-opportunities/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.95,
      PreferenceAxis.publicIntensity: 0.25,
      PreferenceAxis.workSetting: 0.95,
      PreferenceAxis.careerHorizon: 0.15,
      PreferenceAxis.subjectVsPay: 0.85,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't7-r13-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Trace federal and state healthcare regulations, summarize public health reports, and verify policy timelines for issue briefs.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't7-r13-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Clean structured tables in Excel or R/Stata, fact-check charts, and help draft plain-English explainers for journalists and lawmakers.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.subjectVsPay,
        ],
      ),
      StatementItem(
        id: 't7-r13-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Join policy analysts in reviewing how health coverage, rural hospitals, or emergency medicine funding affect patients.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 't7-r13-s4',
        category: StatementCategory.whyYouFit,
        text: 'Channels an interest in medicine and institutional history into high-impact public health policy work.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 't7-r13-s5',
        category: StatementCategory.whyYouFit,
        text: r'Pays meaningfully more at entry level ($55,000 to $80,000 depending on D.C. vs. San Francisco) than museums or publishing.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 't7-r13-s6',
        category: StatementCategory.whyYouFit,
        text: 'Rewards evidence-based synthesis, clear writing, and skepticism toward weak claims.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.careerHorizon,
        ],
      ),
      StatementItem(
        id: 't7-r13-s7',
        category: StatementCategory.honestTradeoff,
        text: 'Focuses on contemporary healthcare policy and data rather than 1940s historical narratives or archival artifacts.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 't7-r13-s8',
        category: StatementCategory.honestTradeoff,
        text: 'Requires comfort working with spreadsheets, basic quantitative tables, and fast policy news cycles.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
    ],
  ),
  RoleEntry(
    id: 'brennan-center-research',
    track: CareerTrackId.policyLegalAdvocacy,
    title: 'Research and Program Associate',
    company: 'Brennan Center for Justice',
    location: 'New York, NY or Washington, D.C.',
    isDirectSubjectMatch: false,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    salaryRange: r'$58k-$70k/yr (est.)',
    workSetting: 'Hybrid NYC or D.C. office',
    typicalSchedule: 'Monday-Friday 40 hrs/wk',
    hiringWindow: 'Feb-Jun (Just-in-Time)',
    keySkills: <String>[
      'Legal & Legislative Research',
      'Fact-Checking',
      'Source Verification',
      'Policy Writing',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Brennan Center Careers',
        url: 'https://www.brennancenter.org/about/careers',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.95,
      PreferenceAxis.publicIntensity: 0.25,
      PreferenceAxis.workSetting: 0.95,
      PreferenceAxis.careerHorizon: 0.15,
      PreferenceAxis.subjectVsPay: 0.95,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't7-r14-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Research historical precedents, state statutes, and archival records supporting voting rights, civil liberties, or justice reform reports.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 't7-r14-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Fact-check amicus briefs, legislative testimony, and op-eds under strict accuracy standards.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't7-r14-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Track state legislative developments and coordinate research calendars for attorneys and policy fellows.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 't7-r14-s4',
        category: StatementCategory.whyYouFit,
        text: 'Directly uses a History BA core strength: building airtight, source-backed arguments from messy documentary records.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 't7-r14-s5',
        category: StatementCategory.whyYouFit,
        text: 'Strong progressive mission alignment with a higher entry pay floor and benefits than heritage nonprofits.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 't7-r14-s6',
        category: StatementCategory.whyYouFit,
        text: 'Strong stepping stone if you ever decide to explore law school, journalism, or public policy leadership.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't7-r14-s7',
        category: StatementCategory.honestTradeoff,
        text: 'Farther removed from WWII medicine and maritime subjects; daily topics center on law, democracy, and current policy debates.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 't7-r14-s8',
        category: StatementCategory.honestTradeoff,
        text: 'Highly competitive applicant pools and intense pre-publication fact-checking deadlines.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
    ],
  ),

  // Track 8: Museum Operations, Education, and Grants/Development
  RoleEntry(
    id: 'chicago-history-development',
    track: CareerTrackId.museumOpsDevelopment,
    title: 'Development Associate or Grants Coordinator',
    company: 'Chicago History Museum',
    location: 'Chicago, IL',
    isDirectSubjectMatch: false,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    salaryRange: r'$48k-$58k/yr (est.)',
    workSetting: 'Hybrid museum office',
    typicalSchedule: 'Monday-Friday + occasional evening events',
    hiringWindow: 'Feb-Jun (Just-in-Time)',
    keySkills: <String>[
      'Grant Writing',
      'Donor Databases',
      'Budget Narratives',
      'Curator Liaison',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Chicago History Museum Careers',
        url: 'https://www.chicagohistory.org/careers',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.75,
      PreferenceAxis.publicIntensity: 0.55,
      PreferenceAxis.workSetting: 0.80,
      PreferenceAxis.careerHorizon: 0.10,
      PreferenceAxis.subjectVsPay: 0.70,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't8-r15-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Draft grant proposals to foundations and public humanities agencies explaining why upcoming exhibitions and education programs deserve funding.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.subjectVsPay,
        ],
      ),
      StatementItem(
        id: 't8-r15-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Maintain donor records, track sponsorship deliverables, and prepare briefing notes for museum leadership before funder meetings.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 't8-r15-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Meet with curators and educators to translate their historical projects into persuasive, budget-backed narratives.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 't8-r15-s4',
        category: StatementCategory.whyYouFit,
        text: 'Keeps you inside a real history museum while avoiding the MA/PhD bottleneck that stalls entry-level curatorial tracks.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't8-r15-s5',
        category: StatementCategory.whyYouFit,
        text: 'Rewards persuasive historical writing and clear organization, with faster salary progression than gallery-floor roles.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.subjectVsPay,
          PreferenceAxis.dailyMedium,
        ],
      ),
      StatementItem(
        id: 't8-r15-s6',
        category: StatementCategory.whyYouFit,
        text: 'Chicago offers major-city cultural density and transit at a noticeably lower housing cost than NYC or San Francisco.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 't8-r15-s7',
        category: StatementCategory.honestTradeoff,
        text: 'Focuses on funding, budgets, and donor stewardship rather than conducting original archival research yourself.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 't8-r15-s8',
        category: StatementCategory.honestTradeoff,
        text: 'Occasional evening donor receptions or fundraising galas disrupt a strict 9-to-5 rhythm.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.publicIntensity,
          PreferenceAxis.workSetting,
        ],
      ),
    ],
  ),
  RoleEntry(
    id: 'mnhs-museum-programs',
    track: CareerTrackId.museumOpsDevelopment,
    title: 'Historic Site Operations, Grants, or Public Programs Associate',
    company: 'Minnesota Historical Society (MNHS)',
    location: 'St. Paul / Minneapolis, MN',
    isDirectSubjectMatch: false,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    salaryRange: r'$48k-$60k/yr (est.)',
    workSetting: 'Hybrid museum HQ & statewide sites',
    typicalSchedule: 'Monday-Friday + seasonal program events',
    hiringWindow: 'Rolling & Spring (Feb-Jun)',
    keySkills: <String>[
      'Program Coordination',
      'Heritage Grants',
      'Event Budgets',
      'Cross-Team Ops',
    ],
    portals: <RolePortal>[
      RolePortal(label: 'MNHS Jobs', url: 'https://www.mnhs.org/jobs'),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.55,
      PreferenceAxis.publicIntensity: 0.65,
      PreferenceAxis.workSetting: 0.60,
      PreferenceAxis.careerHorizon: 0.15,
      PreferenceAxis.subjectVsPay: 0.70,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 't8-r16-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Coordinate public lectures, school field-trip schedules, or statewide heritage grant workshops across the 26-site MNHS network.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.publicIntensity,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't8-r16-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Manage program budgets, partner contracts, and post-event evaluation surveys for history exhibits and community projects.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 't8-r16-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Collaborate with curators, educators, and press staff to launch seasonal public history programming.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 't8-r16-s4',
        category: StatementCategory.whyYouFit,
        text: 'Large, union-friendly institutional employer with structured benefits, internal mobility, and genuine public-history scale.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.careerHorizon,
          PreferenceAxis.subjectVsPay,
        ],
      ),
      StatementItem(
        id: 't8-r16-s5',
        category: StatementCategory.whyYouFit,
        text: 'Lets a History BA move laterally across education, grants, publishing (MNHS Press), and historic sites inside one organization.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 't8-r16-s6',
        category: StatementCategory.whyYouFit,
        text: 'Twin Cities combines progressive civic culture, strong public humanities funding, and realistic entry-level cost of living.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 't8-r16-s7',
        category: StatementCategory.honestTradeoff,
        text: 'Program coordination involves logistics, spreadsheets, and scheduling rather than quiet archival study.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 't8-r16-s8',
        category: StatementCategory.honestTradeoff,
        text: 'Harsh Upper Midwest winters if you prefer milder coastal climates.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
    ],
  ),
  // Round 2: Verified Open Now (Summer & Post-Grad 2027 Direct Apply Listings)
  RoleEntry(
    id: 'loc-junior-fellows-2027',
    track: CareerTrackId.archivesDigitalHumanities,
    title: '2027 Junior Fellows Program (Onsite DC & Remote)',
    company: 'Library of Congress',
    location: 'Washington, D.C. / Culpeper, VA or Remote (U.S.)',
    isDirectSubjectMatch: true,
    isPermanentFullTime: false,
    hasBaGrowthPath: true,
    isOpenListing: true,
    salaryRange: r'$17.47-$18.79/hr (GS-03)',
    workSetting: 'On-site Capitol Hill archives or 100% Remote',
    typicalSchedule: 'Full-time 40 hrs/wk (May 17-Jul 23, 2027)',
    hiringWindow: 'Open now · Apply by Jan 4, 2027',
    keySkills: <String>[
      'Archival Processing',
      'Historical Research',
      'Digital Collections',
      'Metadata & Exhibits',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Apply Onsite (USAJOBS)',
        url: 'https://www.usajobs.gov/job/894643000',
      ),
      RolePortal(
        label: 'Apply Remote (USAJOBS)',
        url: 'https://www.usajobs.gov/job/894643100',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.85,
      PreferenceAxis.publicIntensity: 0.30,
      PreferenceAxis.workSetting: 0.65,
      PreferenceAxis.careerHorizon: 0.80,
      PreferenceAxis.subjectVsPay: 0.25,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-loc-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Work directly with Library of Congress curators and archivists to arrange, research, and digitize historical primary-source collections.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-loc-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Prepare project findings and digital collection highlights for the annual Junior Fellows display day.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 'r2-loc-s3',
        category: StatementCategory.whyYouFit,
        text: 'Explicitly open to U.S. citizen undergraduates enrolled at application time (Dec 2026) with both Onsite DC and Remote U.S. tracks.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 'r2-loc-s4',
        category: StatementCategory.whyYouFit,
        text: 'Paid federal archival credential at the national library that pairs strongly with NARA and museum collections applications.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-loc-s5',
        category: StatementCategory.honestTradeoff,
        text: 'Mandatory orientation starts May 17, 2027 with no more than two consecutive absences, so verify compatibility with final exams and June graduation dates.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 'r2-loc-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Fastest deadline in the deck (Jan 4, 2027) and requires uploading transcripts plus completing the federal questionnaire on USAJOBS.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
    ],
  ),
  RoleEntry(
    id: 'met-rubio-butterfield-2027',
    track: CareerTrackId.museumOpsDevelopment,
    title: 'Rubio Butterfield Summer 2027 Internship Program',
    company: 'The Metropolitan Museum of Art',
    location: 'New York, NY',
    isDirectSubjectMatch: false,
    isPermanentFullTime: false,
    hasBaGrowthPath: true,
    isOpenListing: true,
    salaryRange: r'$26/hr + $1,500 housing/travel',
    workSetting: 'On-site museum departments & galleries',
    typicalSchedule: '35 hrs/wk full-time (Jun 4-Aug 13, 2027)',
    hiringWindow: 'Open now · Apply by Jan 13, 2027 (5 PM ET)',
    keySkills: <String>[
      'Gallery Tour Leading',
      'Libraries & Archives',
      'Curatorial Research',
      'Museum Education',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Met Internships Portal',
        url: 'https://www.metmuseum.org/opportunities/internships',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.45,
      PreferenceAxis.publicIntensity: 0.70,
      PreferenceAxis.workSetting: 0.30,
      PreferenceAxis.careerHorizon: 0.75,
      PreferenceAxis.subjectVsPay: 0.35,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-met-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Work inside a matched museum department such as Libraries, Archives, Curatorial, or Education alongside full-time staff mentors.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-met-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Join the Museum Seminar (MuSe) cohort to train in gallery teaching and lead live public museum tours.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 'r2-met-s3',
        category: StatementCategory.whyYouFit,
        text: r'Open to graduating seniors and recent graduates with unusually strong pay ($26/hr plus $1,500 toward housing or travel).',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-met-s4',
        category: StatementCategory.whyYouFit,
        text: 'Directly rewards prior live tour-guiding experience through the MuSe gallery-teaching component.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 'r2-met-s5',
        category: StatementCategory.honestTradeoff,
        text: 'Starts June 4, 2027 in New York City, so confirm alignment with graduation dates and budget summer sublet costs.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.subjectVsPay,
          PreferenceAxis.careerHorizon,
        ],
      ),
      StatementItem(
        id: 'r2-met-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Art-museum setting rather than dedicated WWII or maritime history, though Libraries and Archives tracks offer primary-source depth.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
    ],
  ),
  RoleEntry(
    id: 'nih-bioethics-postbac-2027',
    track: CareerTrackId.medicalHistoryHealth,
    title: 'Postbaccalaureate Bioethics Research Fellowship (2027-2029)',
    company: 'NIH Clinical Center Department of Bioethics',
    location: 'Bethesda, MD',
    isDirectSubjectMatch: true,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    isOpenListing: true,
    salaryRange: 'NIH IRTA Postbac Stipend (2-yr full-time)',
    workSetting: 'On-site research center (NIH Clinical Center)',
    typicalSchedule: 'Monday-Friday 40 hrs/wk (Starts Sep 2027)',
    hiringWindow: 'Open now · Apply by Jan 16, 2027 (12:01 AM ET)',
    keySkills: <String>[
      'Medical Ethics & History',
      'Primary-Source Writing',
      'Clinical Research Policy',
      'Literature Synthesis',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'NIH Bioethics Fellowship',
        url: 'https://www.cc.nih.gov/bioethics/education',
      ),
      RolePortal(
        label: 'NIH Postbac IRTA Info',
        url: 'https://www.training.nih.gov/research-training/pb/pb/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.90,
      PreferenceAxis.publicIntensity: 0.25,
      PreferenceAxis.workSetting: 0.85,
      PreferenceAxis.careerHorizon: 0.55,
      PreferenceAxis.subjectVsPay: 0.25,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-nih-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Conduct mentored conceptual and historical research on clinical ethics, human-subjects protection, triage standards, and health policy.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.subjectVsPay,
        ],
      ),
      StatementItem(
        id: 'r2-nih-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Attend weekly bioethics seminars, clinical ethics consultations, and IRB sessions on the civilian NIH campus.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 'r2-nih-s3',
        category: StatementCategory.whyYouFit,
        text: 'Explicitly welcomes recent History BAs with zero prior bioethics training required, directly building on wartime field medicine research.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.subjectVsPay,
          PreferenceAxis.careerHorizon,
        ],
      ),
      StatementItem(
        id: 'r2-nih-s4',
        category: StatementCategory.whyYouFit,
        text: 'Full-time funded two-year post-graduation role starting September 2027 in progressive Montgomery County near NLM and NARA.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 'r2-nih-s5',
        category: StatementCategory.honestTradeoff,
        text: 'Research-intensive reading, seminars, and writing rather than physical museum-floor or archival-box handling.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-nih-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Highly competitive national cohort with an early January 16, 2027 deadline requiring transcripts, writing sample, and references.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
    ],
  ),
  RoleEntry(
    id: 'smithsonian-nasm-summer-2027',
    track: CareerTrackId.archivesDigitalHumanities,
    title: 'Summer 2027 Museum Collections, Archives & Research Intern',
    company: 'Smithsonian National Air and Space Museum',
    location: 'Washington, D.C. / Chantilly, VA',
    isDirectSubjectMatch: true,
    isPermanentFullTime: false,
    hasBaGrowthPath: true,
    isOpenListing: true,
    salaryRange: r'$8,000 stipend (10 weeks)',
    workSetting: 'On-site Smithsonian museum & collections labs',
    typicalSchedule: 'Full-time (Jun 1-Aug 6, 2027; flexible dates)',
    hiringWindow: 'Open now · Apply by Jan 31, 2027',
    keySkills: <String>[
      'WWII & NARA Archival Research',
      'Collections Care',
      'Oral Histories',
      'Museum Education',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'NASM Summer 2027 Details',
        url: 'https://airandspace.si.edu/get-involved/internships',
      ),
      RolePortal(label: 'Apply via SOLAA', url: 'https://solaa.si.edu/'),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.70,
      PreferenceAxis.publicIntensity: 0.45,
      PreferenceAxis.workSetting: 0.35,
      PreferenceAxis.careerHorizon: 0.80,
      PreferenceAxis.subjectVsPay: 0.20,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-nasm-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Support curatorial research, NARA archival digitization for WWII galleries, oral-history indexing, or hands-on Garber collections moves.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.subjectVsPay,
        ],
      ),
      StatementItem(
        id: 'r2-nasm-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Assist museum educators and volunteers in leading engaging science and history conversations with visitors.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 'r2-nasm-s3',
        category: StatementCategory.whyYouFit,
        text: r'Explicitly open to graduating seniors and recent grads, pays $8,000 for 10 weeks, and explicitly accommodates flexible start dates for school schedules.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.careerHorizon,
          PreferenceAxis.subjectVsPay,
        ],
      ),
      StatementItem(
        id: 'r2-nasm-s4',
        category: StatementCategory.whyYouFit,
        text: 'Civilian Smithsonian institution (non-DoD) offering real collections and WWII archival credentials on the National Mall.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-nasm-s5',
        category: StatementCategory.honestTradeoff,
        text: 'Fixed 10-week summer term without built-in housing, so you must arrange D.C. summer sublet housing and keep fall job apps moving.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 'r2-nasm-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Some curatorial projects touch aviation and military history exhibits, so pick civilian collections, archives, or heritage tracks inside SOLAA.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
    ],
  ),
  RoleEntry(
    id: 'historic-deerfield-fellowship-2027',
    track: CareerTrackId.publicHistoryParks,
    title: 'Summer 2027 Fellowship in History & Material Culture',
    company: 'Historic Deerfield',
    location: 'Deerfield, MA (Pioneer Valley)',
    isDirectSubjectMatch: true,
    isPermanentFullTime: false,
    hasBaGrowthPath: true,
    isOpenListing: true,
    salaryRange: r'Tuition-free + housing & meals (+ up to $1.5k aid)',
    workSetting: 'On-site historic village, houses & library',
    typicalSchedule: 'Full-time residential (Jun 7-Aug 8, 2027)',
    hiringWindow: 'Open now · Apply by Feb 1, 2027',
    keySkills: <String>[
      'Historic-House Guiding',
      'Material Culture Research',
      'Primary-Source Paper',
      'Museum Field Visits',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Summer 2027 Program',
        url: 'https://www.historic-deerfield.org/programs/summer-fellowship-program/',
      ),
      RolePortal(
        label: 'How to Apply',
        url: 'https://www.historic-deerfield.org/how-to-apply/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.40,
      PreferenceAxis.publicIntensity: 0.70,
      PreferenceAxis.workSetting: 0.15,
      PreferenceAxis.careerHorizon: 0.80,
      PreferenceAxis.subjectVsPay: 0.15,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-hd-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Train and lead live historic-house tours in Old Deerfield while attending curator-led workshops on museum objects and collections.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.publicIntensity,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-hd-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Conduct an independent primary-source research project in the library and join behind-the-scenes visits to New England museums.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 'r2-hd-s3',
        category: StatementCategory.whyYouFit,
        text: 'Explicitly welcomes seniors graduating in Spring 2027; over 450 alumni have moved into museum curator, archivist, and educator roles.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 'r2-hd-s4',
        category: StatementCategory.whyYouFit,
        text: 'Covers housing, meals, and museum field trips completely in progressive Western Massachusetts with zero application fee.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 'r2-hd-s5',
        category: StatementCategory.honestTradeoff,
        text: r'Covers room and board rather than paying a full cash wage (cash stipends up to $1,500 are need-based), so it is a career-launch fellowship.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-hd-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Intensive 9-week residential cohort starting June 7, 2027 with frequent evening and weekend activities.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
    ],
  ),
  RoleEntry(
    id: 'pma-museum-studies-2027',
    track: CareerTrackId.archivesDigitalHumanities,
    title: 'Museum Studies Internship Program (Library, Archives & Curatorial)',
    company: 'Philadelphia Museum of Art',
    location: 'Philadelphia, PA',
    isDirectSubjectMatch: false,
    isPermanentFullTime: false,
    hasBaGrowthPath: true,
    isOpenListing: true,
    salaryRange: r'$4,000 stipend (8 weeks)',
    workSetting: 'On-site museum departments & Philly site visits',
    typicalSchedule: 'Full-time (Jun 7-Jul 30, 2027)',
    hiringWindow: 'Open now · Apply by Feb 1, 2027',
    keySkills: <String>[
      'Library & Archives',
      'Curatorial Research',
      'Museum Studies Seminar',
      'Collections Workflow',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Apply Directly (JazzHR)',
        url: 'https://philamuseum.applytojob.com/apply/gPdu6Lx0RF/Museum-Studies-Internship-Program',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.65,
      PreferenceAxis.publicIntensity: 0.45,
      PreferenceAxis.workSetting: 0.35,
      PreferenceAxis.careerHorizon: 0.75,
      PreferenceAxis.subjectVsPay: 0.35,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-pma-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Spend four days a week embedded in Library & Archives, Curatorial, or Education with one-on-one museum staff mentorship.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-pma-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Spend one day a week in the Museum Studies Seminar visiting peer cultural institutions and archives across Philadelphia.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 'r2-pma-s3',
        category: StatementCategory.whyYouFit,
        text: 'Explicitly open to current undergraduates and graduates within six months, with a dedicated Library & Archives track on the application.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 'r2-pma-s4',
        category: StatementCategory.whyYouFit,
        text: 'Puts you on the ground in affordable Philadelphia right beside the Mutter Museum, Science History Institute, APS, and Independence Seaport.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-pma-s5',
        category: StatementCategory.honestTradeoff,
        text: r'Eight-week cohort ($4,000 stipend) starting June 7, 2027 requires finding short-term Philadelphia housing and planning next steps for August.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.subjectVsPay,
          PreferenceAxis.careerHorizon,
        ],
      ),
      StatementItem(
        id: 'r2-pma-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Fine-art institution rather than a medical or maritime museum, though archival and collections practices transfer directly.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
    ],
  ),
  RoleEntry(
    id: 'whitney-hearst-summer-2027',
    track: CareerTrackId.museumOpsDevelopment,
    title: '2027 Hearst Family Summer Internship Program',
    company: 'Whitney Museum of American Art',
    location: 'New York, NY',
    isDirectSubjectMatch: false,
    isPermanentFullTime: false,
    hasBaGrowthPath: true,
    isOpenListing: true,
    salaryRange: r'$6,500 stipend (9 weeks)',
    workSetting: 'On-site museum departments (NYC)',
    typicalSchedule: 'Full-time M-F (Jun 1-Jul 30, 2027)',
    hiringWindow: 'Open now · Apply by Feb 1, 2027 (rolling)',
    keySkills: <String>[
      'Curatorial & Archives',
      'Museum Education',
      'Exhibition Research',
      'Public Programs',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Whitney Summer 2027 Info',
        url: 'https://whitney.org/about/careers/internships',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.55,
      PreferenceAxis.publicIntensity: 0.50,
      PreferenceAxis.workSetting: 0.45,
      PreferenceAxis.careerHorizon: 0.75,
      PreferenceAxis.subjectVsPay: 0.40,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-wh-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Support curatorial research, library and archives projects, or museum education programs at a major Manhattan institution.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-wh-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Participate in weekly museum-professional speaker panels and cohort training alongside staff mentors.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 'r2-wh-s3',
        category: StatementCategory.whyYouFit,
        text: r'Explicitly open to graduating seniors and recent college graduates with a $6,500 stipend and one shared reference letter across departments.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 'r2-wh-s4',
        category: StatementCategory.whyYouFit,
        text: 'Predictable Monday-Friday schedule with strong museum mentorship and NYC cultural-sector networking.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 'r2-wh-s5',
        category: StatementCategory.honestTradeoff,
        text: '100% in-person starting June 1, 2027 with NYC summer sublet costs; rolling review means applying well before February 1.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.subjectVsPay,
          PreferenceAxis.careerHorizon,
        ],
      ),
      StatementItem(
        id: 'r2-wh-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Contemporary American art focus rather than WWII, medical, or maritime history.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
    ],
  ),
  RoleEntry(
    id: 'nga-summer-internship-2027',
    track: CareerTrackId.archivesDigitalHumanities,
    title: 'Summer 2027 Paid Museum, Library & Archives Internship',
    company: 'National Gallery of Art',
    location: 'Washington, D.C.',
    isDirectSubjectMatch: false,
    isPermanentFullTime: false,
    hasBaGrowthPath: true,
    isOpenListing: true,
    salaryRange: r'$25.26/hr ($10,104) + $1,818 COL + transit',
    workSetting: 'On-site National Mall museum & library',
    typicalSchedule: 'Full-time 40 hrs/wk (Jun 1-Aug 7, 2027)',
    hiringWindow: 'Open now · Apply by Feb 12, 2027 (5 PM ET)',
    keySkills: <String>[
      'Library & Archival Research',
      'Curatorial Documentation',
      'Museum Education',
      'Collections Management',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'NGA Summer 2027 Portal',
        url: 'https://www.nga.gov/opportunities/internships/summer.html',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.70,
      PreferenceAxis.publicIntensity: 0.40,
      PreferenceAxis.workSetting: 0.50,
      PreferenceAxis.careerHorizon: 0.75,
      PreferenceAxis.subjectVsPay: 0.35,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-nga-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Work full-time inside NGA Library, Gallery Archives, Curatorial, or Education departments on research and cataloging projects.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-nga-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Join cohort museum-practice seminars on the National Mall near Smithsonian and NARA staff networks.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 'r2-nga-s3',
        category: StatementCategory.whyYouFit,
        text: r'Explicitly open to undergraduates and recent graduates with top-of-field pay ($10,104 + $1,818 living stipend + D.C. transit subsidy).',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.subjectVsPay,
          PreferenceAxis.careerHorizon,
        ],
      ),
      StatementItem(
        id: 'r2-nga-s4',
        category: StatementCategory.whyYouFit,
        text: 'Strongest single-summer financial package for testing national museum and archival work in Washington, D.C.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-nga-s5',
        category: StatementCategory.honestTradeoff,
        text: 'Starts June 1, 2027 (10-week commitment), so confirm exact final-exam and commencement scheduling before applying.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 'r2-nga-s6',
        category: StatementCategory.honestTradeoff,
        text: 'National art-museum subject matter rather than medical or maritime history, though its archival and curatorial training transfers broadly.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
    ],
  ),
];

const List<ResumeTemplate> _resumeTemplates = <ResumeTemplate>[
  ResumeTemplate(
    id: 'archival-research',
    trackAngle:
        'Archival & Primary-Source Research (Archives, CRM, Documentary)',
    defaultBullet: 'Located, cataloged, and cross-checked [40+] primary sources across federal records, medical journals, and digitized archives for a wartime field medicine capstone under strict citation standards.',
    skillsToHighlight: <String>[
      'Primary-Source Verification',
      'Archival Finding Aids',
      'Citation Audits',
      'Historical Context Memos',
    ],
  ),
  ResumeTemplate(
    id: 'analytical-writing',
    trackAngle:
        'Analytical Writing & Synthesis (Policy, Legal, Publishing, Grants)',
    defaultBullet: 'Synthesized conflicting historical reports and institutional records into a [25-page] evidence-backed wartime field medicine capstone, distilling complex medical and logistical context into clear prose for non-specialist readers.',
    skillsToHighlight: <String>[
      'Evidence-Backed Memos',
      'Fact-Checking',
      'Policy & Grant Writing',
      'Editorial Judgment',
    ],
  ),
  ResumeTemplate(
    id: 'public-interpretation',
    trackAngle:
        'Public Interpretation & Communication (Museums, NPS, Education)',
    defaultBullet: 'Served as a historic-house tour guide, translating specialized research on social, architectural, and coastal history into structured tours, clear pacing, and live Q&A sessions for diverse general audiences.',
    skillsToHighlight: <String>[
      'Historic-House Guiding',
      'Audience Adaptation',
      'Live Q&A Facilitation',
      'Visitor Experience',
    ],
  ),
  ResumeTemplate(
    id: 'digital-organization',
    trackAngle:
        'Digital Source Organization (Digital Humanities, Museum Ops, CRM)',
    defaultBullet: 'Built a searchable metadata spreadsheet and document index tracking [150+] primary records, dates, and source rights using Excel, Zotero, and [QGIS / Omeka / Airtable].',
    skillsToHighlight: <String>[
      'Metadata Schemas',
      'Zotero & Spreadsheets',
      'Document Indexing',
      'Rights Tracking',
    ],
  ),
];

const List<WritingSampleGuideItem> _writingSampleGuideItems =
    <WritingSampleGuideItem>[
      WritingSampleGuideItem(
        title: 'Pick a crisp 3-to-5-page standalone excerpt',
        detail: 'Pull one self-contained analytical section from your wartime field medicine capstone or senior seminar paper rather than attaching a 30-page thesis.',
      ),
      WritingSampleGuideItem(
        title: 'Add a 3-sentence context header at the top',
        detail: 'State the research question, the primary sources analyzed, and where this excerpt sits in the larger argument so a busy hiring manager follows immediately.',
      ),
      WritingSampleGuideItem(
        title: 'Show primary-source rigor and clean citations',
        detail: 'Keep footnotes consistent (Chicago style or crisp inline citations) so policy, museum, and publishing reviewers see your verification habits.',
      ),
      WritingSampleGuideItem(
        title: 'Trim seminar jargon and export a clean PDF',
        detail: 'Replace dense historiography with clear topic sentences, remove course numbers or professor names, and proofread line by line.',
      ),
    ];

const List<String> _alumniChatPrompts = <String>[
  'What does an ordinary, non-exciting Tuesday actually look like in your job?',
  'Did you hit any degree gate (MA, MLIS, JD) in your organization, or do BAs have room to advance?',
  'Which research, writing, or organizational habits from your history classes show up most at work?',
  'What starting job titles or stepping-stone programs should I search to land work similar to yours?',
  'Knowing what you know now about pay and work-life balance in this field, what would you ask before accepting a first offer?',
];

const List<SearchResource> _searchResources = <SearchResource>[
  // Category 1: Museums & Maritime (7 verified boards)
  SearchResource(
    title: 'American Alliance of Museums (AAM) JobHQ',
    subtitle: 'Primary national job board for museum education, collections, and operations.',
    url: 'https://jobhq.aam-us.org/',
    category: 'Museums & Maritime',
  ),
  SearchResource(
    title: 'AASLH Career Center',
    subtitle: 'State and local historical societies, historic sites, and public history roles.',
    url: 'https://jobs.aaslh.org/',
    category: 'Museums & Maritime',
  ),
  SearchResource(
    title: 'National Council on Public History (NCPH) Jobs',
    subtitle:
        'Public history, historic sites, interpretation, and heritage work.',
    url: 'https://ncph.org/jobs-training/jobs/',
    category: 'Museums & Maritime',
  ),
  SearchResource(
    title: 'Council of American Maritime Museums (CAMM)',
    subtitle: 'Directory of accredited U.S. maritime museums for checking direct career pages.',
    url: 'https://councilofamericanmaritimemuseums.org/',
    category: 'Museums & Maritime',
  ),
  SearchResource(
    title: 'New England Museum Association (NEMA) Jobs',
    subtitle:
        'Regional museum and coastal heritage openings across New England.',
    url: 'https://nemanet.org/page/NEMA_Jobs',
    category: 'Museums & Maritime',
  ),
  SearchResource(
    title: 'California Association of Museums (CAM) Job Board',
    subtitle:
        'Museum education, collections, and operations across California.',
    url: 'https://calmuseums.org/job-board',
    category: 'Museums & Maritime',
  ),
  SearchResource(
    title: 'Western Museums Association (WMA) Job Board',
    subtitle: 'West Coast and Pacific Northwest museum roles.',
    url: 'https://westmuse.org/job_board',
    category: 'Museums & Maritime',
  ),

  // Category 2: Archives & Preservation (4 verified boards)
  SearchResource(
    title: 'Society of American Archivists (SAA) Career Center',
    subtitle:
        'National archives, digitization, and special collections postings.',
    url: 'https://careers.archivists.org/',
    category: 'Archives & Preservation',
  ),
  SearchResource(
    title: 'ArchivesGig',
    subtitle: 'Curated feed of entry-level archives technician, metadata, and digitization roles.',
    url: 'https://archivesgig.com/',
    category: 'Archives & Preservation',
  ),
  SearchResource(
    title: 'PreserveNet',
    subtitle: 'Historic preservation, landmark advocacy, and architectural history listings.',
    url: 'https://preservenet.org/',
    category: 'Archives & Preservation',
  ),
  SearchResource(
    title: 'ACRA Cultural Resource Management Job Board',
    subtitle:
        'CRM consulting firms hiring architectural historians and field techs.',
    url: 'https://acra-crm.org/job-board/',
    category: 'Archives & Preservation',
  ),

  // Category 3: Federal & Fellowships (4 verified boards)
  SearchResource(
    title: 'USAJOBS (NPS, NARA, NOAA)',
    subtitle: 'Civilian federal heritage roles; set daily alerts for 24-48 hr NPS caps.',
    url: 'https://www.usajobs.gov/',
    category: 'Federal & Fellowships',
  ),
  SearchResource(
    title: 'Smithsonian SOLAA',
    subtitle:
        'Paid Smithsonian fellowships and summer museum cohorts (NMAH & more).',
    url: 'https://solaa.si.edu/',
    category: 'Federal & Fellowships',
  ),
  SearchResource(
    title: 'Student Conservation Association (SCA) Job Board',
    subtitle: 'Paid NPS historic preservation, archives, and interpretation terms with PLC authority.',
    url: 'https://myjobs.adp.com/scacareers/cx/job-listing',
    category: 'Federal & Fellowships',
  ),
  SearchResource(
    title: 'American Conservation Experience (ACE EPIC) Jobs',
    subtitle: 'Active EPIC heritage corps placements in cultural resources, museums, and NPS sites.',
    url: 'https://usaconservation.applicantpool.com/jobs/',
    category: 'Federal & Fellowships',
  ),

  // Category 4: Media, Policy & Nonprofits (6 verified boards)
  SearchResource(
    title: 'Idealist',
    subtitle: 'Progressive nonprofits, legal advocacy, health policy, and grants roles.',
    url: 'https://www.idealist.org/',
    category: 'Media, Policy & Nonprofits',
  ),
  SearchResource(
    title: 'H-Net Job Guide',
    subtitle:
        'Public history, fellowships, archives, and museum research postings.',
    url: 'https://jobs.h-net.org/',
    category: 'Media, Policy & Nonprofits',
  ),
  SearchResource(
    title: 'American Association for the History of Medicine (AAHM)',
    subtitle:
        'Medical history fellowships, libraries, and public health history.',
    url: 'https://histmed.org/',
    category: 'Media, Policy & Nonprofits',
  ),
  SearchResource(
    title: 'Bookjobs',
    subtitle: 'Entry-level Editorial Assistant roles across trade & university presses.',
    url: 'https://bookjobs.org/',
    category: 'Media, Policy & Nonprofits',
  ),
  SearchResource(
    title: 'Public Media Jobs (Current)',
    subtitle:
        'PBS, NPR, and documentary production and archival research openings.',
    url: 'https://publicmediajobs.org/',
    category: 'Media, Policy & Nonprofits',
  ),
  SearchResource(
    title: 'AHA Career Center',
    subtitle: 'General history careers and non-academic employer postings.',
    url: 'https://careers.historians.org/',
    category: 'Media, Policy & Nonprofits',
  ),

  // Category 5: Boolean Queries (5 launchers, percent-encoded without raw parens)
  SearchResource(
    title: 'LinkedIn: Museum Educator & Maritime Interpreter',
    subtitle: '("Museum Educator" OR "Historical Interpreter" OR "Collections Assistant") AND ("History" OR "Maritime" OR "Museum") NOT "Teacher" NOT "PhD"',
    url: 'https://www.linkedin.com/jobs/search/?keywords=%28%22Museum%20Educator%22%20OR%20%22Historical%20Interpreter%22%20OR%20%22Collections%20Assistant%22%20OR%20%22Visitor%20Experience%22%29%20AND%20%28%22History%22%20OR%20%22Maritime%22%20OR%20%22Museum%22%29%20NOT%20%22Teacher%22%20NOT%20%22PhD%22',
    category: 'Boolean Queries',
    isBooleanQuery: true,
  ),
  SearchResource(
    title: 'LinkedIn: Archives Tech, Digitization & Metadata',
    subtitle: '("Archives Technician" OR "Digitization" OR "Metadata" OR "Special Collections") AND ("History" OR "Archival") AND Entry Level',
    url: 'https://www.linkedin.com/jobs/search/?keywords=%28%22Archives%20Technician%22%20OR%20%22Digitization%22%20OR%20%22Metadata%22%20OR%20%22Special%20Collections%22%29%20AND%20%28%22History%22%20OR%20%22Archival%22%29%20AND%20%28%22Entry%20Level%22%20OR%20%22Assistant%22%20OR%20%22Associate%22%29',
    category: 'Boolean Queries',
    isBooleanQuery: true,
  ),
  SearchResource(
    title: 'LinkedIn: Architectural Historian & Section 106 CRM',
    subtitle: '("Architectural Historian" OR "Cultural Resources" OR "Historic Preservation") AND ("Section 106" OR "Research" OR "Survey") AND BA',
    url: 'https://www.linkedin.com/jobs/search/?keywords=%28%22Architectural%20Historian%22%20OR%20%22Cultural%20Resources%22%20OR%20%22Historic%20Preservation%22%29%20AND%20%28%22Section%20106%22%20OR%20%22Research%22%20OR%20%22Survey%22%29%20AND%20%28%22BA%22%20OR%20%22Bachelor%22%20OR%20%22Assistant%22%29',
    category: 'Boolean Queries',
    isBooleanQuery: true,
  ),
  SearchResource(
    title: 'LinkedIn: Editorial Assistant & Documentary Researcher',
    subtitle: '("Editorial Assistant" OR "Archival Researcher" OR "Production Assistant") AND ("History" OR "Nonfiction" OR "Documentary") NOT "Sales"',
    url: 'https://www.linkedin.com/jobs/search/?keywords=%28%22Editorial%20Assistant%22%20OR%20%22Archival%20Researcher%22%20OR%20%22Production%20Assistant%22%29%20AND%20%28%22History%22%20OR%20%22Nonfiction%22%20OR%20%22Documentary%22%29%20NOT%20%22Sales%22',
    category: 'Boolean Queries',
    isBooleanQuery: true,
  ),
  SearchResource(
    title: 'LinkedIn: Health Policy, Bioethics & Legal Research',
    subtitle: '("Research Assistant" OR "Program Associate" OR "Policy Assistant" OR "Paralegal") AND ("History" OR "Health Policy" OR "Bioethics" OR "Nonprofit")',
    url: 'https://www.linkedin.com/jobs/search/?keywords=%28%22Research%20Assistant%22%20OR%20%22Program%20Associate%22%20OR%20%22Policy%20Assistant%22%20OR%20%22Paralegal%22%29%20AND%20%28%22History%22%20OR%20%22Health%20Policy%22%20OR%20%22Bioethics%22%20OR%20%22Nonprofit%22%29%20AND%20%28%22Entry%20Level%22%20OR%20%22Associate%22%29',
    category: 'Boolean Queries',
    isBooleanQuery: true,
  ),
];

const List<TargetEmployer> _targetEmployers = <TargetEmployer>[
  TargetEmployer(
    name: 'Science History Institute',
    location: 'Philadelphia, PA',
    track: CareerTrackId.medicalHistoryHealth,
    focus: 'Othmer Library, medical & life-sciences archives, oral history, and public museum.',
    statusNote: 'Target employer to watch (current open postings require an MA or advanced degree).',
    careersUrl: 'https://www.sciencehistory.org/about/join-our-team/',
    careersLabel: 'Join Our Team',
  ),
  TargetEmployer(
    name: 'National Museum of Civil War Medicine',
    location: 'Frederick, MD',
    track: CareerTrackId.medicalHistoryHealth,
    focus: 'Independent 501(c)(3) museum dedicated 100% to wartime field medicine and triage.',
    statusNote: 'Target employer to watch (small core staff; openings post sporadically on their team page).',
    careersUrl: 'https://www.civilwarmed.org/join-our-team/',
    careersLabel: 'Join Our Team',
  ),
  TargetEmployer(
    name: 'International Museum of Surgical Science',
    location: 'Chicago, IL',
    track: CareerTrackId.medicalHistoryHealth,
    focus: 'Historical surgical artifacts, rare medical texts, and historic-mansion visitor tours.',
    statusNote: 'Target employer to watch (monitor for paid full-time staff roles; internships are unpaid).',
    careersUrl: 'https://imss.org/employment/',
    careersLabel: 'IMSS Employment',
  ),
  TargetEmployer(
    name: 'National Library of Medicine (NIH)',
    location: 'Bethesda, MD',
    track: CareerTrackId.archivesDigitalHumanities,
    focus: 'Largest civilian biomedical history archive in the U.S., including WWII medical holdings.',
    statusNote: 'Target employer to watch (federal positions post via NIH Careers and USAJOBS).',
    careersUrl: 'https://hr.nih.gov/careers/open-positions',
    careersLabel: 'NIH Open Positions',
  ),
  TargetEmployer(
    name: 'Smithsonian NMAH & Archives (SOLAA)',
    location: 'Washington, D.C.',
    track: CareerTrackId.archivesDigitalHumanities,
    focus: 'Division of Medicine & Science collections and Smithsonian Archives processing projects.',
    statusNote: 'Application portal to check periodically for unit-specific Summer and Fall 2027 projects.',
    careersUrl: 'https://solaa.si.edu/',
    careersLabel: 'SOLAA Portal',
  ),
  TargetEmployer(
    name: 'American Philosophical Society Library & Museum',
    location: 'Philadelphia, PA',
    track: CareerTrackId.archivesDigitalHumanities,
    focus: 'Deep history-of-science manuscripts, digitization, and Independence Mall museum tours.',
    statusNote: 'Target employer to watch (currently 0 open listings; monitor ahead of spring hiring).',
    careersUrl: 'https://www.amphilsoc.org/about/career-opportunities',
    careersLabel: 'Career Opportunities',
  ),
  TargetEmployer(
    name: 'ACE EPIC & SCA Heritage Corps',
    location: 'SF Bay Area, Boston, PNW & DC/MD',
    track: CareerTrackId.publicHistoryParks,
    focus: 'Paid NPS cultural resources, museum cataloging, and park interpretation placements.',
    statusNote: 'Rolling job board to monitor for June+ start dates with Public Land Corps hiring authority.',
    careersUrl: 'https://usaconservation.applicantpool.com/jobs/',
    careersLabel: 'ACE EPIC Job Board',
  ),
  TargetEmployer(
    name: 'New Bedford Whaling Museum',
    location: 'New Bedford, MA',
    track: CareerTrackId.maritimeHeritage,
    focus: 'Historic ship logbooks, maritime manuscripts, collections care, and gallery tours.',
    statusNote: 'Target employer to watch (check for full-time educator or collections postings in spring).',
    careersUrl: 'https://www.whalingmuseum.org/about/careers/',
    careersLabel: 'Careers Page',
  ),
  TargetEmployer(
    name: 'USS Constitution Museum',
    location: 'Boston, MA',
    track: CareerTrackId.maritimeHeritage,
    focus: 'Independent 501(c)(3) waterfront maritime museum inside Boston National Historical Park.',
    statusNote: 'Target employer to watch (watch for entry-level museum educator and collections openings).',
    careersUrl: 'https://ussconstitutionmuseum.org/about-us/jobs-volunteering/',
    careersLabel: 'Jobs + Volunteering',
  ),
  TargetEmployer(
    name: 'Independence Seaport Museum',
    location: 'Philadelphia, PA',
    track: CareerTrackId.maritimeHeritage,
    focus: 'Historic vessels (Cruiser Olympia), Delaware River maritime archives, and shipboard tours.',
    statusNote: 'Target employer to watch (monitor iSolved board for seasonal Shipboard Educator roles).',
    careersUrl: 'https://phillyseaport.isolvedhire.com/jobs/',
    careersLabel: 'iSolved Job Board',
  ),
];

const List<GeographicHub> _geographicHubs = <GeographicHub>[
  GeographicHub(
    name: 'Boston & New England Coast',
    states: 'MA, CT, ME, RI',
    region: HubRegion.eastCoast,
    strengths: 'Highest concentration of maritime museums (Mystic Seaport, USS Constitution Museum, New Bedford Whaling), Historic New England, GBH documentaries, and medical archives.',
  ),
  GeographicHub(
    name: 'New York City & Hudson Valley',
    states: 'NY',
    region: HubRegion.eastCoast,
    strengths: 'Book publishing epicenter (W. W. Norton, Penguin Random House), Tenement Museum, The Hastings Center, NY Academy of Medicine, NYPL Special Collections, and Brennan Center.',
  ),
  GeographicHub(
    name: 'Philadelphia Metro',
    states: 'PA',
    region: HubRegion.eastCoast,
    strengths: 'Standout medical history hub (Mutter Museum, Science History Institute), Independence Seaport Museum, urban NPS historic sites, and lower rent than NYC or D.C.',
  ),
  GeographicHub(
    name: 'Washington, D.C. & Maryland',
    states: 'DC, MD',
    region: HubRegion.eastCoast,
    strengths: 'Unmatched density for civilian federal archives and museums (NARA College Park, Smithsonian NMAH, National Library of Medicine), National Trust, KFF, and progressive policy institutes.',
  ),
  GeographicHub(
    name: 'San Francisco Bay Area',
    states: 'CA',
    region: HubRegion.westCoast,
    strengths: 'Strongest West Coast mix of WWII and maritime NPS sites (Rosie the Riveter NHP, SF Maritime NHP), Internet Archive, UCSF medical archives, ESA CRM, KFF, UC Press, and OMCA.',
  ),
  GeographicHub(
    name: 'Seattle & Puget Sound',
    states: 'WA',
    region: HubRegion.westCoast,
    strengths: 'Rich maritime and WWII industrial heritage (MOHAI, Center for Wooden Boats, NARA Seattle), strong state preservation laws fueling CRM hiring, and coastal nonprofits.',
  ),
  GeographicHub(
    name: 'Portland & Oregon Coast',
    states: 'OR',
    region: HubRegion.westCoast,
    strengths: 'Accessible Pacific Northwest hub with Columbia River Maritime Museum (Astoria), Oregon Historical Society, ESA and SWCA preservation offices, and progressive civic culture.',
  ),
  GeographicHub(
    name: 'Chicago Metro',
    states: 'IL',
    region: HubRegion.midwestMountain,
    strengths: 'Affordable progressive major city with International Museum of Surgical Science, Chicago History Museum, Field Museum, National Trust Midwest office, and university presses.',
  ),
  GeographicHub(
    name: 'Minneapolis & St. Paul',
    states: 'MN',
    region: HubRegion.midwestMountain,
    strengths: 'Anchored by the well-funded Minnesota Historical Society (26 sites including Lake Superior maritime heritage), civic nonprofits, and strong entry-level pay-to-rent ratios.',
  ),
  GeographicHub(
    name: 'Denver & Boulder',
    states: 'CO',
    region: HubRegion.midwestMountain,
    strengths: 'Mountain West progressive hub for CRM and historic preservation consulting, History Colorado, and NPS Intermountain regional offices.',
  ),
];

const List<HiringWave> _hiringWaves = <HiringWave>[
  HiringWave(
    title: 'Wave 1: Federal Seasonal & NPS / Pathways',
    employers: 'National Park Service (WWII & maritime parks), NARA, NOAA',
    peakWindow: 'Oct 2026 to Jan 2027',
    notes: 'High-demand NPS listings enforce 75-to-800 applicant caps and can close in 24 to 48 hours. Turn on daily USAJOBS saved-search alerts early.',
  ),
  HiringWave(
    title: 'Wave 2: Museum Fellowships & Heritage Corps',
    employers: 'Smithsonian (SOLAA), maritime & medical museums, ACE EPIC, SCA',
    peakWindow: 'Dec 2026 to Mar 2027',
    notes: 'Smithsonian summer cohorts cluster between Feb 1 and Mar 15, 2027. Qualifying SCA/ACE terms grant Public Land Corps hiring authority.',
  ),
  HiringWave(
    title: 'Wave 3: CRM & Historic Preservation Field Season',
    employers: 'ESA, SWCA, regional CRM consultants, state SHPO surveys',
    peakWindow: 'Jan 2027 to May 2027',
    notes: 'Firms staff up ahead of spring survey seasons; architectural history assistant roles hire steadily year-round.',
  ),
  HiringWave(
    title: 'Wave 4: Just-in-Time Nonprofit, Media, Publishing & Policy',
    employers: 'Trade/university presses, PBS/GBH, think tanks, legal advocacy, museum grants',
    peakWindow: 'Feb 2027 to Jun 2027',
    notes: 'Teams post 4 to 10 weeks before start date. Applying in December is usually too early for June starts in these tracks.',
  ),
];

const List<HiringWaveMilestone> _hiringMilestones = <HiringWaveMilestone>[
  HiringWaveMilestone(
    timeframe: 'December 2026',
    goal: 'Sort preferences and set federal alerts',
    actions: 'Complete the 24-role tasting menu (including 8 open 2027 listings) and narrow to 2 or 3 tracks. Create USAJOBS and Smithsonian SOLAA profiles and enable daily NPS/NARA GS-5 alerts.',
  ),
  HiringWaveMilestone(
    timeframe: 'January 2027',
    goal: 'Catch fellowship and seasonal deadlines',
    actions: 'Draft 2 or 3 track-specific resumes (plus a 2-page federal resume if targeting NPS/NARA). Submit SOLAA, ACE/SCA, and winter NPS applications. Message 5 alumni.',
  ),
  HiringWaveMilestone(
    timeframe: 'February 2027',
    goal: 'Complete alumni chats and target spring CRM',
    actions: 'Finish 3 to 5 fifteen-minute alumni chats to verify degree gates and pay. Submit remaining mid-Feb to mid-Mar fellowship deadlines and spring CRM postings.',
  ),
  HiringWaveMilestone(
    timeframe: 'March to April 2027',
    goal: 'Main just-in-time application wave',
    actions: 'Submit 5 to 10 tailored applications per week across publishing, documentary, policy research, and museum development. Polish your 3-to-5-page writing sample.',
  ),
  HiringWaveMilestone(
    timeframe: 'May 2027',
    goal: 'Interview and compare tradeoffs',
    actions: 'Practice walking through primary-source research methods and public communication stories. Compare pay, cost of living, seasonal vs. permanent stability, and degree expectations.',
  ),
  HiringWaveMilestone(
    timeframe: 'June 2027',
    goal: 'Graduate and close or bridge',
    actions: 'Finalize offers. If permanent interviews are still moving, take a paid summer museum fellowship, ACE/SCA heritage term, or short-term digitization contract.',
  ),
];

const List<ActionPlanItem> _actionPlanItems = <ActionPlanItem>[
  // Sprint 1: Federal and Fellowship Setup (Dec 18 to Jan 2)
  ActionPlanItem(
    id: 'w1-usajobs',
    phase: ActionPhase.sprint1Setup,
    title: 'Set 4 daily USAJOBS saved-search alerts',
    timeframe: 'Dec 18 to Jan 2',
    summary: 'Create your USAJOBS account and configure daily email alerts for key GS-5/7 series before winter applicant caps close.',
    details: <String>[
      'Popular NPS and NARA postings frequently cap applicants and can close within 24 to 48 hours of opening.',
      'Filter locations to progressive coastal, Mid-Atlantic, and Midwest hubs (MD, DC, PA, MA, CA, WA, OR, IL, MN).',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'w1-usajobs-1',
        label: 'GS-1421 (Archives Technician) filtered to NARA and civilian agencies',
      ),
      ActionSubStep(
        id: 'w1-usajobs-2',
        label: 'GS-0025 (Park Ranger) and GS-0090 (Park Guide) filtered to National Park Service',
      ),
      ActionSubStep(
        id: 'w1-usajobs-3',
        label: 'GS-1016 (Museum Specialist & Technician) filtered to NPS, Smithsonian, and civilian agencies',
      ),
      ActionSubStep(
        id: 'w1-usajobs-4',
        label: 'GS-1411 (Library Technician) filtered to NIH and National Library of Medicine',
      ),
    ],
    links: <RolePortal>[
      RolePortal(label: 'USAJOBS', url: 'https://www.usajobs.gov/'),
      RolePortal(
        label: 'NIH Open Positions',
        url: 'https://hr.nih.gov/careers/open-positions',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'w1-fed-resume',
    phase: ActionPhase.sprint1Setup,
    title: 'Draft a strict 2-page federal resume',
    timeframe: 'Dec 18 to Jan 2',
    summary: 'Build a USAJOBS-compliant two-page resume containing all required federal fields and series qualification keywords.',
    details: <String>[
      'Under current OPM Merit Hiring Plan rules, USAJOBS enforces a strict two-page limit and rejects longer uploads.',
      '24+ History semester hours qualifies for GS-5; a 3.0+ cumulative or 3.5+ major GPA can qualify for Superior Academic Achievement GS-7 ladders.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'w1-fed-resume-1',
        label: 'Include job titles, employers, month/year dates, and hours worked per week for every role',
      ),
      ActionSubStep(
        id: 'w1-fed-resume-2',
        label: 'Add education, cumulative/major GPA, and total History semester hours for GS-5/GS-7 eligibility',
      ),
      ActionSubStep(
        id: 'w1-fed-resume-3',
        label: 'Mirror federal keywords (archival rehousing, primary-source reference, interpretive talks, visitor services) within 2 pages',
      ),
    ],
    links: <RolePortal>[
      RolePortal(
        label: 'USAJOBS Resume Guidance',
        url: 'https://www.usajobs.gov/help/faq/application/documents/resume/what-to-include/',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'w1-solaa',
    phase: ActionPhase.sprint1Setup,
    title: 'Create Smithsonian SOLAA profile & bookmark units',
    timeframe: 'Dec 18 to Jan 2',
    summary: 'Set up your SOLAA portal account and track exact unit deadlines ahead of the March 1, 2027 Summer cohort cutoff.',
    details: <String>[
      'National Air and Space Museum Summer 2027 closes January 31, 2027; primary NMAH and Smithsonian Institution Archives Summer 2027 deadlines are March 1, 2027 (check exact unit dates inside SOLAA).',
      'Bookmark NMAH Division of Medicine & Science, Division of Political & Military History, NASM, and Smithsonian Institution Archives.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'w1-solaa-1',
        label: 'Register your account and profile on solaa.si.edu',
      ),
      ActionSubStep(
        id: 'w1-solaa-2',
        label: 'Bookmark NMAH (Medicine & Science; Political & Military History) and Smithsonian Institution Archives',
      ),
      ActionSubStep(
        id: 'w1-solaa-3',
        label: 'Record exact essay prompts, reference count, and submission deadline for each target unit',
      ),
    ],
    links: <RolePortal>[
      RolePortal(label: 'Smithsonian SOLAA', url: 'https://solaa.si.edu/'),
      RolePortal(
        label: 'SI Internships Portal',
        url: 'https://internships.si.edu/',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'w1-corps',
    phase: ActionPhase.sprint1Setup,
    title: 'Set ACE EPIC & SCA heritage corps alerts',
    timeframe: 'Dec 18 to Jan 2',
    summary: 'Track paid 6-to-12-month NPS archival, museum cataloging, and interpretation placements with Public Land Corps hiring authority.',
    details: <String>[
      'Qualifying 640-hour terms inside National Park Service units earn Public Land Corps non-competitive federal hiring authority.',
      'Filter open listings for Archives, Museum, Cultural Resources, and Interpretation in progressive target states.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'w1-corps-1',
        label: 'Check ACE EPIC cultural resources and museum postings and enable alerts',
      ),
      ActionSubStep(
        id: 'w1-corps-2',
        label: 'Create an SCA profile and filter for Archives, Museum, and Interpretation terms',
      ),
    ],
    links: <RolePortal>[
      RolePortal(
        label: 'ACE EPIC Board',
        url: 'https://usaconservation.applicantpool.com/jobs/',
      ),
      RolePortal(
        label: 'SCA Board',
        url: 'https://myjobs.adp.com/scacareers/cx/job-listing',
      ),
    ],
  ),

  // Sprint 2: Three Tailored One-Page Resumes (Jan 3 to Jan 18)
  ActionPlanItem(
    id: 'w2-res-archives',
    phase: ActionPhase.sprint2Resumes,
    title: 'Build Resume A: Archives & Special Collections',
    timeframe: 'Jan 3 to Jan 18',
    summary: 'Tailor a one-page archival resume for NARA, NLM, Internet Archive, APS, and university special collections.',
    details: <String>[
      'Lead with primary-source research, cataloging/indexing, Chicago/Turabian citations, and metadata hygiene.',
      'Frame historic-house tour guiding around collections stewardship, visitor-flow protection, and factual historical inquiry.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'w2-res-archives-1',
        label: 'Add archival skills line (primary-source research, cataloging, Chicago/Turabian, Zotero/Airtable)',
      ),
      ActionSubStep(
        id: 'w2-res-archives-2',
        label: 'Lead experience section with wartime field medicine thesis archival research bullet',
      ),
      ActionSubStep(
        id: 'w2-res-archives-3',
        label: 'Export clean one-page PDF tailored for archives and special collections',
      ),
    ],
    templates: <ActionCopyTemplate>[
      ActionCopyTemplate(
        title: 'Resume A Bullet Outline (Archives)',
        body:
            'SKILLS: Primary-Source Archival Research, Document Cataloging & Indexing, Chicago/Turabian Citations, Metadata Organization (Zotero, Airtable/Excel), Sensitive Historical Records Handling\n\n'
            '- Conducted independent primary-source research for a senior history thesis on World War II battlefield medicine, locating, indexing, and cross-checking military medical records and clinical accounts under strict citation standards.\n'
            '- Managed scheduled historic-house visitor flow and protected historic interior spaces as a historical tour guide, upholding site preservation rules and answering factual historical inquiries.',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'w2-res-museum',
    phase: ActionPhase.sprint2Resumes,
    title: 'Build Resume B: Medical & Maritime Museum Educator',
    timeframe: 'Jan 3 to Jan 18',
    summary: 'Tailor a one-page public-interpretation resume for medical and maritime museums.',
    details: <String>[
      'Put live tour-guiding experience at the top of the page, highlighting pacing, group engagement, and unscripted Q&A.',
      'Pair it with your ability to translate wartime surgical and maritime primary sources into clear stories for general audiences.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'w2-res-museum-1',
        label: 'Lead with historic-house tour-guide bullet emphasizing pacing, public speaking, and live Q&A',
      ),
      ActionSubStep(
        id: 'w2-res-museum-2',
        label: 'Add medical and maritime research synthesis bullet for exhibit and public audiences',
      ),
      ActionSubStep(
        id: 'w2-res-museum-3',
        label: 'Export clean one-page PDF tailored for museum education and collections roles',
      ),
    ],
    templates: <ActionCopyTemplate>[
      ActionCopyTemplate(
        title: 'Resume B Bullet Outline (Museum Educator)',
        body:
            'SKILLS: Live Historical Interpretation, Guided Group Tours & Q&A, Medical & Maritime History Research, Artifact & Exhibit Context, Visitor Experience\n\n'
            '- Delivered accurate, engaging historical tours for diverse public groups as a historical tour guide, managing pacing, audience engagement, and live Q&A across high-volume shifts.\n'
            '- Researched and synthesized primary historical sources on World War II battlefield medicine for a senior thesis, translating complex wartime surgical and triage history into clear narratives for general readers.',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'w2-res-research',
    phase: ActionPhase.sprint2Resumes,
    title: 'Build Resume C: Archival Researcher & Public History',
    timeframe: 'Jan 3 to Jan 18',
    summary: 'Tailor a one-page narrative-research resume for NPS interpretation, documentary media, and public-history teams.',
    details: <String>[
      'Emphasize source verification across conflicting primary accounts, provenance tracking, and research briefing memos.',
      'Highlight translating architectural and social history into spoken scripts and public interpretation.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'w2-res-research-1',
        label: 'Highlight archival fact-checking, provenance notes, and citation packets from your thesis',
      ),
      ActionSubStep(
        id: 'w2-res-research-2',
        label: 'Frame tour guiding as narrative scripting and unscripted public historical Q&A',
      ),
      ActionSubStep(
        id: 'w2-res-research-3',
        label: 'Export clean one-page PDF tailored for archival research and documentary roles',
      ),
    ],
    templates: <ActionCopyTemplate>[
      ActionCopyTemplate(
        title: 'Resume C Bullet Outline (Research & Public History)',
        body:
            'SKILLS: Archival Fact-Checking, Historical Narrative Synthesis, Oral History & Primary-Source Verification, Public Interpretation, Research Briefing Memos\n\n'
            '- Built a source-verified historical narrative on World War II battlefield medicine from conflicting primary accounts, organizing timelines, provenance notes, and citation packets ready for documentary or exhibition review.\n'
            '- Translated architectural and social history into structured spoken scripts and unscripted visitor Q&A as a historical tour guide.',
      ),
    ],
  ),

  // Sprint 3: Writing Sample, References, and Alumni Chats (Jan 19 to Jan 31)
  ActionPlanItem(
    id: 'w3-writing-sample',
    phase: ActionPhase.sprint3Outreach,
    title: 'Prepare standalone 3-to-5-page writing sample PDF',
    timeframe: 'Jan 19 to Jan 31',
    summary: 'Select and polish a self-contained excerpt from your wartime field medicine senior thesis with a brief context note.',
    details: <String>[
      'Choose a focused section (such as field triage, evacuation logistics, or front-line surgical care) showcasing primary-source analysis.',
      'Add a 3-sentence context box at the top of page 1 so a non-specialist hiring manager immediately understands the thesis argument.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'w3-writing-sample-1',
        label: 'Select a tight 3-to-5-page standalone excerpt showcasing primary-source analysis',
      ),
      ActionSubStep(
        id: 'w3-writing-sample-2',
        label: 'Add a 3-sentence context header on page 1 framing the thesis question',
      ),
      ActionSubStep(
        id: 'w3-writing-sample-3',
        label: 'Verify Chicago/Turabian footnotes, proofread aloud, and export a cleanly named PDF',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'w3-references',
    phase: ActionPhase.sprint3Outreach,
    title: 'Request 2 professor references early (Dec to Jan)',
    timeframe: 'Dec 20 to Jan 20',
    summary: 'Email two faculty members before Christmas for January deadlines (Jan 4 to 16) or by Jan 20 for March 1 SOLAA and fellowships.',
    details: <String>[
      'Include your current resume, thesis excerpt, and target deadline list once they confirm.',
      'Prioritize your thesis advisor plus one professor who can speak directly to your primary-source research and writing.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'w3-references-1',
        label: 'Email Reference #1 (thesis advisor) and confirm willingness before Feb 1',
      ),
      ActionSubStep(
        id: 'w3-references-2',
        label: 'Email Reference #2 (second History faculty or supervisor) and confirm willingness',
      ),
      ActionSubStep(
        id: 'w3-references-3',
        label: 'Send confirmed references a single packet with resume, writing sample, and deadline list',
      ),
    ],
    templates: <ActionCopyTemplate>[
      ActionCopyTemplate(
        title: 'Professor Reference Request Email',
        body:
            'Subject: Reference request for museum and archives applications (June 2027 grad)\n\n'
            'Dear Professor [Name],\n\n'
            'I am graduating this June and applying to several summer and post-grad museum fellowships (including Smithsonian SOLAA, due March 1) as well as entry-level archival and museum roles in medical and maritime history. Would you be willing to serve as a reference for my applications? I would be glad to share my current resume, my wartime field medicine thesis excerpt, and a short list of target deadlines.\n\n'
            'Thank you for your time and mentorship,\n'
            '[Your Name]',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'w3-alumni',
    phase: ActionPhase.sprint3Outreach,
    title: 'Send 5 alumni informational-chat messages',
    timeframe: 'Jan 19 to Jan 31',
    summary: 'Reach out to five History alumni working in museums, archives, NPS, or documentary roles for 15-minute chats.',
    details: <String>[
      'Filter your university LinkedIn Alumni page by History, graduation years 2020 to 2026, and keywords Museum, Archive, Library, Park Ranger, or Documentary.',
      'Ask what an ordinary Tuesday looks like, whether MA/MLIS gates apply, and which entry titles open doors with a BA.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'w3-alumni-1',
        label: 'Identify 5 History alumni (2020 to 2026) in target museum, archive, or public-history roles',
      ),
      ActionSubStep(
        id: 'w3-alumni-2',
        label:
            'Send 5 short 15-minute chat requests using the outreach template',
      ),
      ActionSubStep(
        id: 'w3-alumni-3',
        label:
            'Complete chats and log degree-gate, pay, and stepping-stone notes',
      ),
    ],
    templates: <ActionCopyTemplate>[
      ActionCopyTemplate(
        title: 'LinkedIn Alumni Chat Request',
        body: 'Hi [Name], I am a senior History major at [University] graduating in June 2027 (focusing on WWII medical history and maritime history, with prior historic-house tour guide experience). I saw your path from [University] to [Role] at [Organization]. Would you have 15 minutes in the next couple of weeks for a quick phone or Zoom chat about what day-to-day work is really like and any advice for breaking in with a BA? No rush at all, and thanks either way!',
      ),
      ActionCopyTemplate(
        title: '4 Questions for 15-Minute Alumni Chats',
        body:
            '1. What does an ordinary, non-exciting Tuesday actually look like in your job?\n'
            '2. Did you hit any degree gate (MA or MLIS) in your organization, or do BAs have room to advance?\n'
            '3. Which research, writing, or organizational habits from your history classes show up most at work?\n'
            '4. What starting job titles or stepping-stone programs should I search to land work similar to yours?',
      ),
    ],
  ),

  // Spring 2027 Milestones (Feb to Jun 2027)
  ActionPlanItem(
    id: 'w4-fellowships',
    phase: ActionPhase.spring2027,
    title: 'Submit March 1 SOLAA & museum fellowship applications',
    timeframe: 'Feb to Mar 1, 2027',
    summary: 'Submit Smithsonian SOLAA, paid summer museum fellowships, and spring heritage corps applications ahead of fixed deadlines.',
    details: <String>[
      'Confirm both references have uploaded their letters at least 48 hours before each portal cutoff.',
      'Double-check Philadelphia, Maryland, Massachusetts, and Chicago medical and maritime fellowship pages for February deadlines.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'w4-fellowships-1',
        label:
            'Submit Smithsonian SOLAA Summer 2027 applications before March 1',
      ),
      ActionSubStep(
        id: 'w4-fellowships-2',
        label: 'Submit regional museum, archive, and ACE EPIC / SCA summer applications',
      ),
      ActionSubStep(
        id: 'w4-fellowships-3',
        label: 'Confirm reference uploads and save confirmation receipts',
      ),
    ],
    links: <RolePortal>[
      RolePortal(label: 'Smithsonian SOLAA', url: 'https://solaa.si.edu/'),
      RolePortal(
        label: 'NLM History of Medicine',
        url: 'https://www.nlm.nih.gov/hmd/getinvolved/index.html',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'w4-weekly-boards',
    phase: ActionPhase.spring2027,
    title: 'Run weekly niche board scans (AAM, ArchivesGig, CAMM)',
    timeframe: 'Jan to May 2027',
    summary: 'Bookmark the three highest-signal niche boards and scan them once a week alongside daily USAJOBS emails.',
    details: <String>[
      'Consistent weekly scans catch small museum and archive postings that never appear on large aggregator sites.',
      'Pair with target-employer career pages in Philadelphia, Maryland/DC, coastal Massachusetts, Chicago, and the Pacific Northwest.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'w4-weekly-boards-1',
        label:
            'Bookmark AAM JobHQ, ArchivesGig, and CAMM in one browser folder',
      ),
      ActionSubStep(
        id: 'w4-weekly-boards-2',
        label: 'Set a recurring 30-minute weekly scan and save promising leads into the Search tab',
      ),
    ],
    links: <RolePortal>[
      RolePortal(label: 'AAM JobHQ', url: 'https://jobhq.aam-us.org/'),
      RolePortal(label: 'ArchivesGig', url: 'https://archivesgig.com/'),
      RolePortal(
        label: 'CAMM Maritime Directory',
        url: 'https://councilofamericanmaritimemuseums.org/',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'w4-spring-push',
    phase: ActionPhase.spring2027,
    title: 'Execute March to April just-in-time application wave',
    timeframe: 'Mar to Apr 2027',
    summary: 'Send 5 to 10 tailored applications per week across museums, archives, libraries, and public-history openings.',
    details: <String>[
      'Nonprofit museums and libraries typically hire 4 to 8 weeks before start date, making March through May peak season for June grads.',
      'Match Resume A, B, or C to each posting rather than sending a single generic document.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'w4-spring-push-1',
        label: 'Submit tailored applications to target medical, maritime, and archival employers',
      ),
      ActionSubStep(
        id: 'w4-spring-push-2',
        label: 'Customize cover letters around specific collections, exhibits, or archival holdings',
      ),
      ActionSubStep(
        id: 'w4-spring-push-3',
        label: 'Follow up with alumni contacts when openings appear at their organizations',
      ),
    ],
  ),
  ActionPlanItem(
    id: 'w4-interviews',
    phase: ActionPhase.spring2027,
    title: 'Prepare interviews, compare offers, or lock summer bridge',
    timeframe: 'May to Jun 2027',
    summary: 'Rehearse archival and interpretation stories, evaluate total cost-of-living tradeoffs, and close an offer or paid bridge.',
    details: <String>[
      'Weigh modest museum or archive pay against local rent (affordable cities like Philadelphia, Frederick, New Bedford, or Chicago stretch further than NYC or SF).',
      'If permanent interviews run into summer, accept a paid fellowship, ACE/SCA heritage term, or short-term digitization role to build archival credentials.',
    ],
    subSteps: <ActionSubStep>[
      ActionSubStep(
        id: 'w4-interviews-1',
        label: 'Practice 3 stories covering primary-source verification, visitor Q&A, and collections care',
      ),
      ActionSubStep(
        id: 'w4-interviews-2',
        label: 'Compare offers across pay vs. local rent, permanent vs. term stability, and BA growth path',
      ),
      ActionSubStep(
        id: 'w4-interviews-3',
        label: 'Finalize start date or confirm paid summer fellowship / heritage corps bridge',
      ),
    ],
  ),
];
