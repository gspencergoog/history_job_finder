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

    testWidgets(
      'navigates 4 tabs including Plan on 375x812 and 1280x800, persists checkoffs and notes, jumps from SearchTab, and enforces snapshot privacy/read-only',
      (tester) async {
        await setViewport(tester, const Size(375, 812));
        final store = InMemoryStateStore();
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final browserActions = FakeBrowserActions();
        final copiedTexts = <String>[];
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
            copyToClipboard: (text) async => copiedTexts.add(text),
          ),
        );
        await tester.pumpAndSettle();

        // Jump from SearchTab -> Open Action Plan -> PlanTab.
        await tester.tap(find.text('Search'));
        await tester.pumpAndSettle();
        final openPlanButton = find.text('Open Action Plan');
        await tester.scrollUntilVisible(
          openPlanButton,
          400,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(openPlanButton);
        await tester.pumpAndSettle();

        expect(find.textContaining('0 of 14'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Expand first Sprint 1 item, check a sub-step, then complete via parent checkbox.
        final firstItem = controller.catalog.actionPlanItems.first;
        final itemTitleFinder = find.text(firstItem.title);
        await tester.ensureVisible(itemTitleFinder);
        await tester.pumpAndSettle();
        await tester.tap(itemTitleFinder);
        await tester.pumpAndSettle();

        final firstSubStepFinder = find.text(firstItem.subSteps.first.label);
        await tester.ensureVisible(firstSubStepFinder);
        await tester.pumpAndSettle();
        await tester.tap(firstSubStepFinder);
        await tester.pumpAndSettle();
        expect(controller.completedSubStepCount(firstItem), 1);

        // Enter a local private note on the expanded item.
        final noteField = find.byType(TextField).first;
        await tester.ensureVisible(noteField);
        await tester.pumpAndSettle();
        await tester.enterText(noteField, 'Saved GS-1421 and GS-1016 alerts.');
        await tester.pumpAndSettle();
        expect(
          controller.actionNoteFor(firstItem.id),
          'Saved GS-1421 and GS-1016 alerts.',
        );

        // Complete all leaves of the first item and export #s= link.
        await controller.toggleActionItem(firstItem.id);
        await tester.pumpAndSettle();
        expect(controller.completedActionCount, 1);

        await tester.tap(find.byTooltip('Share / Export'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Copy Share Link'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        expect(copiedTexts, hasLength(1));
        final exportedUrl = copiedTexts.single;
        final hashIndex = exportedUrl.indexOf('#s=');
        expect(hashIndex, greaterThan(-1));
        final fragment = exportedUrl.substring(hashIndex);

        // Decoded #s= keeps "ac" checkoffs and excludes private "an" notes.
        const codec = DefaultSnapshotCodec();
        final decoded =
            (codec.decodeSnapshot(fragment) as DecodeOk<UserState>).value;
        expect(decoded.completedActionIds, containsAll(firstItem.leafIds));
        expect(decoded.actionNotes, isEmpty);

        // Re-initialize against the same store to confirm persistence at desktop 1280x800.
        await setViewport(tester, const Size(1280, 800));
        final reloadedUrlAdapter = InMemoryUrlFragmentAdapter(fragment);
        final reloadedController = AppController(
          store: store,
          urlFragmentAdapter: reloadedUrlAdapter,
        );
        await reloadedController.initialize();
        addTearDown(() async {
          reloadedController.dispose();
          await reloadedUrlAdapter.dispose();
        });

        expect(
          reloadedController.localState.completedActionIds,
          containsAll(firstItem.leafIds),
        );
        expect(
          reloadedController.localState.actionNotes[firstItem.id],
          'Saved GS-1421 and GS-1016 alerts.',
        );
        expect(reloadedController.isViewingSnapshot, isTrue);

        await tester.pumpWidget(
          HistoryJobFinderApp(
            key: const ValueKey<String>('reloaded-desktop-app'),
            controller: reloadedController,
            browserActions: browserActions,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(NavigationRail), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);

        await tester.tap(find.text('Plan'));
        await tester.pumpAndSettle();
        expect(find.textContaining('1 of 14'), findsOneWidget);
        // Checkboxes are disabled while viewing snapshot.
        final checkboxes = tester.widgetList<Checkbox>(find.byType(Checkbox));
        expect(checkboxes, isNotEmpty);
        expect(checkboxes.every((c) => c.onChanged == null), isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
