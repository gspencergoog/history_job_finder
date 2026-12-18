import 'package:flutter_test/flutter_test.dart';
import 'package:history_job_finder/src/domain/models.dart';
import 'package:history_job_finder/src/domain/snapshot_codec.dart';
import 'package:history_job_finder/src/state/app_controller.dart';
import 'package:history_job_finder/src/storage/local_state_store.dart';
import 'package:history_job_finder/src/storage/url_fragment_adapter.dart';
import 'package:history_job_finder/src/ui/plan_tab.dart';
import 'package:history_job_finder/src/ui/theme.dart';
import 'package:history_job_finder/src/ui/ui_actions.dart';
import 'package:material_ui/material_ui.dart';

Future<AppController> _createController({
  UserState? initialState,
  StateLoadResult? loadOverride,
  String initialFragment = '',
}) async {
  final controller = AppController(
    store: InMemoryStateStore(
      initialState: initialState,
      loadOverride: loadOverride,
    ),
    urlFragmentAdapter: InMemoryUrlFragmentAdapter(initialFragment),
  );
  await controller.initialize();
  return controller;
}

Widget _wrap(
  AppController controller, {
  ClipboardWriter? copyToClipboard,
  ExternalUrlLauncher? launchExternalUrl,
}) {
  return MaterialApp(
    theme: buildHistoryJobFinderTheme(),
    home: Scaffold(
      body: PlanTab(
        controller: controller,
        copyToClipboard: copyToClipboard,
        launchExternalUrl: launchExternalUrl,
      ),
    ),
  );
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  testWidgets(
    'renders cleanly with zero overflow at 375x812 across All and sprint filters',
    (tester) async {
      _setViewport(tester, const Size(375, 812));
      final controller = await _createController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      expect(find.text('Completed 0 of 14 items'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      for (final phase in ActionPhase.values) {
        expect(find.widgetWithText(ChoiceChip, phase.label), findsOneWidget);
        expect(find.text(phase.window), findsWidgets);
      }

      // Expand an item with links and verify zero overflow on narrow mobile.
      final firstExpand = find.byKey(
        const ValueKey<String>('action-expand-w1-usajobs'),
      );
      await tester.ensureVisible(firstExpand);
      await tester.tap(firstExpand);
      await tester.pumpAndSettle();
      expect(find.text('USAJOBS'), findsOneWidget);

      // Switch across each sprint filter and expand a template card on Sprint 2.
      for (final phase in ActionPhase.values) {
        final chip = find.widgetWithText(ChoiceChip, phase.label);
        await tester.ensureVisible(chip);
        await tester.tap(chip);
        await tester.pumpAndSettle();

        final expectedItems = controller.catalog.actionPlanItems
            .where((item) => item.phase == phase)
            .toList();
        for (final item in expectedItems) {
          expect(find.text(item.title), findsOneWidget);
        }

        if (phase == ActionPhase.sprint2Resumes) {
          final templateExpand = find.byKey(
            const ValueKey<String>('action-expand-w2-res-archives'),
          );
          await tester.ensureVisible(templateExpand);
          await tester.tap(templateExpand);
          await tester.pumpAndSettle();
          expect(find.text('Copy Template'), findsOneWidget);
        }
      }

      // Switch back to All.
      final allChip = find.widgetWithText(ChoiceChip, 'All');
      await tester.ensureVisible(allChip);
      await tester.tap(allChip);
      await tester.pumpAndSettle();
      expect(find.text('Dec 18 to Jan 2'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'renders cleanly with zero overflow at 1280x800 across All and sprint filters',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      expect(find.text('Completed 0 of 14 items'), findsOneWidget);

      for (final phase in ActionPhase.values) {
        final chip = find.widgetWithText(ChoiceChip, phase.label);
        await tester.tap(chip);
        await tester.pumpAndSettle();

        final phaseItems = controller.catalog.actionPlanItems
            .where((item) => item.phase == phase)
            .toList();
        expect(find.text(phaseItems.first.title), findsOneWidget);
      }

      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'tristate parent checkbox cycles Unchecked -> Partial (via sub-step) -> Checked -> Unchecked',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      const parentCheckboxKey = ValueKey<String>('action-checkbox-w1-usajobs');
      const expandKey = ValueKey<String>('action-expand-w1-usajobs');
      const firstSubStepKey = ValueKey<String>('action-substep-w1-usajobs-1');

      // Initially unchecked (false).
      expect(
        tester.widget<Checkbox>(find.byKey(parentCheckboxKey)).value,
        isFalse,
      );
      expect(find.text('0/4'), findsOneWidget);

      // Expand and tap 1 sub-step -> parent transitions to Partial (null).
      await tester.tap(find.byKey(expandKey));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(firstSubStepKey));
      await tester.tap(find.byKey(firstSubStepKey));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Checkbox>(find.byKey(parentCheckboxKey)).value,
        isNull,
      );
      expect(find.text('1/4'), findsOneWidget);
      expect(find.text('Completed 0 of 14 items'), findsOneWidget);

      // Tap parent checkbox while Partial -> advances to Checked (true).
      await tester.ensureVisible(find.byKey(parentCheckboxKey));
      await tester.tap(find.byKey(parentCheckboxKey));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Checkbox>(find.byKey(parentCheckboxKey)).value,
        isTrue,
      );
      expect(find.text('4/4'), findsOneWidget);
      expect(find.text('Completed 1 of 14 items'), findsOneWidget);

      // Tap parent checkbox while Checked -> returns to Unchecked (false).
      await tester.tap(find.byKey(parentCheckboxKey));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Checkbox>(find.byKey(parentCheckboxKey)).value,
        isFalse,
      );
      expect(find.text('0/4'), findsOneWidget);
      expect(find.text('Completed 0 of 14 items'), findsOneWidget);
    },
  );

  testWidgets(
    'launches external portal link safely via injected launchExternalUrl',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      final launchedUris = <Uri>[];
      await tester.pumpWidget(
        _wrap(
          controller,
          launchExternalUrl: (uri) async {
            launchedUris.add(uri);
            return true;
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('action-expand-w1-usajobs')),
      );
      await tester.pumpAndSettle();

      final usajobsChip = find.widgetWithText(ActionChip, 'USAJOBS');
      await tester.ensureVisible(usajobsChip);
      await tester.tap(usajobsChip);
      await tester.pumpAndSettle();

      expect(launchedUris, <Uri>[Uri.parse('https://www.usajobs.gov/')]);
    },
  );

  testWidgets('copies template and shows SnackBar on clipboard success', (
    tester,
  ) async {
    _setViewport(tester, const Size(1280, 800));
    final controller = await _createController();
    addTearDown(controller.dispose);

    String? copiedText;
    await tester.pumpWidget(
      _wrap(
        controller,
        copyToClipboard: (text) async {
          copiedText = text;
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Sprint 2'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey<String>('action-expand-w2-res-archives')),
    );
    await tester.pumpAndSettle();

    final copyButton = find.text('Copy Template');
    await tester.ensureVisible(copyButton);
    await tester.tap(copyButton);
    await tester.pumpAndSettle();

    final expectedTemplate = controller.catalog.actionPlanItems
        .firstWhere((item) => item.id == 'w2-res-archives')
        .templates
        .first;
    expect(copiedText, expectedTemplate.body);
    expect(find.text('Copied ${expectedTemplate.title}'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets(
    'opens SelectableText manual copy dialog when copyToClipboard throws',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrap(
          controller,
          copyToClipboard: (_) async {
            throw StateError('Clipboard denied');
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'Sprint 2'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('action-expand-w2-res-archives')),
      );
      await tester.pumpAndSettle();

      final copyButton = find.text('Copy Template');
      await tester.ensureVisible(copyButton);
      await tester.tap(copyButton);
      await tester.pumpAndSettle();

      final expectedTemplate = controller.catalog.actionPlanItems
          .firstWhere((item) => item.id == 'w2-res-archives')
          .templates
          .first;
      expect(
        find.text('Copy ${expectedTemplate.title} Manually'),
        findsOneWidget,
      );
      final selectable = tester.widget<SelectableText>(
        find.byType(SelectableText),
      );
      expect(selectable.data, expectedTemplate.body);
      expect(find.text('Copied ${expectedTemplate.title}'), findsNothing);
    },
  );

  testWidgets(
    'persists per-card note without resetting cursor position while focused',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('action-expand-w1-usajobs')),
      );
      await tester.pumpAndSettle();

      final noteFinder = find.descendant(
        of: find.byKey(const ValueKey<String>('action-note-w1-usajobs')),
        matching: find.byType(TextField),
      );
      await tester.ensureVisible(noteFinder);
      await tester.tap(noteFinder);
      await tester.pumpAndSettle();

      final textField = tester.widget<TextField>(noteFinder);
      expect(textField.maxLength, kMaxActionNoteChars);

      // Enter initial note and verify controller persistence.
      await tester.enterText(noteFinder, 'Check postings weekly');
      await tester.pumpAndSettle();
      expect(controller.actionNoteFor('w1-usajobs'), 'Check postings weekly');

      // Edit mid-string with cursor at offset 14 (before " weekly") and confirm
      // cursor does not jump to the end after notifyListeners() rebuilds.
      const editedText = 'Check postings twice weekly';
      const expectedCursorOffset = 20;
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: editedText,
          selection: TextSelection.collapsed(offset: expectedCursorOffset),
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.actionNoteFor('w1-usajobs'), editedText);
      final fieldController = tester.widget<TextField>(noteFinder).controller!;
      expect(fieldController.selection.baseOffset, expectedCursorOffset);
      expect(fieldController.selection.extentOffset, expectedCursorOffset);
    },
  );

  testWidgets(
    'enforces read-only controls when viewing a snapshot while allowing expand and template copy',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      const codec = DefaultSnapshotCodec();
      final encoded = codec.encodeSnapshot(
        UserState(completedActionIds: const <String>{'w2-res-archives-1'}),
      );
      expect(encoded, isA<EncodeUrlOk>());
      final fragment = (encoded as EncodeUrlOk).hashFragment;

      final controller = await _createController(initialFragment: fragment);
      addTearDown(controller.dispose);
      expect(controller.isViewingSnapshot, isTrue);
      expect(controller.canEditActive, isFalse);

      String? copiedText;
      await tester.pumpWidget(
        _wrap(
          controller,
          copyToClipboard: (text) async {
            copiedText = text;
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'Sprint 2'));
      await tester.pumpAndSettle();

      // Parent checkbox is disabled while preserving partial snapshot state.
      final parentCheckbox = tester.widget<Checkbox>(
        find.byKey(const ValueKey<String>('action-checkbox-w2-res-archives')),
      );
      expect(parentCheckbox.value, isNull);
      expect(parentCheckbox.onChanged, isNull);

      // Card still expands in read-only mode.
      await tester.tap(
        find.byKey(const ValueKey<String>('action-expand-w2-res-archives')),
      );
      await tester.pumpAndSettle();

      // Sub-step checkbox is disabled and note field is read-only.
      final subStepTile = tester.widget<CheckboxListTile>(
        find.byKey(const ValueKey<String>('action-substep-w2-res-archives-1')),
      );
      expect(subStepTile.value, isTrue);
      expect(subStepTile.onChanged, isNull);

      final noteField = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey<String>('action-note-w2-res-archives')),
          matching: find.byType(TextField),
        ),
      );
      expect(noteField.readOnly, isTrue);

      // Template copy still works in read-only mode.
      final copyButton = find.text('Copy Template');
      await tester.ensureVisible(copyButton);
      await tester.tap(copyButton);
      await tester.pumpAndSettle();
      expect(copiedText, isNotNull);
    },
  );

  testWidgets(
    'enforces read-only controls during LoadCorrupt fault while allowing expand and template copy',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController(
        loadOverride: const LoadCorrupt(rawJson: '{corrupt-json'),
      );
      addTearDown(controller.dispose);
      expect(controller.storageHealth, StorageHealth.corruptBackupReady);
      expect(controller.canEditActive, isFalse);

      String? copiedText;
      await tester.pumpWidget(
        _wrap(
          controller,
          copyToClipboard: (text) async {
            copiedText = text;
          },
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'Sprint 2'));
      await tester.pumpAndSettle();

      final parentCheckbox = tester.widget<Checkbox>(
        find.byKey(const ValueKey<String>('action-checkbox-w2-res-archives')),
      );
      expect(parentCheckbox.onChanged, isNull);

      await tester.tap(
        find.byKey(const ValueKey<String>('action-expand-w2-res-archives')),
      );
      await tester.pumpAndSettle();

      final subStepTile = tester.widget<CheckboxListTile>(
        find.byKey(const ValueKey<String>('action-substep-w2-res-archives-1')),
      );
      expect(subStepTile.onChanged, isNull);

      final noteField = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey<String>('action-note-w2-res-archives')),
          matching: find.byType(TextField),
        ),
      );
      expect(noteField.readOnly, isTrue);

      final copyButton = find.text('Copy Template');
      await tester.ensureVisible(copyButton);
      await tester.tap(copyButton);
      await tester.pumpAndSettle();
      expect(copiedText, isNotNull);
    },
  );
}
