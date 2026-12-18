import 'package:flutter_test/flutter_test.dart';
import 'package:history_job_finder/src/domain/models.dart';
import 'package:history_job_finder/src/state/app_controller.dart';
import 'package:history_job_finder/src/storage/browser_actions.dart';
import 'package:history_job_finder/src/storage/local_state_store.dart';
import 'package:history_job_finder/src/storage/url_fragment_adapter.dart';
import 'package:history_job_finder/src/ui/search_tab.dart';
import 'package:history_job_finder/src/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

Future<AppController> _createInitializedController({
  InMemoryStateStore? store,
  InMemoryUrlFragmentAdapter? urlAdapter,
}) async {
  final actualStore = store ?? InMemoryStateStore();
  final actualUrl = urlAdapter ?? InMemoryUrlFragmentAdapter();
  final controller = AppController(
    store: actualStore,
    urlFragmentAdapter: actualUrl,
  );
  await controller.initialize();
  return controller;
}

Widget _wrapWithApp(Widget child) {
  return MaterialApp(
    theme: buildHistoryJobFinderTheme(),
    home: Scaffold(body: child),
  );
}

void _expectCatalogItemsVisible(AppController controller) {
  for (final employer in controller.catalog.targetEmployers) {
    expect(find.text(employer.name), findsOneWidget);
  }
  for (final resource in controller.catalog.searchResources) {
    expect(find.text(resource.title), findsOneWidget);
  }
  for (final hub in controller.catalog.geographicHubs) {
    expect(find.text(hub.name), findsOneWidget);
  }
  for (final wave in controller.catalog.hiringWaves) {
    expect(find.text(wave.title), findsOneWidget);
  }
  for (final milestone in controller.catalog.hiringMilestones) {
    expect(find.text(milestone.timeframe), findsOneWidget);
  }
}

void main() {
  group('SearchTab', () {
    for (final viewport in const <Size>[Size(375, 812), Size(1280, 800)]) {
      testWidgets(
        'renders all 5 board categories, 26 resources, 10 hubs, 4 waves, and 6 milestones without overflow at ${viewport.width.toInt()}x${viewport.height.toInt()}',
        (tester) async {
          tester.view.physicalSize = viewport;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final urlAdapter = InMemoryUrlFragmentAdapter();
          final controller = await _createInitializedController(
            urlAdapter: urlAdapter,
          );
          addTearDown(() async {
            controller.dispose();
            await urlAdapter.dispose();
          });

          await tester.pumpWidget(
            _wrapWithApp(SearchTab(controller: controller)),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.text('Custom Posting Intake'), findsOneWidget);
          expect(find.text('Target Employers to Watch'), findsOneWidget);
          expect(find.text('Boards & Boolean Query Launcher'), findsOneWidget);
          expect(find.text('Museums & Maritime'), findsOneWidget);
          expect(find.text('Archives & Preservation'), findsOneWidget);
          expect(find.text('Federal & Fellowships'), findsOneWidget);
          expect(find.text('Media, Policy & Nonprofits'), findsOneWidget);
          expect(find.text('Boolean Queries'), findsOneWidget);
          expect(find.text('Progressive Geographic Hubs'), findsOneWidget);
          expect(find.text('Four-Wave Hiring Calendar'), findsOneWidget);

          _expectCatalogItemsVisible(controller);
        },
      );
    }

    testWidgets(
      'filters progressive hubs across All, East Coast, West Coast, and Midwest / Mountain',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = await _createInitializedController(
          urlAdapter: urlAdapter,
        );
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await tester.pumpWidget(
          _wrapWithApp(SearchTab(controller: controller)),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.widgetWithText(ChoiceChip, 'East Coast'),
        );
        await tester.tap(find.widgetWithText(ChoiceChip, 'East Coast'));
        await tester.pumpAndSettle();

        expect(find.text('Boston & New England Coast'), findsOneWidget);
        expect(find.text('Philadelphia Metro'), findsOneWidget);
        expect(find.text('San Francisco Bay Area'), findsNothing);
        expect(find.text('Chicago Metro'), findsNothing);

        await tester.tap(find.widgetWithText(ChoiceChip, 'West Coast'));
        await tester.pumpAndSettle();

        expect(find.text('San Francisco Bay Area'), findsOneWidget);
        expect(find.text('Seattle & Puget Sound'), findsOneWidget);
        expect(find.text('Portland & Oregon Coast'), findsOneWidget);
        expect(find.text('Boston & New England Coast'), findsNothing);
        expect(find.text('Denver & Boulder'), findsNothing);

        await tester.tap(find.widgetWithText(ChoiceChip, 'Midwest / Mountain'));
        await tester.pumpAndSettle();

        expect(find.text('Chicago Metro'), findsOneWidget);
        expect(find.text('Minneapolis & St. Paul'), findsOneWidget);
        expect(find.text('Denver & Boulder'), findsOneWidget);
        expect(find.text('San Francisco Bay Area'), findsNothing);

        await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
        await tester.pumpAndSettle();
        expect(find.text('Boston & New England Coast'), findsOneWidget);
        expect(find.text('San Francisco Bay Area'), findsOneWidget);
        expect(find.text('Chicago Metro'), findsOneWidget);
      },
    );

    testWidgets(
      'validates custom role intake bounds, URL rules, switch defaults (ds: false, pf: true, bg: true), badges, and callbacks',
      (tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = await _createInitializedController(
          urlAdapter: urlAdapter,
        );
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        String? openedRoleId;
        final copiedTexts = <String>[];
        final browserActions = FakeBrowserActions();

        await tester.pumpWidget(
          _wrapWithApp(
            SearchTab(
              controller: controller,
              onOpenRole: (roleId) => openedRoleId = roleId,
              browserActions: browserActions,
              copyToClipboard: (text) async => copiedTexts.add(text),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Add Custom Role'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Verify History switch defaults: ds: false, pf: true, bg: true.
        final subjectSwitch = tester.widget<SwitchListTile>(
          find.widgetWithText(
            SwitchListTile,
            'WWII / Medical / Maritime subject match',
          ),
        );
        final permanentSwitch = tester.widget<SwitchListTile>(
          find.widgetWithText(SwitchListTile, 'Permanent full-time role'),
        );
        final baGrowthSwitch = tester.widget<SwitchListTile>(
          find.widgetWithText(
            SwitchListTile,
            'BA growth path (no MA/MLIS gate)',
          ),
        );
        expect(subjectSwitch.value, isFalse);
        expect(permanentSwitch.value, isTrue);
        expect(baGrowthSwitch.value, isTrue);

        // Submit empty form -> required field errors.
        await tester.tap(find.text('Save Role'));
        await tester.pumpAndSettle();
        expect(find.text('Role title is required.'), findsOneWidget);
        expect(find.text('Employer is required.'), findsOneWidget);

        // Exceed length caps and pass javascript: URL.
        await tester.ensureVisible(find.text('Role Title *'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Role Title *'),
          'A' * 121,
        );
        await tester.ensureVisible(find.text('Employer / Organization *'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Employer / Organization *'),
          'B' * 81,
        );
        await tester.ensureVisible(find.text('Location'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Location'),
          'C' * 81,
        );
        await tester.ensureVisible(find.text('Estimated Salary (optional)'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Estimated Salary (optional)'),
          'S' * 41,
        );
        await tester.ensureVisible(find.text('Posting URL (optional)'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Posting URL (optional)'),
          'javascript:alert(1)',
        );
        await tester.ensureVisible(find.text('Duty Bullet 1'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Duty Bullet 1'),
          'D' * 181,
        );
        await tester.ensureVisible(find.text('Honest Tradeoff (optional)'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Honest Tradeoff (optional)'),
          'E' * 181,
        );

        await tester.tap(find.text('Save Role'));
        await tester.pumpAndSettle();

        expect(
          find.text('Role title must be 120 characters or fewer.'),
          findsOneWidget,
        );
        expect(
          find.text('Employer must be 80 characters or fewer.'),
          findsOneWidget,
        );
        expect(
          find.text('Location must be 80 characters or fewer.'),
          findsOneWidget,
        );
        expect(
          find.text('Estimated salary must be 40 characters or fewer.'),
          findsOneWidget,
        );
        expect(
          find.text('Posting URLs cannot contain parentheses.'),
          findsOneWidget,
        );
        expect(
          find.text('Duty bullet must be 180 characters or fewer.'),
          findsOneWidget,
        );
        expect(
          find.text('Tradeoff bullet must be 180 characters or fewer.'),
          findsOneWidget,
        );
        expect(controller.activeState.customRoles, isEmpty);

        // Verify non-parenthesized non-http URL also rejected.
        await tester.ensureVisible(find.text('Posting URL (optional)'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Posting URL (optional)'),
          'ftp://files.example.org/job',
        );
        await tester.tap(find.text('Save Role'));
        await tester.pumpAndSettle();
        expect(
          find.text('Enter a valid http:// or https:// URL.'),
          findsOneWidget,
        );

        // Enter valid role fields with default switches intact.
        await tester.ensureVisible(find.text('Role Title *'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Role Title *'),
          'Museum Educator',
        );
        await tester.ensureVisible(find.text('Employer / Organization *'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Employer / Organization *'),
          'Maritime Museum',
        );
        await tester.ensureVisible(find.text('Location'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Location'),
          'Boston, MA',
        );
        await tester.ensureVisible(find.text('Estimated Salary (optional)'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Estimated Salary (optional)'),
          r'$45k-$55k/yr',
        );
        await tester.ensureVisible(find.text('Posting URL (optional)'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Posting URL (optional)'),
          'https://example.org/careers/museum-educator',
        );
        await tester.ensureVisible(find.text('Duty Bullet 1'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Duty Bullet 1'),
          'Lead waterfront gallery tours and school programs.',
        );
        await tester.ensureVisible(find.text('Honest Tradeoff (optional)'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Honest Tradeoff (optional)'),
          'Weekend gallery coverage.',
        );

        await tester.tap(find.text('Save Role'));
        await tester.pumpAndSettle();

        expect(controller.activeState.customRoles, hasLength(1));
        final saved = controller.activeState.customRoles.first;
        expect(saved.title, 'Museum Educator');
        expect(saved.company, 'Maritime Museum');
        expect(saved.track, CareerTrackId.maritimeHeritage);
        expect(saved.isDirectSubjectMatch, isFalse);
        expect(saved.isPermanentFullTime, isTrue);
        expect(saved.hasBaGrowthPath, isTrue);
        expect(saved.salaryRange, r'$45k-$55k/yr');
        expect(
          saved.portals.first.url,
          'https://example.org/careers/museum-educator',
        );

        expect(find.text('Museum Educator - Maritime Museum'), findsOneWidget);
        expect(find.text('Permanent'), findsOneWidget);
        expect(find.text('BA Growth'), findsOneWidget);
        expect(find.text('WWII / Medical / Maritime'), findsNothing);

        // Open custom role in deck triggers callback and updates controller.
        await tester.tap(find.byTooltip('Open in deck'));
        await tester.pumpAndSettle();
        expect(openedRoleId, saved.id);
        expect(controller.allRoles[controller.currentDeckIndex].id, saved.id);

        // Share Bundle copies a #b= link.
        await tester.tap(find.text('Share Bundle'));
        await tester.pumpAndSettle();
        expect(copiedTexts, hasLength(1));
        expect(copiedTexts.first, contains('#b='));
      },
    );

    testWidgets(
      'guards external URL launches to valid http/https URLs and blocks unsafe schemes',
      (tester) async {
        final launched = <Uri>[];
        Future<bool> spyLauncher(Uri uri) async {
          launched.add(uri);
          return true;
        }

        // Direct guard checks.
        expect(
          await launchSafeExternalUrl(
            'javascript:alert(1)',
            launcher: spyLauncher,
          ),
          isFalse,
        );
        expect(
          await launchSafeExternalUrl(
            'data:text/html,<script>alert(1)</script>',
            launcher: spyLauncher,
          ),
          isFalse,
        );
        expect(
          await launchSafeExternalUrl(
            'ftp://example.org/listing',
            launcher: spyLauncher,
          ),
          isFalse,
        );
        expect(
          await launchSafeExternalUrl(
            'https://example.org/jobs(1)',
            launcher: spyLauncher,
          ),
          isFalse,
        );
        expect(launched, isEmpty);

        expect(
          await launchSafeExternalUrl(
            'https://jobhq.aam-us.org/',
            launcher: spyLauncher,
          ),
          isTrue,
        );
        expect(launched, hasLength(1));

        // Widget-level check: custom role with an injected unsafe URL cannot launch,
        // while a verified board launches normally.
        final badRole = const RoleEntry(
          id: 'custom-unsafe-portal',
          track: CareerTrackId.archivesDigitalHumanities,
          title: 'Archives Intern',
          company: 'Civic Archive',
          location: 'Chicago, IL',
          isDirectSubjectMatch: true,
          isPermanentFullTime: false,
          hasBaGrowthPath: false,
          portals: <RolePortal>[
            RolePortal(label: 'Bad Link', url: 'javascript:alert(1)'),
          ],
          axisPositions: <PreferenceAxis, double>{},
          statements: <StatementItem>[],
          isCustom: true,
        );
        final store = InMemoryStateStore(
          initialState: UserState(customRoles: <RoleEntry>[badRole]),
        );
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = await _createInitializedController(
          store: store,
          urlAdapter: urlAdapter,
        );
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await tester.pumpWidget(
          _wrapWithApp(
            SearchTab(controller: controller, launchExternalUrl: spyLauncher),
          ),
        );
        await tester.pumpAndSettle();

        // Verify custom badges for ds: true, pf: false, bg: false.
        expect(find.text('WWII / Medical / Maritime'), findsOneWidget);
        expect(find.text('Seasonal'), findsOneWidget);
        expect(find.text('MA Gate'), findsOneWidget);

        await tester.tap(find.byTooltip('Open posting'));
        await tester.pumpAndSettle();
        expect(launched, hasLength(1));

        await tester.ensureVisible(
          find.text('American Alliance of Museums (AAM) JobHQ'),
        );
        await tester.tap(find.text('American Alliance of Museums (AAM) JobHQ'));
        await tester.pumpAndSettle();
        expect(launched, hasLength(2));
        expect(launched.last.toString(), 'https://jobhq.aam-us.org/');
      },
    );

    testWidgets(
      'disables Add Custom Role while viewing a shared snapshot or when write-locked',
      (tester) async {
        // 1. Snapshot viewer read-only.
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = await _createInitializedController(
          urlAdapter: urlAdapter,
        );
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        final json = controller.encodeCurrentJson();
        controller.pasteJsonSnapshot(json);

        await tester.pumpWidget(
          _wrapWithApp(SearchTab(controller: controller)),
        );
        await tester.pumpAndSettle();

        final snapshotButton = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Add Custom Role'),
        );
        expect(snapshotButton.onPressed, isNull);

        // 2. Corrupt storage write-lock.
        final corruptUrl = InMemoryUrlFragmentAdapter();
        final corruptController = await _createInitializedController(
          store: InMemoryStateStore(
            loadOverride: const LoadCorrupt(rawJson: '{bad'),
          ),
          urlAdapter: corruptUrl,
        );
        addTearDown(() async {
          corruptController.dispose();
          await corruptUrl.dispose();
        });

        await tester.pumpWidget(
          _wrapWithApp(SearchTab(controller: corruptController)),
        );
        await tester.pumpAndSettle();

        final lockedButton = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Add Custom Role'),
        );
        expect(lockedButton.onPressed, isNull);
      },
    );

    testWidgets(
      'renders Open Action Plan button only when onOpenPlan is provided and invokes callback on tap',
      (tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = await _createInitializedController(
          urlAdapter: urlAdapter,
        );
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await tester.pumpWidget(
          _wrapWithApp(SearchTab(controller: controller)),
        );
        await tester.pumpAndSettle();
        expect(find.text('Open Action Plan'), findsNothing);

        var openPlanCalls = 0;
        await tester.pumpWidget(
          _wrapWithApp(
            SearchTab(
              controller: controller,
              onOpenPlan: () => openPlanCalls++,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final openPlanButton = find.text('Open Action Plan');
        expect(openPlanButton, findsOneWidget);
        await tester.ensureVisible(openPlanButton);
        await tester.tap(openPlanButton);
        await tester.pumpAndSettle();

        expect(openPlanCalls, 1);
      },
    );
  });
}
