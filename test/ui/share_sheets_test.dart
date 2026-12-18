import 'package:flutter_test/flutter_test.dart';
import 'package:history_job_finder/src/domain/models.dart';
import 'package:history_job_finder/src/domain/snapshot_codec.dart';
import 'package:history_job_finder/src/state/app_controller.dart';
import 'package:history_job_finder/src/storage/browser_actions.dart';
import 'package:history_job_finder/src/storage/local_state_store.dart';
import 'package:history_job_finder/src/storage/url_fragment_adapter.dart';
import 'package:history_job_finder/src/ui/share_sheets.dart';
import 'package:history_job_finder/src/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

class _OverflowSnapshotCodec extends DefaultSnapshotCodec {
  const _OverflowSnapshotCodec();

  @override
  EncodeResult encodeSnapshot(
    UserState state, {
    bool includePersonalEdits = false,
  }) {
    return EncodeOverflowToJson(
      jsonFallback: encodeJson(
        state,
        includePersonalEdits: includePersonalEdits,
      ),
      encodedChars: 2450,
    );
  }
}

Future<AppController> _createController({
  InMemoryStateStore? store,
  InMemoryUrlFragmentAdapter? urlAdapter,
  SnapshotCodec codec = const DefaultSnapshotCodec(),
}) async {
  final controller = AppController(
    store: store ?? InMemoryStateStore(),
    urlFragmentAdapter: urlAdapter ?? InMemoryUrlFragmentAdapter(),
    codec: codec,
  );
  await controller.initialize();
  return controller;
}

Widget _wrapTestScaffold({required Widget body}) {
  return MaterialApp(
    theme: buildHistoryJobFinderTheme(),
    home: Scaffold(body: body),
  );
}

void main() {
  group('share_sheets', () {
    for (final viewport in const <Size>[Size(375, 812), Size(1280, 800)]) {
      testWidgets(
        'renders ShareSheet and banners without overflow at ${viewport.width.toInt()}x${viewport.height.toInt()}',
        (tester) async {
          tester.view.physicalSize = viewport;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          const badJson = '{corrupt';
          final store = InMemoryStateStore(
            loadOverride: const LoadCorrupt(rawJson: badJson),
          );
          final urlAdapter = InMemoryUrlFragmentAdapter();
          final controller = await _createController(
            store: store,
            urlAdapter: urlAdapter,
          );
          addTearDown(() async {
            controller.dispose();
            await urlAdapter.dispose();
          });

          final browserActions = FakeBrowserActions();
          final snapshotJson = controller.encodeCurrentJson();
          controller.pasteJsonSnapshot(snapshotJson);

          await tester.pumpWidget(
            _wrapTestScaffold(
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  StorageHealthBanner(
                    controller: controller,
                    browserActions: browserActions,
                  ),
                  SnapshotViewerBanner(controller: controller),
                  Builder(
                    builder: (context) => ElevatedButton(
                      onPressed: () => showShareSheet(
                        context,
                        controller: controller,
                        browserActions: browserActions,
                        copyToClipboard: (_) async {},
                      ),
                      child: const Text('Open Share'),
                    ),
                  ),
                ],
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('Open Share'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text('Share & Export Snapshot'), findsOneWidget);
        },
      );
    }

    testWidgets(
      'includePersonalEdits defaults to false (omitting rm, wn, and an while keeping ac) and includes all when opted in',
      (tester) async {
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = await _createController(urlAdapter: urlAdapter);
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await controller.setResumeEdit(
          'archival-research',
          'Custom archival resume bullet',
        );
        await controller.setWritingSampleNote(
          'Excerpt from wartime field medicine capstone pp. 12-16.',
        );
        await controller.toggleActionSubStep('w1-usajobs', 'w1-usajobs-1');
        await controller.setActionNote(
          'w1-usajobs',
          'Saved federal search filter note',
        );

        final copiedTexts = <String>[];
        final browserActions = FakeBrowserActions();

        await tester.pumpWidget(
          _wrapTestScaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showShareSheet(
                  context,
                  controller: controller,
                  browserActions: browserActions,
                  copyToClipboard: (text) async => copiedTexts.add(text),
                ),
                child: const Text('Share'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Share'));
        await tester.pumpAndSettle();

        final checkbox = tester.widget<CheckboxListTile>(
          find.widgetWithText(
            CheckboxListTile,
            'Include local resume, writing-sample, and action-plan notes',
          ),
        );
        expect(checkbox.value, isFalse);

        await tester.tap(find.text('Copy JSON'));
        await tester.pumpAndSettle();
        expect(copiedTexts, hasLength(1));
        expect(copiedTexts.first.contains('"ac"'), isTrue);
        expect(copiedTexts.first.contains('w1-usajobs-1'), isTrue);
        expect(copiedTexts.first.contains('"rm"'), isFalse);
        expect(copiedTexts.first.contains('"wn"'), isFalse);
        expect(copiedTexts.first.contains('"an"'), isFalse);

        await tester.tap(
          find.text(
            'Include local resume, writing-sample, and action-plan notes',
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Copy JSON'));
        await tester.pumpAndSettle();
        expect(copiedTexts, hasLength(2));
        expect(copiedTexts.last.contains('"ac"'), isTrue);
        expect(copiedTexts.last.contains('"rm"'), isTrue);
        expect(
          copiedTexts.last.contains('Custom archival resume bullet'),
          isTrue,
        );
        expect(copiedTexts.last.contains('"wn"'), isTrue);
        expect(
          copiedTexts.last.contains('wartime field medicine capstone'),
          isTrue,
        );
        expect(copiedTexts.last.contains('"an"'), isTrue);
        expect(
          copiedTexts.last.contains('Saved federal search filter note'),
          isTrue,
        );
      },
    );

    testWidgets(
      'shows SelectableText fallback when clipboard rejects and downloads history-job-explorer-backup.json with personal edits',
      (tester) async {
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = await _createController(urlAdapter: urlAdapter);
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await controller.setResumeEdit(
          'archival-research',
          'Local resume edit',
        );
        await controller.setWritingSampleNote('Draft writing sample outline');
        await controller.toggleActionSubStep('w1-usajobs', 'w1-usajobs-1');
        await controller.setActionNote(
          'w1-usajobs',
          'Local action-plan backup note',
        );
        final browserActions = FakeBrowserActions();

        await tester.pumpWidget(
          _wrapTestScaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showShareSheet(
                  context,
                  controller: controller,
                  browserActions: browserActions,
                  copyToClipboard: (_) =>
                      Future<void>.error(Exception('Clipboard blocked')),
                ),
                child: const Text('Share'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Share'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Copy Markdown Summary'));
        await tester.pumpAndSettle();

        expect(find.byType(SelectableText), findsOneWidget);
        expect(
          find.textContaining('# History Job Explorer Summary'),
          findsOneWidget,
        );
        await tester.tap(find.text('Close').last);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Download .json'));
        await tester.pumpAndSettle();

        expect(browserActions.downloads, hasLength(1));
        expect(
          browserActions.downloads.first.filename,
          'history-job-explorer-backup.json',
        );
        expect(
          browserActions.downloads.first.content.contains('Local resume edit'),
          isTrue,
        );
        expect(
          browserActions.downloads.first.content.contains(
            'Draft writing sample outline',
          ),
          isTrue,
        );
        expect(browserActions.downloads.first.content.contains('"ac"'), isTrue);
        expect(browserActions.downloads.first.content.contains('"an"'), isTrue);
        expect(
          browserActions.downloads.first.content.contains(
            'Local action-plan backup note',
          ),
          isTrue,
        );
      },
    );

    testWidgets(
      'shows EncodeOverflowToJson warning over 2,000 chars and exports #b= custom bundle',
      (tester) async {
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = await _createController(
          urlAdapter: urlAdapter,
          codec: const _OverflowSnapshotCodec(),
        );
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await controller.addCustomRole(
          title: 'Collections Assistant',
          company: 'Coastal Maritime Museum',
          location: 'Boston, MA',
          track: CareerTrackId.maritimeHeritage,
        );

        final copiedTexts = <String>[];
        final browserActions = FakeBrowserActions();

        await tester.pumpWidget(
          _wrapTestScaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showShareSheet(
                  context,
                  controller: controller,
                  browserActions: browserActions,
                  copyToClipboard: (text) async => copiedTexts.add(text),
                ),
                child: const Text('Share'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Share'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Copy Share Link'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Snapshot is 2450 chars (over 2,000-char URL limit). Use Copy JSON or Download .json instead.',
          ),
          findsOneWidget,
        );

        await tester.ensureVisible(
          find.text('Export Custom Role Bundle (#b=)'),
        );
        await tester.tap(find.text('Export Custom Role Bundle (#b=)'));
        await tester.pumpAndSettle();

        expect(copiedTexts, hasLength(1));
        expect(copiedTexts.first, contains('#b='));
      },
    );

    testWidgets(
      'PasteJsonDialog surfaces wrongDomain, invalidJson, and unsupportedVersion errors and opens SnapshotViewerBanner on valid fenced JSON',
      (tester) async {
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = await _createController(urlAdapter: urlAdapter);
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        final sharedState = UserState(
          reactions: const <String, RoleReaction>{
            'mystic-seaport-interpreter': RoleReaction(
              verdict: ReactionVerdict.wouldTry,
            ),
          },
        );
        final sharedJson = const DefaultSnapshotCodec().encodeJson(sharedState);

        await tester.pumpWidget(
          _wrapTestScaffold(
            body: Column(
              children: <Widget>[
                SnapshotViewerBanner(controller: controller),
                Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () =>
                        showPasteJsonDialog(context, controller: controller),
                    child: const Text('Paste JSON'),
                  ),
                ),
              ],
            ),
          ),
        );

        await tester.tap(find.text('Paste JSON'));
        await tester.pumpAndSettle();

        // 1. Untagged Physics v1 JSON -> wrongDomain error.
        await tester.enterText(
          find.byType(TextField),
          '{"sv":1,"rx":{},"ts":"2026-11-01T00:00:00Z"}',
        );
        await tester.tap(find.text('Inspect Snapshot'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Wrong app snapshot:'), findsOneWidget);
        expect(controller.isViewingSnapshot, isFalse);

        // 2. Invalid JSON -> invalidJson error.
        await tester.enterText(find.byType(TextField), '{not valid json');
        await tester.tap(find.text('Inspect Snapshot'));
        await tester.pumpAndSettle();

        expect(find.textContaining('Invalid JSON:'), findsOneWidget);
        expect(controller.isViewingSnapshot, isFalse);

        // 3. Future schema version -> unsupportedVersion error.
        await tester.enterText(
          find.byType(TextField),
          '{"sv":9,"dm":"history","rx":{}}',
        );
        await tester.tap(find.text('Inspect Snapshot'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Unsupported schema version:'),
          findsOneWidget,
        );
        expect(find.textContaining('v9'), findsOneWidget);

        // 4. Valid Markdown-fenced History JSON opens read-only viewer.
        await tester.enterText(
          find.byType(TextField),
          '```json\n$sharedJson\n```',
        );
        await tester.tap(find.text('Inspect Snapshot'));
        await tester.pumpAndSettle();

        expect(find.text('Inspect Snapshot'), findsNothing);
        expect(controller.isViewingSnapshot, isTrue);
        expect(controller.localState.reactions, isEmpty);
        expect(
          find.text('Viewing shared snapshot: your local state is untouched'),
          findsOneWidget,
        );

        // Dismiss leaves local state empty.
        await tester.tap(find.text('Dismiss'));
        await tester.pumpAndSettle();
        expect(controller.isViewingSnapshot, isFalse);
        expect(controller.localState.reactions, isEmpty);

        // Import commits snapshot into local state when unlocked.
        controller.pasteJsonSnapshot(sharedJson);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Import into This Browser'));
        await tester.pumpAndSettle();
        expect(controller.isViewingSnapshot, isFalse);
        expect(
          controller
              .localState
              .reactions['mystic-seaport-interpreter']
              ?.verdict,
          ReactionVerdict.wouldTry,
        );
      },
    );

    testWidgets(
      'SnapshotViewerBanner disables Import into This Browser when !controller.canMutateLocal',
      (tester) async {
        final store = InMemoryStateStore(
          loadOverride: const LoadCorrupt(rawJson: '{corrupt'),
        );
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = await _createController(
          store: store,
          urlAdapter: urlAdapter,
        );
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        expect(controller.canMutateLocal, isFalse);
        final sharedJson = const DefaultSnapshotCodec().encodeJson(
          UserState(
            reactions: const <String, RoleReaction>{
              'crmm-educator': RoleReaction(verdict: ReactionVerdict.wouldTry),
            },
          ),
        );
        controller.pasteJsonSnapshot(sharedJson);

        await tester.pumpWidget(
          _wrapTestScaffold(body: SnapshotViewerBanner(controller: controller)),
        );
        await tester.pumpAndSettle();

        final importButton = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Import into This Browser'),
        );
        expect(importButton.onPressed, isNull);
        expect(
          find.textContaining(
            'Import is disabled while local storage is write-locked',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'BundleImportDialog merges #b= roles when unlocked and warns + disables when write-locked',
      (tester) async {
        final bundle = const RoleBundle(
          bundleTitle: 'Spring Museum Batch',
          roles: <RoleEntry>[
            RoleEntry(
              id: 'custom-museum-batch-1',
              track: CareerTrackId.maritimeHeritage,
              title: 'Maritime Archivist Assistant',
              company: 'Harbor Heritage Museum',
              location: 'Boston, MA',
              isDirectSubjectMatch: true,
              isPermanentFullTime: true,
              hasBaGrowthPath: true,
              portals: <RolePortal>[],
              axisPositions: <PreferenceAxis, double>{},
              statements: <StatementItem>[],
              isCustom: true,
            ),
          ],
        );
        final encodedBundle = (const DefaultSnapshotCodec().encodeBundle(
          bundle,
        ) as EncodeUrlOk).hashFragment;

        // 1. Unlocked merge.
        final url1 = InMemoryUrlFragmentAdapter(encodedBundle);
        final c1 = await _createController(urlAdapter: url1);
        addTearDown(() async {
          c1.dispose();
          await url1.dispose();
        });

        await tester.pumpWidget(
          _wrapTestScaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () =>
                    showBundleImportDialog(context, controller: c1),
                child: const Text('Review Bundle'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Review Bundle'));
        await tester.pumpAndSettle();

        expect(find.text('Spring Museum Batch'), findsOneWidget);
        expect(
          find.text('1 role posting ready to merge into your custom roles.'),
          findsOneWidget,
        );

        await tester.tap(find.text('Import Postings'));
        await tester.pumpAndSettle();

        expect(c1.localState.customRoles, hasLength(1));
        expect(
          c1.localState.customRoles.first.title,
          'Maritime Archivist Assistant',
        );

        // 2. Write-locked bundle prompt.
        final url2 = InMemoryUrlFragmentAdapter(encodedBundle);
        final c2 = await _createController(
          store: InMemoryStateStore(
            loadOverride: const LoadCorrupt(rawJson: '{bad'),
          ),
          urlAdapter: url2,
        );
        addTearDown(() async {
          c2.dispose();
          await url2.dispose();
        });

        await tester.pumpWidget(
          _wrapTestScaffold(body: BundleImportDialog(controller: c2)),
        );
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Local storage is read-only until recovered'),
          findsOneWidget,
        );
        final disabledImport = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Import Postings'),
        );
        expect(disabledImport.onPressed, isNull);
      },
    );

    testWidgets(
      'StorageHealthBanner handles corruptBackupReady, unsupportedFutureVersion, and memoryFallback',
      (tester) async {
        // 1. corruptBackupReady
        final corruptStore = InMemoryStateStore(
          loadOverride: const LoadCorrupt(rawJson: '{bad'),
        );
        final url1 = InMemoryUrlFragmentAdapter();
        final c1 = await _createController(
          store: corruptStore,
          urlAdapter: url1,
        );
        addTearDown(() async {
          c1.dispose();
          await url1.dispose();
        });
        final actions1 = FakeBrowserActions();

        await tester.pumpWidget(
          _wrapTestScaffold(
            body: StorageHealthBanner(controller: c1, browserActions: actions1),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Download Backup'));
        await tester.pumpAndSettle();
        expect(
          actions1.downloads.single.filename,
          'history-job-explorer-backup.json',
        );
        expect(actions1.downloads.single.content, '{bad');

        await tester.tap(find.text('Reset Fresh'));
        await tester.pumpAndSettle();
        expect(c1.storageHealth, StorageHealth.normal);

        // 2. unsupportedFutureVersion
        final futureStore = InMemoryStateStore(
          loadOverride: const LoadUnsupportedVersion(
            foundVersion: 9,
            rawJson: '{"sv":9,"dm":"history"}',
          ),
        );
        final url2 = InMemoryUrlFragmentAdapter();
        final c2 = await _createController(
          store: futureStore,
          urlAdapter: url2,
        );
        addTearDown(() async {
          c2.dispose();
          await url2.dispose();
        });
        final actions2 = FakeBrowserActions();

        await tester.pumpWidget(
          _wrapTestScaffold(
            body: StorageHealthBanner(controller: c2, browserActions: actions2),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('v9'), findsOneWidget);
        await tester.tap(find.text('Reload Latest App'));
        await tester.pumpAndSettle();
        expect(actions2.reloadCount, 1);

        await tester.tap(find.text('Download Raw Backup'));
        await tester.pumpAndSettle();
        expect(actions2.downloads.single.content, '{"sv":9,"dm":"history"}');

        // 3. memoryFallback
        final memoryStore = InMemoryStateStore(
          loadOverride: const LoadUnavailable('Quota blocked'),
        );
        final url3 = InMemoryUrlFragmentAdapter();
        final c3 = await _createController(
          store: memoryStore,
          urlAdapter: url3,
        );
        addTearDown(() async {
          c3.dispose();
          await url3.dispose();
        });
        final actions3 = FakeBrowserActions();

        await tester.pumpWidget(
          _wrapTestScaffold(
            body: StorageHealthBanner(controller: c3, browserActions: actions3),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('in memory'), findsOneWidget);
        await tester.tap(find.text('Export .json Backup'));
        await tester.pumpAndSettle();
        expect(
          actions3.downloads.single.filename,
          'history-job-explorer-backup.json',
        );
      },
    );
  });
}
