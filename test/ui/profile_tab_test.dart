import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:history_job_finder/src/domain/models.dart';
import 'package:history_job_finder/src/state/app_controller.dart';
import 'package:history_job_finder/src/storage/local_state_store.dart';
import 'package:history_job_finder/src/storage/url_fragment_adapter.dart';
import 'package:history_job_finder/src/ui/profile_tab.dart';
import 'package:history_job_finder/src/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

Future<AppController> _createController({
  UserState? initialState,
  StateLoadResult? loadOverride,
}) async {
  final controller = AppController(
    store: InMemoryStateStore(
      initialState: initialState,
      loadOverride: loadOverride,
    ),
    urlFragmentAdapter: InMemoryUrlFragmentAdapter(),
  );
  await controller.initialize();
  return controller;
}

Widget _wrap(
  AppController controller, {
  VoidCallback? onOpenShare,
  VoidCallback? onOpenPasteJson,
}) {
  return MaterialApp(
    theme: buildHistoryJobFinderTheme(),
    home: Scaffold(
      body: ProfileTab(
        controller: controller,
        onOpenShare: onOpenShare ?? () {},
        onOpenPasteJson: onOpenPasteJson ?? () {},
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
    'renders all 5 sections cleanly on mobile 375x812 with zero overflow',
    (tester) async {
      _setViewport(tester, const Size(375, 812));
      final controller = await _createController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      expect(find.text('Early Signal · Rate 4 more'), findsOneWidget);
      expect(find.text('Top Track Rankings'), findsOneWidget);
      expect(find.text('Five-Axis Preference Decoder'), findsOneWidget);
      expect(find.text('Guardrails & Dealbreakers'), findsOneWidget);
      expect(find.text('Resume Bullet Translator'), findsOneWidget);
      expect(find.text('Writing-Sample Guide'), findsOneWidget);
      expect(find.text('0/1500'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('renders all five History preference axes on desktop 1280x800', (
    tester,
  ) async {
    _setViewport(tester, const Size(1280, 800));
    final controller = await _createController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(controller));
    await tester.pumpAndSettle();

    for (final axis in PreferenceAxis.values) {
      expect(find.text(axis.title), findsOneWidget);
      expect(find.text(axis.lowPoleLabel), findsOneWidget);
      expect(find.text(axis.highPoleLabel), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'transitions to Clear Pattern after 4 ratings and renders Guardrails card',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      final roles = controller.allRoles;
      await controller.setVerdict(roles[0].id, ReactionVerdict.wouldTry);
      await controller.setVerdict(roles[1].id, ReactionVerdict.hardNo);
      await controller.toggleReason(
        roles[1].id,
        RejectionReason.militaryAdjacent,
      );
      await controller.setVerdict(roles[2].id, ReactionVerdict.maybe);
      await controller.toggleReason(
        roles[2].id,
        RejectionReason.weekendOrTravel,
      );
      await controller.setVerdict(roles[3].id, ReactionVerdict.wouldTry);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      expect(find.text('Clear Pattern'), findsOneWidget);
      expect(find.text(RejectionReason.militaryAdjacent.label), findsOneWidget);
      expect(
        find.text('${roles[1].title} (${roles[1].company})'),
        findsOneWidget,
      );
      expect(find.text(RejectionReason.weekendOrTravel.label), findsOneWidget);
      expect(
        find.text('${roles[2].title} (${roles[2].company})'),
        findsOneWidget,
      );
    },
  );

  testWidgets('invokes onOpenShare and onOpenPasteJson callbacks', (
    tester,
  ) async {
    _setViewport(tester, const Size(1280, 800));
    final controller = await _createController();
    addTearDown(controller.dispose);

    var shareTapped = 0;
    var pasteTapped = 0;

    await tester.pumpWidget(
      _wrap(
        controller,
        onOpenShare: () => shareTapped++,
        onOpenPasteJson: () => pasteTapped++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Share / Export'));
    await tester.tap(find.text('Paste JSON'));
    await tester.pumpAndSettle();

    expect(shareTapped, 1);
    expect(pasteTapped, 1);
  });

  testWidgets(
    'supports resume bullet editing, Reset Default, clipboard copy, and alumni prompts',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      String? copiedText;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              final args = call.arguments as Map<dynamic, dynamic>;
              copiedText = args['text'] as String?;
            }
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      final firstTemplate = controller.catalog.resumeTemplates.first;
      final bulletField = find.widgetWithText(
        TextField,
        'Editable resume bullet',
      );
      await tester.ensureVisible(bulletField);
      await tester.enterText(
        bulletField,
        'Cataloged 50 archival medical logs under Chicago citation standards.',
      );
      await tester.pumpAndSettle();

      expect(
        controller.resumeTextFor(firstTemplate),
        'Cataloged 50 archival medical logs under Chicago citation standards.',
      );

      final copyButton = find.text('Copy Bullet');
      await tester.ensureVisible(copyButton);
      await tester.tap(copyButton);
      await tester.pumpAndSettle();
      expect(
        copiedText,
        'Cataloged 50 archival medical logs under Chicago citation standards.',
      );

      final resetButton = find.text('Reset Default');
      await tester.ensureVisible(resetButton);
      await tester.tap(resetButton);
      await tester.pumpAndSettle();
      expect(
        controller.resumeTextFor(firstTemplate),
        firstTemplate.defaultBullet,
      );
      expect(find.text('Reset Default'), findsNothing);

      for (final prompt in controller.catalog.alumniChatPrompts) {
        expect(find.text(prompt), findsOneWidget);
      }
    },
  );

  testWidgets(
    'renders Writing-Sample Guide checklist, edits note with live N/1500 counter, and enforces 1500-char limit',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      for (final item in controller.catalog.writingSampleGuideItems) {
        expect(find.text(item.title), findsOneWidget);
        expect(find.text(item.detail), findsOneWidget);
      }
      expect(find.text('0/1500'), findsOneWidget);

      final noteField = find.widgetWithText(
        TextField,
        'Writing-sample notes (local draft)',
      );
      await tester.ensureVisible(noteField);

      const sampleDraft =
          'Context header: 4-page excerpt from wartime field medicine capstone.';
      await tester.enterText(noteField, sampleDraft);
      await tester.pumpAndSettle();

      expect(controller.activeState.writingSampleNote, sampleDraft);
      expect(find.text('${sampleDraft.length}/1500'), findsOneWidget);

      // Exceeding 1,500 chars is clamped cleanly to 1500/1500.
      final oversized = 'a' * (kMaxWritingSampleChars + 120);
      await tester.enterText(noteField, oversized);
      await tester.pumpAndSettle();

      expect(
        controller.activeState.writingSampleNote.length,
        kMaxWritingSampleChars,
      );
      expect(find.text('1500/1500'), findsOneWidget);

      // Clear Notes resets local draft to 0/1500.
      final clearButton = find.text('Clear Notes');
      await tester.ensureVisible(clearButton);
      await tester.tap(clearButton);
      await tester.pumpAndSettle();
      expect(controller.activeState.writingSampleNote, isEmpty);
      expect(find.text('0/1500'), findsOneWidget);
    },
  );

  testWidgets(
    'honors canEditActive on resume and writing-sample fields in write-locked storage',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController(
        loadOverride: const LoadUnsupportedVersion(
          foundVersion: 2,
          rawJson: '{"sv":2,"dm":"history","rx":{}}',
        ),
      );
      addTearDown(controller.dispose);
      expect(controller.canEditActive, isFalse);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      final bulletField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Editable resume bullet'),
      );
      final writingField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Writing-sample notes (local draft)'),
      );
      expect(bulletField.readOnly, isTrue);
      expect(writingField.readOnly, isTrue);
    },
  );

  testWidgets('falls back to SelectableText dialog when clipboard throws', (
    tester,
  ) async {
    _setViewport(tester, const Size(1280, 800));
    final controller = await _createController();
    addTearDown(controller.dispose);

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            throw PlatformException(code: 'CLIPBOARD_DENIED');
          }
          return null;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await tester.pumpWidget(_wrap(controller));
    await tester.pumpAndSettle();

    final copyButton = find.text('Copy Bullet');
    await tester.ensureVisible(copyButton);
    await tester.tap(copyButton);
    await tester.pumpAndSettle();

    expect(find.text('Copy Resume Bullet'), findsOneWidget);
    expect(find.byType(SelectableText), findsOneWidget);
  });
}
