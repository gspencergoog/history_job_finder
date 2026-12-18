import 'package:flutter_test/flutter_test.dart';
import 'package:history_job_finder/src/domain/models.dart';
import 'package:history_job_finder/src/state/app_controller.dart';
import 'package:history_job_finder/src/storage/local_state_store.dart';
import 'package:history_job_finder/src/storage/url_fragment_adapter.dart';
import 'package:history_job_finder/src/ui/taste_tab.dart';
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

Widget _wrap(AppController controller) {
  return MaterialApp(
    theme: buildHistoryJobFinderTheme(),
    home: Scaffold(body: TasteTab(controller: controller)),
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
  testWidgets('renders cleanly on mobile 375x812 with zero overflow', (
    tester,
  ) async {
    _setViewport(tester, const Size(375, 812));
    final controller = await _createController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(controller));
    await tester.pumpAndSettle();

    expect(find.text('0 of 24 rated'), findsOneWidget);
    expect(find.text('Role 1 of 24'), findsOneWidget);
    expect(find.text('Sample Role · Watch'), findsOneWidget);
    expect(
      find.text('Tap any bullet: + sounds good, - no thanks'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'renders facts box and Permanent/Seasonal & BA Growth/MA Gate badges cleanly on desktop 1280x800',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      // Role 1: Mystic Seaport Museum (direct subject, seasonal, MA/MLIS gate).
      expect(
        find.text('Historical Interpreter or Collections Assistant'),
        findsOneWidget,
      );
      expect(find.text('WWII / Medical / Maritime'), findsOneWidget);
      expect(find.text('Seasonal / Term'), findsOneWidget);
      expect(find.text('MA / MLIS Gate'), findsOneWidget);
      expect(find.text('Est. Base Pay'), findsOneWidget);
      expect(find.text(r'$38k-$48k/yr (est.)'), findsOneWidget);
      expect(find.text('On-site vessels & museum village'), findsOneWidget);
      expect(find.text('Seasonal or Wed-Sun shifts'), findsOneWidget);
      expect(find.text('Jan-Apr (Spring & Summer)'), findsOneWidget);
      expect(find.text('Public Interpretation'), findsOneWidget);
      expect(find.text('Typical Tuesday'), findsOneWidget);
      expect(find.text('Why You Fit'), findsOneWidget);
      expect(find.text('Honest Tradeoff'), findsOneWidget);

      // Move to Role 2: Columbia River Maritime Museum (permanent, BA growth).
      final nextButton = find.text('Next');
      await tester.ensureVisible(nextButton);
      await tester.tap(nextButton);
      await tester.pumpAndSettle();

      expect(
        find.text('Museum Educator or Visitor Experience Specialist'),
        findsOneWidget,
      );
      expect(find.text('WWII / Medical / Maritime'), findsOneWidget);
      expect(find.text('Permanent'), findsOneWidget);
      expect(find.text('BA Growth'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'tri-state statement chip cycling updates sentiment and Semantics labels',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      final role = controller.allRoles.first;
      final statement = role.statements.first;
      final chipFinder = find.text(statement.text);

      expect(
        find.bySemanticsLabel('${statement.text} (Neutral)'),
        findsOneWidget,
      );

      await tester.tap(chipFinder);
      await tester.pumpAndSettle();
      expect(
        controller.reactionFor(role.id).chips[statement.id],
        ChipSentiment.liked,
      );
      expect(
        find.bySemanticsLabel('${statement.text} (Sounds good)'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.add_circle_outline), findsOneWidget);

      await tester.tap(chipFinder);
      await tester.pumpAndSettle();
      expect(
        controller.reactionFor(role.id).chips[statement.id],
        ChipSentiment.disliked,
      );
      expect(
        find.bySemanticsLabel('${statement.text} (No thanks)'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.remove_circle_outline), findsOneWidget);

      await tester.tap(chipFinder);
      await tester.pumpAndSettle();
      expect(
        controller.reactionFor(role.id).chips.containsKey(statement.id),
        isFalse,
      );
      expect(
        find.bySemanticsLabel('${statement.text} (Neutral)'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Maybe and Hard no do not auto-advance and reveal all 9 RejectionReason chips',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      final firstRole = controller.allRoles.first;
      expect(find.text(RejectionReason.gradSchoolGate.label), findsNothing);

      final maybeButton = find.widgetWithText(OutlinedButton, 'Maybe');
      await tester.ensureVisible(maybeButton);
      await tester.tap(maybeButton);
      await tester.pumpAndSettle();

      expect(controller.currentDeckIndex, 0);
      expect(
        controller.reactionFor(firstRole.id).verdict,
        ReactionVerdict.maybe,
      );
      expect(find.text('Role 1 of 24'), findsOneWidget);
      expect(find.text('Why Maybe? (optional)'), findsOneWidget);

      for (final reason in RejectionReason.values) {
        expect(find.widgetWithText(FilterChip, reason.label), findsOneWidget);
      }

      final gradChip = find.widgetWithText(
        FilterChip,
        RejectionReason.gradSchoolGate.label,
      );
      await tester.ensureVisible(gradChip);
      await tester.tap(gradChip);
      await tester.pumpAndSettle();

      expect(
        controller.reactionFor(firstRole.id).reasons,
        contains(RejectionReason.gradSchoolGate),
      );

      final hardNoButton = find.widgetWithText(OutlinedButton, 'Hard no');
      await tester.ensureVisible(hardNoButton);
      await tester.tap(hardNoButton);
      await tester.pumpAndSettle();

      expect(controller.currentDeckIndex, 0);
      expect(
        controller.reactionFor(firstRole.id).verdict,
        ReactionVerdict.hardNo,
      );
      expect(find.text('Why Hard no? (optional)'), findsOneWidget);
    },
  );

  testWidgets(
    'Previous/Next/Undo navigation bar and Undo snackbar work as expected',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      final firstRole = controller.allRoles.first;
      final wouldTryButton = find.widgetWithText(OutlinedButton, 'Would try');
      await tester.ensureVisible(wouldTryButton);
      await tester.tap(wouldTryButton);
      await tester.pumpAndSettle();

      expect(
        controller.reactionFor(firstRole.id).verdict,
        ReactionVerdict.wouldTry,
      );
      expect(find.text('Undo'), findsOneWidget);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(
        controller.reactionFor(firstRole.id).verdict,
        ReactionVerdict.unrated,
      );

      // Rate again, dismiss the SnackBar, then verify inline Undo button.
      await tester.ensureVisible(wouldTryButton);
      await tester.tap(wouldTryButton);
      await tester.pumpAndSettle();
      expect(
        controller.reactionFor(firstRole.id).verdict,
        ReactionVerdict.wouldTry,
      );
      ScaffoldMessenger.of(tester.element(find.byType(TasteTab)))
          .hideCurrentSnackBar();
      await tester.pumpAndSettle();

      final barUndoButton = find.byTooltip('Undo last verdict');
      await tester.ensureVisible(barUndoButton);
      await tester.tap(barUndoButton);
      await tester.pumpAndSettle();
      expect(
        controller.reactionFor(firstRole.id).verdict,
        ReactionVerdict.unrated,
      );

      final nextButton = find.text('Next');
      await tester.ensureVisible(nextButton);
      await tester.tap(nextButton);
      await tester.pumpAndSettle();
      expect(controller.currentDeckIndex, 1);
      expect(find.text('Role 2 of 24'), findsOneWidget);

      final previousButton = find.text('Previous');
      await tester.ensureVisible(previousButton);
      await tester.tap(previousButton);
      await tester.pumpAndSettle();
      expect(controller.currentDeckIndex, 0);
      expect(find.text('Role 1 of 24'), findsOneWidget);
    },
  );

  testWidgets(
    'Track Explorer supports all 5 quick filters and jumps back to Deck on tap',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      final firstRole = controller.allRoles.first;
      await controller.setVerdict(firstRole.id, ReactionVerdict.wouldTry);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tracks'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(ChoiceChip, 'All'), findsOneWidget);
      expect(
        find.widgetWithText(ChoiceChip, 'WWII / Medical / Maritime'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(ChoiceChip, 'Permanent Year-Round'),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(ChoiceChip, 'No MA/MLIS Gate'),
        findsOneWidget,
      );
      expect(find.widgetWithText(ChoiceChip, 'Unrated'), findsOneWidget);

      // Direct subject filter hides non-direct-subject roles (e.g. Internet Archive).
      final nonDirectRole = controller.allRoles.firstWhere(
        (r) => !r.isDirectSubjectMatch,
      );
      await tester.tap(
        find.widgetWithText(ChoiceChip, 'WWII / Medical / Maritime'),
      );
      await tester.pumpAndSettle();
      expect(find.text(nonDirectRole.title), findsNothing);
      expect(find.text(firstRole.title), findsOneWidget);

      // Permanent Year-Round filter hides seasonal Role 1 and keeps permanent Role 2.
      final secondRole = controller.allRoles[1];
      await tester.tap(find.widgetWithText(ChoiceChip, 'Permanent Year-Round'));
      await tester.pumpAndSettle();
      expect(find.text(firstRole.title), findsNothing);
      expect(find.text(secondRole.title), findsOneWidget);

      // No MA/MLIS Gate filter hides MA-gated Role 1 and keeps BA-growth Role 2.
      await tester.tap(find.widgetWithText(ChoiceChip, 'No MA/MLIS Gate'));
      await tester.pumpAndSettle();
      expect(find.text(firstRole.title), findsNothing);
      expect(find.text(secondRole.title), findsOneWidget);

      // Unrated filter hides rated Role 1 and shows unrated Role 2.
      await tester.tap(find.widgetWithText(ChoiceChip, 'Unrated'));
      await tester.pumpAndSettle();
      expect(find.text(firstRole.title), findsNothing);
      expect(find.text(secondRole.title), findsOneWidget);

      // Tapping Role 2 jumps back to Deck at index 1.
      await tester.tap(find.text(secondRole.title));
      await tester.pumpAndSettle();
      expect(controller.currentDeckIndex, 1);
      expect(find.text('Role 2 of 24'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Track Explorer renders cleanly on mobile 375x812', (
    tester,
  ) async {
    _setViewport(tester, const Size(375, 812));
    final controller = await _createController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tracks'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ChoiceChip, 'All'), findsOneWidget);
    expect(
      find.widgetWithText(ChoiceChip, 'Permanent Year-Round'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'tap hint dismisses and mutating controls honor canEditActive in snapshot and write-locked states',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Dismiss hint'));
      await tester.pumpAndSettle();
      expect(
        find.text('Tap any bullet: + sounds good, - no thanks'),
        findsNothing,
      );

      // Enter snapshot viewer mode (read-only).
      final jsonPayload = controller.encodeCurrentJson();
      controller.pasteJsonSnapshot(jsonPayload);
      await tester.pumpAndSettle();

      final role = controller.allRoles.first;
      final statement = role.statements.first;
      await tester.tap(find.text(statement.text));
      await tester.pumpAndSettle();
      expect(controller.reactionFor(role.id).chips, isEmpty);

      final wouldTryButton = find.widgetWithText(OutlinedButton, 'Would try');
      await tester.ensureVisible(wouldTryButton);
      await tester.tap(wouldTryButton);
      await tester.pumpAndSettle();
      expect(controller.reactionFor(role.id).verdict, ReactionVerdict.unrated);

      // Verify write-locked corrupt storage also disables mutating controls.
      final lockedController = await _createController(
        loadOverride: const LoadCorrupt(rawJson: '{corrupt'),
      );
      addTearDown(lockedController.dispose);
      expect(lockedController.canEditActive, isFalse);

      await tester.pumpWidget(_wrap(lockedController));
      await tester.pumpAndSettle();

      final lockedStatement = find.text(statement.text);
      await tester.ensureVisible(lockedStatement);
      await tester.tap(lockedStatement);
      await tester.pumpAndSettle();
      expect(lockedController.reactionFor(role.id).chips, isEmpty);

      final lockedNoteField = find.byType(TextField);
      expect(tester.widget<TextField>(lockedNoteField).readOnly, isTrue);
    },
  );

  testWidgets(
    'Open Now filter shows verified open 2027 listings and opens Apply Deadline card',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tracks'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'Open Now'));
      await tester.pumpAndSettle();

      expect(find.text('Open Now · Apply'), findsNWidgets(8));
      expect(find.text('Sample Role · Watch'), findsNothing);
      final locListing = find.text(
        '2027 Junior Fellows Program (Onsite DC & Remote)',
      );
      expect(locListing, findsOneWidget);

      await tester.ensureVisible(locListing);
      await tester.tap(locListing);
      await tester.pumpAndSettle();

      expect(find.text('Open Now · Apply'), findsOneWidget);
      expect(find.text('Apply Deadline'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
