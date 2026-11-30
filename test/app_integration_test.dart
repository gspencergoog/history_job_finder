import 'package:flutter_test/flutter_test.dart';
import 'package:history_job_finder/src/domain/history_seed_catalog.dart';
import 'package:history_job_finder/src/domain/models.dart';
import 'package:history_job_finder/src/domain/snapshot_codec.dart';
import 'package:history_job_finder/src/state/app_controller.dart';
import 'package:history_job_finder/src/storage/browser_actions.dart';
import 'package:history_job_finder/src/storage/local_state_store.dart';
import 'package:history_job_finder/src/storage/url_fragment_adapter.dart';
import 'package:history_job_finder/src/ui/app_shell.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> setViewport(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  group('HistoryJobFinderApp integration flows', () {
    testWidgets(
      'launches Role 1 on 375x812 mobile, rates 4 roles, shows Clear Pattern, and edits writing sample note',
      (tester) async {
        await setViewport(tester, const Size(375, 812));
        final store = InMemoryStateStore();
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final browserActions = FakeBrowserActions();
        final controller = AppController(
          store: store,
          urlFragmentAdapter: urlAdapter,
        );
        await controller.initialize();
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await tester.pumpWidget(
          HistoryJobFinderApp(
            controller: controller,
            browserActions: browserActions,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.byType(NavigationRail), findsNothing);
        expect(
          find.text('Historical Interpreter or Collections Assistant'),
          findsOneWidget,
        );

        for (var i = 0; i < 4; i++) {
          await controller.setVerdict(
            controller.allRoles[i].id,
            ReactionVerdict.wouldTry,
          );
        }
        await tester.pumpAndSettle();

        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Clear Pattern'), findsOneWidget);

        // Scroll to Writing-Sample Guide and edit the local notepad.
        final writingField = find.widgetWithText(
          TextField,
          'Writing-sample notes (local draft)',
        );
        await tester.scrollUntilVisible(
          writingField,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          writingField,
          'Use pages 8-12 of wartime field medicine capstone.',
        );
        await tester.pumpAndSettle();

        expect(
          controller.localState.writingSampleNote,
          'Use pages 8-12 of wartime field medicine capstone.',
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'uses NavigationRail at 1280x800 and supports Copy JSON -> Paste JSON snapshot round-trip',
      (tester) async {
        await setViewport(tester, const Size(1280, 800));
        final store = InMemoryStateStore(
          initialState: UserState(
            reactions: const <String, RoleReaction>{
              'mystic-seaport-interpreter': RoleReaction(
                verdict: ReactionVerdict.wouldTry,
              ),
            },
            writingSampleNote: 'Local private writing sample draft',
          ),
        );
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final browserActions = FakeBrowserActions();
        final controller = AppController(
          store: store,
          urlFragmentAdapter: urlAdapter,
        );
        await controller.initialize();
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        String? copiedJson;
        await tester.pumpWidget(
          HistoryJobFinderApp(
            controller: controller,
            browserActions: browserActions,
            copyToClipboard: (text) async => copiedJson = text,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NavigationRail), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);

        // Copy JSON via AppBar Share / Export action.
        await tester.tap(find.byTooltip('Share / Export'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Copy JSON'));
        await tester.pumpAndSettle();
        expect(copiedJson, isNotNull);
        expect(copiedJson, contains('"dm": "history"'));
        expect(copiedJson, contains('mystic-seaport-interpreter'));
        expect(copiedJson, isNot(contains('Local private writing sample')));

        // Close sheet and inspect copied JSON via Paste JSON dialog.
        Navigator.of(tester.element(find.byType(AppShell))).pop();
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Paste JSON'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).last, copiedJson!);
        await tester.tap(find.text('Inspect Snapshot'));
        await tester.pumpAndSettle();

        expect(controller.isViewingSnapshot, isTrue);
        expect(find.textContaining('Viewing shared snapshot'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'boots into #s= SnapshotViewerMode, preserves local writingSampleNote on import',
      (tester) async {
        await setViewport(tester, const Size(375, 812));
        const codec = DefaultSnapshotCodec();
        final shared = UserState(
          reactions: const <String, RoleReaction>{
            'kff-health-policy-ra': RoleReaction(
              verdict: ReactionVerdict.wouldTry,
            ),
          },
        );
        final hash = (codec.encodeSnapshot(shared) as EncodeUrlOk).hashFragment;

        final store = InMemoryStateStore(
          initialState: UserState(
            reactions: const <String, RoleReaction>{
              'crmm-educator': RoleReaction(verdict: ReactionVerdict.maybe),
            },
            writingSampleNote: 'Keep my local excerpt notes intact',
          ),
        );
        final urlAdapter = InMemoryUrlFragmentAdapter(hash);
        final browserActions = FakeBrowserActions();
        final controller = AppController(
          store: store,
          urlFragmentAdapter: urlAdapter,
        );
        await controller.initialize();
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await tester.pumpWidget(
          HistoryJobFinderApp(
            controller: controller,
            browserActions: browserActions,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Viewing shared snapshot'), findsOneWidget);
        expect(
          controller.localState.reactions['crmm-educator']?.verdict,
          ReactionVerdict.maybe,
        );
        expect(controller.localState.reactions['kff-health-policy-ra'], isNull);

        await tester.tap(find.text('Import into This Browser'));
        await tester.pumpAndSettle();

        expect(controller.isViewingSnapshot, isFalse);
        expect(
          controller.localState.reactions['kff-health-policy-ra']?.verdict,
          ReactionVerdict.wouldTry,
        );
        expect(
          controller.localState.writingSampleNote,
          'Keep my local excerpt notes intact',
        );
      },
    );

    testWidgets(
      'prompts on #b= bundle import and deduplicates repeated opens',
      (tester) async {
        await setViewport(tester, const Size(375, 812));
        const codec = DefaultSnapshotCodec();
        final bundle = RoleBundle(
          bundleTitle: 'New England Maritime Leads',
          roles: <RoleEntry>[
            RoleEntry(
              id: 'custom-uss-constitution-1',
              track: CareerTrackId.maritimeHeritage,
              title: 'Public Programs Educator',
              company: 'USS Constitution Museum',
              location: 'Boston, MA',
              isDirectSubjectMatch: true,
              isPermanentFullTime: true,
              hasBaGrowthPath: true,
              portals: const <RolePortal>[
                RolePortal(
                  label: 'Careers',
                  url: 'https://ussconstitutionmuseum.org/about-us/careers/',
                ),
              ],
              axisPositions: HistorySeedCatalog
                  .trackDefaults[CareerTrackId.maritimeHeritage]!,
              statements: const <StatementItem>[],
              isCustom: true,
            ),
          ],
        );
        final hash = (codec.encodeBundle(bundle) as EncodeUrlOk).hashFragment;

        final store = InMemoryStateStore();
        final urlAdapter = InMemoryUrlFragmentAdapter(hash);
        final browserActions = FakeBrowserActions();
        final controller = AppController(
          store: store,
          urlFragmentAdapter: urlAdapter,
        );
        await controller.initialize();
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await tester.pumpWidget(
          HistoryJobFinderApp(
            controller: controller,
            browserActions: browserActions,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('New England Maritime Leads'), findsOneWidget);
        await tester.tap(find.text('Import Postings'));
        await tester.pumpAndSettle();
        expect(controller.localState.customRoles.length, 1);

        urlAdapter.emitFragment(hash);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Import Postings'));
        await tester.pumpAndSettle();
        expect(controller.localState.customRoles.length, 1);
      },
    );

    testWidgets(
      'locks writes on LoadCorrupt and LoadUnsupportedVersion and recovers cleanly on Reset Fresh',
      (tester) async {
        await setViewport(tester, const Size(375, 812));
        const codec = DefaultSnapshotCodec();
        final shared = UserState(
          reactions: const <String, RoleReaction>{
            'crmm-educator': RoleReaction(verdict: ReactionVerdict.wouldTry),
          },
        );
        final hash = (codec.encodeSnapshot(shared) as EncodeUrlOk).hashFragment;

        final corruptStore = InMemoryStateStore(
          loadOverride: const LoadCorrupt(rawJson: '{bad'),
          allowBackupWrite: false,
        );
        final urlAdapter1 = InMemoryUrlFragmentAdapter(hash);
        final browserActions = FakeBrowserActions();
        final corruptController = AppController(
          store: corruptStore,
          urlFragmentAdapter: urlAdapter1,
        );
        await corruptController.initialize();
        addTearDown(() async {
          corruptController.dispose();
          await urlAdapter1.dispose();
        });

        await tester.pumpWidget(
          HistoryJobFinderApp(
            controller: corruptController,
            browserActions: browserActions,
          ),
        );
        await tester.pumpAndSettle();

        // Both recovery and snapshot banners render; Import button is disabled.
        expect(find.text('Download Backup'), findsOneWidget);
        expect(find.text('Reset Fresh'), findsOneWidget);
        final importButton = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Import into This Browser'),
        );
        expect(importButton.onPressed, isNull);

        // Recover via Reset Fresh.
        corruptStore.loadOverride = null;
        await tester.tap(find.text('Reset Fresh'));
        await tester.pumpAndSettle();
        expect(corruptController.storageHealth, StorageHealth.normal);
        expect(corruptController.canMutateLocal, isTrue);

        // Verify LoadUnsupportedVersion banner actions.
        final futureStore = InMemoryStateStore(
          loadOverride: const LoadUnsupportedVersion(
            foundVersion: 2,
            rawJson: '{"sv":2,"dm":"history","rx":{}}',
          ),
        );
        final urlAdapter2 = InMemoryUrlFragmentAdapter();
        final futureController = AppController(
          store: futureStore,
          urlFragmentAdapter: urlAdapter2,
        );
        await futureController.initialize();
        addTearDown(() async {
          futureController.dispose();
          await urlAdapter2.dispose();
        });

        await tester.pumpWidget(
          HistoryJobFinderApp(
            controller: futureController,
            browserActions: browserActions,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Reload Latest App'), findsOneWidget);
        expect(find.text('Download Raw Backup'), findsOneWidget);
        expect(futureController.canMutateLocal, isFalse);
      },
    );
  });
}
