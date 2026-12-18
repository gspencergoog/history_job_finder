/// Bundled anonymous seed catalog for entry-level History BA roles and search
/// tools across non-defense employers in progressive U.S. regions.
///
/// Contains zero personal, university, or identifying local employer details.
library;

import 'models.dart';

/// Immutable bundled dataset covering 26 concrete non-defense roles, 8 tracks,
/// 4 resume templates, 4 writing-sample guide items, 5 alumni prompts,
/// 21 boards plus 5 boolean queries, 10 progressive hubs, 4 hiring waves,
/// and 6 monthly milestones.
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

  /// All 26 seeded non-defense roles across the 8 History BA career tracks.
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

  /// Ten progressive U.S. geographic hubs tagged by [HubRegion].
  List<GeographicHub> get geographicHubs => _geographicHubs;

  /// Four distinct hiring waves across federal, museum, CRM, and nonprofit sectors.
  List<HiringWave> get hiringWaves => _hiringWaves;

  /// Six monthly milestones spanning December 2026 through June 2027.
  List<HiringWaveMilestone> get hiringMilestones => _hiringMilestones;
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
  // Round 2: Focused Medical History, Archives/Fellowships & Maritime Targets
  RoleEntry(
    id: 'science-history-institute-archivist',
    track: CareerTrackId.medicalHistoryHealth,
    title: 'Othmer Library, Oral History, or Museum Guide Associate',
    company: 'Science History Institute',
    location: 'Philadelphia, PA',
    isDirectSubjectMatch: true,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    salaryRange: r'$45k-$56k/yr (est.)',
    workSetting: 'On-site museum & Othmer Library',
    typicalSchedule: 'Monday-Friday (some museum weekends)',
    hiringWindow: 'Rolling + winter/spring cohorts',
    keySkills: <String>[
      'Archival Research',
      'Oral History',
      'Rare Book Handling',
      'Public Interpretation',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Science History Institute',
        url: 'https://www.sciencehistory.org/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.70,
      PreferenceAxis.publicIntensity: 0.45,
      PreferenceAxis.workSetting: 0.35,
      PreferenceAxis.careerHorizon: 0.30,
      PreferenceAxis.subjectVsPay: 0.25,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-r17-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Assist visiting scholars in the Othmer Library with rare pharmaceutical, medical, and life-sciences archives.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-r17-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Transcribe and index oral history interviews documenting 20th-century scientific and medical breakthroughs.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 'r2-r17-s3',
        category: StatementCategory.typicalTuesday,
        text: 'Lead gallery talks and help prepare digital exhibitions connecting laboratory artifacts to human health history.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 'r2-r17-s4',
        category: StatementCategory.whyYouFit,
        text: 'Combines primary-source library archives with public storytelling around medical and scientific history.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r17-s5',
        category: StatementCategory.whyYouFit,
        text: 'Strong nonprofit benefits in affordable Philadelphia, walking distance from the Mutter Museum and APS.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r17-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Specialized mid-sized staff means entry openings appear intermittently rather than in large annual classes.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 'r2-r17-s7',
        category: StatementCategory.honestTradeoff,
        text: 'Advancing into senior librarian or curator ranks typically favors an MLIS or graduate history credential.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
    ],
  ),
  RoleEntry(
    id: 'civil-war-medicine-educator',
    track: CareerTrackId.medicalHistoryHealth,
    title: 'Historical Interpreter or Collections & Education Associate',
    company: 'National Museum of Civil War Medicine',
    location: 'Frederick, MD (DC/Baltimore corridor)',
    isDirectSubjectMatch: true,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    salaryRange: r'$40k-$48k/yr (est.)',
    workSetting: 'On-site historic museum',
    typicalSchedule: 'Includes weekend gallery shifts',
    hiringWindow: 'Rolling + spring seasonal',
    keySkills: <String>[
      'Battlefield Medicine History',
      'Guided Tours',
      'Artifact Care',
      'Public Q&A',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Museum Employment',
        url: 'https://www.civilwarmed.org/get-involved/employment/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.35,
      PreferenceAxis.publicIntensity: 0.80,
      PreferenceAxis.workSetting: 0.15,
      PreferenceAxis.careerHorizon: 0.45,
      PreferenceAxis.subjectVsPay: 0.10,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-r18-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Lead tours explaining battlefield triage, ambulance evacuation systems, and historical surgical care.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.publicIntensity,
        ],
      ),
      StatementItem(
        id: 'r2-r18-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Care for medical instruments, field hospital artifacts, and historic surgical kits while researching new exhibit labels.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-r18-s3',
        category: StatementCategory.whyYouFit,
        text: 'Independent 501c3 museum dedicated 100% to wartime field medicine, directly matching medical history research and guiding.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r18-s4',
        category: StatementCategory.whyYouFit,
        text: 'Located in progressive Maryland within reach of D.C. and Baltimore archives at noticeably lower housing cost.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r18-s5',
        category: StatementCategory.honestTradeoff,
        text: 'Small nonprofit staff means modest entry pay, wearing multiple operational hats, and regular weekend coverage.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.subjectVsPay,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-r18-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Compact core team posts permanent full-time openings sporadically alongside volunteer and intern cohorts.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
    ],
  ),
  RoleEntry(
    id: 'imss-chicago-collections',
    track: CareerTrackId.medicalHistoryHealth,
    title: 'Collections, Library, or Education Associate',
    company: 'International Museum of Surgical Science',
    location: 'Chicago, IL',
    isDirectSubjectMatch: true,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    salaryRange: r'$42k-$50k/yr (est.)',
    workSetting: 'On-site historic mansion museum & library',
    typicalSchedule: 'Includes weekend rotation',
    hiringWindow: 'Rolling + seasonal internships',
    keySkills: <String>[
      'Medical Collections',
      'Rare Book Cataloging',
      'Visitor Tours',
      'Exhibit Research',
    ],
    portals: <RolePortal>[
      RolePortal(label: 'IMSS Employment', url: 'https://imss.org/employment/'),
      RolePortal(
        label: 'IMSS Internships',
        url: 'https://imss.org/internships/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.50,
      PreferenceAxis.publicIntensity: 0.65,
      PreferenceAxis.workSetting: 0.20,
      PreferenceAxis.careerHorizon: 0.45,
      PreferenceAxis.subjectVsPay: 0.15,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-r19-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Catalog historical surgical instruments, anatomical illustrations, and rare medical texts in the museum library.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-r19-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Guide visitors and student groups through galleries tracing global surgical innovation and battlefield trauma advances.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 'r2-r19-s3',
        category: StatementCategory.whyYouFit,
        text: 'Dedicated medical history mission combining rare books, physical artifacts, and historic-house visitor flow.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r19-s4',
        category: StatementCategory.whyYouFit,
        text: 'Chicago offers strong transit, progressive civic culture, and manageable entry-level rent compared to coastal cities.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r19-s5',
        category: StatementCategory.honestTradeoff,
        text: 'Smaller museum budget means many openings start part-time or via structured semester library and collections internships.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 'r2-r19-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Front-of-house gallery shifts include weekend coverage and visitor admissions alongside collections work.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.publicIntensity,
          PreferenceAxis.workSetting,
        ],
      ),
    ],
  ),
  RoleEntry(
    id: 'nlm-history-of-medicine-tech',
    track: CareerTrackId.archivesDigitalHumanities,
    title: 'History of Medicine Library Tech or Post-Bacc Fellow',
    company: 'National Library of Medicine (NIH)',
    location: 'Bethesda, MD',
    isDirectSubjectMatch: true,
    isPermanentFullTime: true,
    hasBaGrowthPath: false,
    salaryRange: r'$45k-$58k/yr (GS-5/7)',
    workSetting: 'On-site archival stacks & reading room',
    typicalSchedule: 'Monday-Friday 40 hrs/wk',
    hiringWindow: 'Rolling USAJOBS + winter/spring fellowships',
    keySkills: <String>[
      'Medical Archives',
      'Cataloging & Metadata',
      'Primary-Source Reference',
      'Digital Preservation',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'NLM History of Medicine',
        url: 'https://www.nlm.nih.gov/hmd/getinvolved/index.html',
      ),
      RolePortal(
        label: 'NIH Open Positions',
        url: 'https://hr.nih.gov/careers/open-positions',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.90,
      PreferenceAxis.publicIntensity: 0.25,
      PreferenceAxis.workSetting: 0.55,
      PreferenceAxis.careerHorizon: 0.65,
      PreferenceAxis.subjectVsPay: 0.30,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-r20-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Retrieve and catalog rare medical manuscripts, historic Army Medical Library volumes, and wartime clinical films.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-r20-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Assist researchers in the History of Medicine reading room and help verify metadata for digitized archival collections.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 'r2-r20-s3',
        category: StatementCategory.whyYouFit,
        text: 'Civilian NIH institution housing the largest biomedical history archive in the world, including deep WWII medical holdings.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r20-s4',
        category: StatementCategory.whyYouFit,
        text: 'Predictable federal schedule and benefits in progressive Montgomery County near NARA College Park.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 'r2-r20-s5',
        category: StatementCategory.honestTradeoff,
        text: 'Federal hiring via USAJOBS moves slowly and requires a tight two-page federal resume tailored to GS series keywords.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 'r2-r20-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Advancing beyond library technician grades into titled librarian or historian positions usually requires an MLIS or MA.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
    ],
  ),
  RoleEntry(
    id: 'smithsonian-solaa-nmah-archives',
    track: CareerTrackId.archivesDigitalHumanities,
    title: 'Archives or History of Medicine Intern (SOLAA)',
    company: 'Smithsonian Institution (NMAH & Archives)',
    location: 'Washington, D.C.',
    isDirectSubjectMatch: true,
    isPermanentFullTime: false,
    hasBaGrowthPath: true,
    salaryRange: r'$700-$1,200/wk stipend',
    workSetting: 'On-site museum & archival vault',
    typicalSchedule: 'Monday-Friday 10-to-12-week cohort',
    hiringWindow: 'Summer deadline: Mar 1, 2027',
    keySkills: <String>[
      'Archival Processing',
      'Exhibit Research',
      'Finding Aids',
      'Primary-Source Writing',
    ],
    portals: <RolePortal>[
      RolePortal(label: 'Smithsonian SOLAA', url: 'https://solaa.si.edu/'),
      RolePortal(label: 'SI Internships', url: 'https://internships.si.edu/'),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.85,
      PreferenceAxis.publicIntensity: 0.35,
      PreferenceAxis.workSetting: 0.45,
      PreferenceAxis.careerHorizon: 0.85,
      PreferenceAxis.subjectVsPay: 0.15,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-r21-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Process archival boxes, write finding aids, and research WWII or medical artifacts at NMAH or Smithsonian Archives.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-r21-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Join curators and archivists for collection reviews, conservation check-ins, and exhibition research memos.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 'r2-r21-s3',
        category: StatementCategory.whyYouFit,
        text: 'Stipended summer term right after June graduation that unlocks national museum and archive references.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 'r2-r21-s4',
        category: StatementCategory.whyYouFit,
        text: 'Direct access to the Division of Medicine and Science collections without needing a graduate degree upfront.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r21-s5',
        category: StatementCategory.honestTradeoff,
        text: 'Fixed-term cohort (10 to 12 weeks) rather than permanent staff, requiring a parallel fall job search.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 'r2-r21-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Highly competitive national applicant pools with strict March 1 summer deadlines and professor reference requirements.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
    ],
  ),
  RoleEntry(
    id: 'aps-library-museum-fellow',
    track: CareerTrackId.archivesDigitalHumanities,
    title: 'Library, Archival Processing, or Museum Guide Associate',
    company: 'American Philosophical Society Library & Museum',
    location: 'Philadelphia, PA',
    isDirectSubjectMatch: true,
    isPermanentFullTime: true,
    hasBaGrowthPath: false,
    salaryRange: r'$44k-$54k/yr (est.)',
    workSetting: 'On-site research library & museum',
    typicalSchedule: 'Monday-Friday (museum guides include weekends)',
    hiringWindow: 'Rolling + winter/spring fellowships',
    keySkills: <String>[
      'Manuscript Processing',
      'History of Science & Medicine',
      'Cataloging',
      'Public Tours',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'APS Career Opportunities',
        url: 'https://www.amphilsoc.org/content/career-opportunities',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.85,
      PreferenceAxis.publicIntensity: 0.40,
      PreferenceAxis.workSetting: 0.45,
      PreferenceAxis.careerHorizon: 0.65,
      PreferenceAxis.subjectVsPay: 0.25,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-r22-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Process historical manuscript collections, digitize primary sources, and assist scholars in the Independence Mall library.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-r22-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Support exhibition research or guide museum visitors through displays on American science, medicine, and exploration.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 'r2-r22-s3',
        category: StatementCategory.whyYouFit,
        text: 'One of the deepest history-of-science and medical archives in the U.S., pairing hands-on manuscripts with public tours.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r22-s4',
        category: StatementCategory.whyYouFit,
        text: 'Anchors an affordable Philadelphia cluster alongside Mutter Museum, Science History Institute, and Independence Seaport.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r22-s5',
        category: StatementCategory.honestTradeoff,
        text: 'Senior archivist and research-fellowship tracks usually expect an MLIS or graduate study in history.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 'r2-r22-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Small learned society posts entry staff seats selectively rather than hiring large cohorts each year.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
    ],
  ),
  RoleEntry(
    id: 'ace-sca-nps-archives-corps',
    track: CareerTrackId.publicHistoryParks,
    title: 'NPS Archives, Museum Cataloging, or Heritage Corps Member',
    company: 'ACE EPIC / Student Conservation Association',
    location: 'SF Bay Area, Boston, PNW, or DC/MD',
    isDirectSubjectMatch: true,
    isPermanentFullTime: false,
    hasBaGrowthPath: true,
    salaryRange: r'$450-$800/wk + Ed Award',
    workSetting: 'On-site NPS parks & archival labs',
    typicalSchedule: 'Monday-Friday 6-to-12-month placement',
    hiringWindow: 'Dec 2026-Mar 2027 cohorts',
    keySkills: <String>[
      'NPS Museum Cataloging',
      'Archival Rehousing',
      'Historic Site Research',
      'Collections Inventory',
    ],
    portals: <RolePortal>[
      RolePortal(label: 'ACE EPIC', url: 'https://www.usaconservation.org/'),
      RolePortal(label: 'SCA Positions', url: 'https://www.thesca.org/'),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.65,
      PreferenceAxis.publicIntensity: 0.40,
      PreferenceAxis.workSetting: 0.30,
      PreferenceAxis.careerHorizon: 0.85,
      PreferenceAxis.subjectVsPay: 0.20,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-r23-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Catalog museum objects, rehouse fragile park archives, and build finding aids inside National Park Service sites.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-r23-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Research historic shipyards, coastal forts, or WWII home-front records alongside federal curators and rangers.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r23-s3',
        category: StatementCategory.whyYouFit,
        text: 'Qualifying terms confer Public Land Corps non-competitive federal hiring authority for permanent NPS and NARA jobs.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 'r2-r23-s4',
        category: StatementCategory.whyYouFit,
        text: 'Gives hands-on federal museum and archival credentials directly out of undergrad without waiting for USAJOBS cycles.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 'r2-r23-s5',
        category: StatementCategory.honestTradeoff,
        text: 'AmeriCorps living stipend rather than full staff salary, though many placements include park housing or relocation help.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r23-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Fixed 6-to-12-month term requires converting to permanent federal or museum roles before the term ends.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
    ],
  ),
  RoleEntry(
    id: 'new-bedford-whaling-collections',
    track: CareerTrackId.maritimeHeritage,
    title: 'Museum Educator, Collections, or Research Library Assistant',
    company: 'New Bedford Whaling Museum',
    location: 'New Bedford, MA',
    isDirectSubjectMatch: true,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    salaryRange: r'$40k-$50k/yr (est.)',
    workSetting: 'On-site maritime museum & library',
    typicalSchedule: 'Monday-Friday or Tuesday-Saturday',
    hiringWindow: 'Rolling + spring hiring',
    keySkills: <String>[
      'Ship Logbooks',
      'Maritime Archives',
      'Collections Care',
      'Public Tours',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'Whaling Museum',
        url: 'https://www.whalingmuseum.org/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.55,
      PreferenceAxis.publicIntensity: 0.60,
      PreferenceAxis.workSetting: 0.25,
      PreferenceAxis.careerHorizon: 0.40,
      PreferenceAxis.subjectVsPay: 0.20,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-r24-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Work with historic ship logbooks, nautical charts, and maritime manuscripts in the accredited research library.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-r24-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Lead gallery tours on Atlantic seafaring and coastal heritage while supporting artifact cataloging and exhibit prep.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.publicIntensity],
      ),
      StatementItem(
        id: 'r2-r24-s3',
        category: StatementCategory.whyYouFit,
        text: 'Pairs genuine archival maritime logbooks with public interpretation inside a major coastal museum.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r24-s4',
        category: StatementCategory.whyYouFit,
        text: 'Coastal Massachusetts setting with progressive state culture and much lower rent than downtown Boston.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r24-s5',
        category: StatementCategory.honestTradeoff,
        text: 'Regional museum pay scale and occasional weekend shifts during peak coastal tourist months.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.subjectVsPay,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-r24-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Smaller coastal city social scene than Boston or Providence, though both sit within an hour commute.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
    ],
  ),
  RoleEntry(
    id: 'uss-constitution-museum-educator',
    track: CareerTrackId.maritimeHeritage,
    title: 'Museum Educator or Collections Assistant',
    company: 'USS Constitution Museum',
    location: 'Boston, MA (Charlestown Navy Yard)',
    isDirectSubjectMatch: true,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    salaryRange: r'$44k-$54k/yr (est.)',
    workSetting: 'On-site waterfront museum',
    typicalSchedule: 'Includes weekend rotation',
    hiringWindow: 'Winter/spring + rolling',
    keySkills: <String>[
      'Maritime Interpretation',
      'Collections Care',
      'Visitor Engagement',
      'Primary-Source Storytelling',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'USS Constitution Museum',
        url: 'https://ussconstitutionmuseum.org/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.40,
      PreferenceAxis.publicIntensity: 0.75,
      PreferenceAxis.workSetting: 0.20,
      PreferenceAxis.careerHorizon: 0.40,
      PreferenceAxis.subjectVsPay: 0.20,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-r25-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Interpret naval and maritime artifacts, lead hands-on visitor programs, and answer live questions on maritime life.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.publicIntensity,
        ],
      ),
      StatementItem(
        id: 'r2-r25-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Support collections cataloging, archival research on crew diaries, and rotating gallery updates.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.dailyMedium],
      ),
      StatementItem(
        id: 'r2-r25-s3',
        category: StatementCategory.whyYouFit,
        text: 'Independent 501c3 nonprofit museum (not DoD) situated inside Boston National Historical Park.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r25-s4',
        category: StatementCategory.whyYouFit,
        text: 'Strong fit for prior tour-guiding skills with a clear BA growth path across museum education and exhibits.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.careerHorizon],
      ),
      StatementItem(
        id: 'r2-r25-s5',
        category: StatementCategory.honestTradeoff,
        text: 'High summer tourist crowds and Boston metro rent require budgeting or roommates on entry museum pay.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.publicIntensity,
          PreferenceAxis.subjectVsPay,
        ],
      ),
      StatementItem(
        id: 'r2-r25-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Weekend and holiday gallery shifts are standard for visitor-facing museum roles.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
    ],
  ),
  RoleEntry(
    id: 'independence-seaport-educator',
    track: CareerTrackId.maritimeHeritage,
    title: 'Maritime Educator, Shipboard Guide, or Collections Assistant',
    company: 'Independence Seaport Museum',
    location: 'Philadelphia, PA',
    isDirectSubjectMatch: true,
    isPermanentFullTime: true,
    hasBaGrowthPath: true,
    salaryRange: r'$40k-$50k/yr (est.)',
    workSetting: 'On-site museum & historic ships',
    typicalSchedule: 'Includes weekend waterfront shifts',
    hiringWindow: 'Rolling + spring hiring',
    keySkills: <String>[
      'Historic Ship Tours',
      'Maritime History',
      'Collections Handling',
      'Waterfront Programs',
    ],
    portals: <RolePortal>[
      RolePortal(
        label: 'ISM Job Portal',
        url: 'https://phillyseaport.isolvedhire.com/',
      ),
    ],
    axisPositions: <PreferenceAxis, double>{
      PreferenceAxis.dailyMedium: 0.30,
      PreferenceAxis.publicIntensity: 0.75,
      PreferenceAxis.workSetting: 0.15,
      PreferenceAxis.careerHorizon: 0.40,
      PreferenceAxis.subjectVsPay: 0.20,
    },
    statements: <StatementItem>[
      StatementItem(
        id: 'r2-r26-s1',
        category: StatementCategory.typicalTuesday,
        text: 'Guide visitors aboard historic vessels like Cruiser Olympia, interpreting naval life and maritime engineering.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.publicIntensity,
        ],
      ),
      StatementItem(
        id: 'r2-r26-s2',
        category: StatementCategory.typicalTuesday,
        text: 'Assist with maritime archive inquiries, boatshop programming, and collections care on the Delaware River waterfront.',
        taggedAxes: <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ],
      ),
      StatementItem(
        id: 'r2-r26-s3',
        category: StatementCategory.whyYouFit,
        text: 'Directly uses live historic-site tour guiding aboard authentic vessels rather than sitting in a generic office.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r26-s4',
        category: StatementCategory.whyYouFit,
        text: 'Completes a four-employer Philadelphia cluster alongside Mutter Museum, Science History Institute, and APS.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.subjectVsPay],
      ),
      StatementItem(
        id: 'r2-r26-s5',
        category: StatementCategory.honestTradeoff,
        text: 'Shipboard guiding involves standing outdoors in humid summers, navigating tight decks, and weekend shifts.',
        taggedAxes: <PreferenceAxis>[PreferenceAxis.workSetting],
      ),
      StatementItem(
        id: 'r2-r26-s6',
        category: StatementCategory.honestTradeoff,
        text: 'Nonprofit entry pay is modest, though Philadelphia housing costs stretch salaries farther than NYC or D.C.',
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
    title: 'Student Conservation Association (SCA)',
    subtitle: 'Paid NPS historic preservation, archives, and interpretation terms with PLC authority.',
    url: 'https://www.thesca.org/',
    category: 'Federal & Fellowships',
  ),
  SearchResource(
    title: 'American Conservation Experience (ACE)',
    subtitle: 'EPIC heritage corps placements in museum cataloging, archives, and sites.',
    url: 'https://www.usaconservation.org/',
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
    actions: 'Complete the 26-role tasting menu and narrow to 2 or 3 tracks. Create USAJOBS and Smithsonian SOLAA profiles and enable daily NPS/NARA GS-5 alerts.',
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
