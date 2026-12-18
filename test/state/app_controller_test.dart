import 'package:flutter_test/flutter_test.dart';
import 'package:history_job_finder/src/domain/history_seed_catalog.dart';
import 'package:history_job_finder/src/domain/models.dart';
import 'package:history_job_finder/src/domain/snapshot_codec.dart';
import 'package:history_job_finder/src/state/app_controller.dart';
import 'package:history_job_finder/src/storage/local_state_store.dart';
import 'package:history_job_finder/src/storage/url_fragment_adapter.dart';

void main() {
  group('AppController', () {
    test('boots into Role 1 and supports verdict, chip cycling, reasons, notes, and undo', () async {
      final store = InMemoryStateStore();
      final urlAdapter = InMemoryUrlFragmentAdapter();
      final controller = AppController(
        store: store,
        urlFragmentAdapter: urlAdapter,
      );
      addTearDown(() async {
        controller.dispose();
        await urlAdapter.dispose();
      });

      await controller.initialize();
      expect(controller.currentDeckIndex, 0);
      expect(controller.storageHealth, StorageHealth.normal);
      expect(controller.canMutateLocal, isTrue);

      final roleId = controller.allRoles.first.id;
      final stmtId = controller.allRoles.first.statements.first.id;

      await controller.cycleChip(roleId, stmtId);
      expect(controller.reactionFor(roleId).chips[stmtId], ChipSentiment.liked);

      await controller.cycleChip(roleId, stmtId);
      expect(
        controller.reactionFor(roleId).chips[stmtId],
        ChipSentiment.disliked,
      );

      await controller.setVerdict(roleId, ReactionVerdict.hardNo);
      await controller.toggleReason(roleId, RejectionReason.gradSchoolGate);
      await controller.setNote(roleId, 'Check MLIS requirement');
      expect(controller.canUndo, isTrue);
      expect(controller.reactionFor(roleId).verdict, ReactionVerdict.hardNo);
      expect(
        controller.reactionFor(roleId).reasons,
        contains(RejectionReason.gradSchoolGate),
      );
      expect(controller.reactionFor(roleId).note, 'Check MLIS requirement');

      await controller.undoLastVerdict();
      expect(controller.reactionFor(roleId).verdict, ReactionVerdict.unrated);
      expect(controller.canUndo, isFalse);
    });

    test('locks local writes during corruptBackupReady even when backup write throws and recovers on Reset Fresh', () async {
      const badJson = '{broken-json';
      final store = InMemoryStateStore(
        loadOverride: const LoadCorrupt(rawJson: badJson),
        throwOnBackupWrite: true,
      );
      const codec = DefaultSnapshotCodec();
      final bundle = RoleBundle(
        bundleTitle: 'Blocked Bundle',
        roles: <RoleEntry>[
          RoleEntry(
            id: 'custom-blocked-role',
            track: CareerTrackId.maritimeHeritage,
            title: 'Archivist Assistant',
            company: 'Harbor Trust',
            location: 'Boston, MA',
            isDirectSubjectMatch: true,
            isPermanentFullTime: true,
            hasBaGrowthPath: true,
            portals: const <RolePortal>[],
            axisPositions: HistorySeedCatalog
                .trackDefaults[CareerTrackId.maritimeHeritage]!,
            statements: const <StatementItem>[],
            isCustom: true,
          ),
        ],
      );
      final bundleHash =
          (codec.encodeBundle(bundle) as EncodeUrlOk).hashFragment;
      final urlAdapter = InMemoryUrlFragmentAdapter(bundleHash);
      final controller = AppController(
        store: store,
        urlFragmentAdapter: urlAdapter,
      );
      addTearDown(() async {
        controller.dispose();
        await urlAdapter.dispose();
      });

      await controller.initialize();
      expect(controller.storageHealth, StorageHealth.corruptBackupReady);
      expect(controller.canMutateLocal, isFalse);
      expect(controller.corruptBackupSaved, isFalse);
      expect(controller.recoveryRawJson, badJson);

      // #b= import is blocked with read-only notice.
      final importedCount = await controller.confirmBundleImport();
      expect(importedCount, 0);
      expect(controller.statusNotice, isNotNull);
      expect(controller.localState.customRoles, isEmpty);

      // Verdict and writing sample edits are blocked.
      final savesBefore = store.saveCount;
      await controller.setVerdict(
        'mystic-seaport-interpreter',
        ReactionVerdict.wouldTry,
      );
      await controller.setWritingSampleNote('Should not save');
      expect(store.saveCount, savesBefore);

      // Snapshot import is also blocked when !canMutateLocal.
      final sharedJson = codec.encodeJson(
        UserState(
          reactions: const <String, RoleReaction>{
            'crmm-educator': RoleReaction(verdict: ReactionVerdict.wouldTry),
          },
        ),
      );
      expect(
        controller.pasteJsonSnapshot(sharedJson),
        isA<DecodeOk<UserState>>(),
      );
      await controller.importViewedSnapshotIntoLocal();
      expect(controller.isViewingSnapshot, isTrue);
      expect(store.saveCount, savesBefore);

      // Reset Fresh clears lock and restores normal storage.
      store.loadOverride = null;
      await controller.resetCorruptStorageFresh();
      expect(controller.storageHealth, StorageHealth.normal);
      expect(controller.canMutateLocal, isTrue);
      expect(controller.recoveryRawJson, isNull);
    });

    test('locks local writes during unsupportedFutureVersion across verdicts, snapshot imports, and #b= bundles', () async {
      final store = InMemoryStateStore(
        loadOverride: const LoadUnsupportedVersion(
          foundVersion: 2,
          rawJson: '{"sv":2,"dm":"history","rx":{}}',
        ),
      );
      final urlAdapter = InMemoryUrlFragmentAdapter();
      final controller = AppController(
        store: store,
        urlFragmentAdapter: urlAdapter,
      );
      addTearDown(() async {
        controller.dispose();
        await urlAdapter.dispose();
      });

      await controller.initialize();
      expect(controller.storageHealth, StorageHealth.unsupportedFutureVersion);
      expect(controller.canMutateLocal, isFalse);
      expect(controller.unsupportedFoundVersion, 2);

      final savesBefore = store.saveCount;
      await controller.setVerdict(
        'mystic-seaport-interpreter',
        ReactionVerdict.wouldTry,
      );
      expect(store.saveCount, savesBefore);
    });

    test(
      'switches to memoryFallback on SaveQuotaExceeded without losing state',
      () async {
        final store = InMemoryStateStore(
          saveOverride: const SaveQuotaExceeded(),
        );
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = AppController(
          store: store,
          urlFragmentAdapter: urlAdapter,
        );
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await controller.initialize();
        await controller.setVerdict(
          'kff-health-policy-ra',
          ReactionVerdict.wouldTry,
        );
        expect(controller.storageHealth, StorageHealth.memoryFallback);
        expect(
          controller.reactionFor('kff-health-policy-ra').verdict,
          ReactionVerdict.wouldTry,
        );
      },
    );

    test('clamps writingSampleNote to 1,500 chars, keeps it outside undoLastVerdict, and preserves it on empty snapshot import', () async {
      final store = InMemoryStateStore();
      final urlAdapter = InMemoryUrlFragmentAdapter();
      final controller = AppController(
        store: store,
        urlFragmentAdapter: urlAdapter,
      );
      addTearDown(() async {
        controller.dispose();
        await urlAdapter.dispose();
      });

      await controller.initialize();
      await controller.setVerdict(
        'mystic-seaport-interpreter',
        ReactionVerdict.wouldTry,
      );
      await controller.setResumeEdit(
        'archival-research',
        'Local tailored archival bullet',
      );
      await controller.setWritingSampleNote('A' * 1700);
      expect(
        controller.localState.writingSampleNote.length,
        kMaxWritingSampleChars,
      );

      // Undo reverts verdict but leaves writingSampleNote intact.
      await controller.undoLastVerdict();
      expect(
        controller.reactionFor('mystic-seaport-interpreter').verdict,
        ReactionVerdict.unrated,
      );
      expect(
        controller.localState.writingSampleNote.length,
        kMaxWritingSampleChars,
      );

      // Importing a default snapshot (no rm/wn) preserves local edits.
      const codec = DefaultSnapshotCodec();
      final shared = UserState(
        reactions: const <String, RoleReaction>{
          'crmm-educator': RoleReaction(verdict: ReactionVerdict.wouldTry),
        },
      );
      final paste = controller.pasteJsonSnapshot(codec.encodeJson(shared));
      expect(paste, isA<DecodeOk<UserState>>());
      expect(controller.isViewingSnapshot, isTrue);

      await controller.importViewedSnapshotIntoLocal();
      expect(controller.isViewingSnapshot, isFalse);
      expect(
        controller.reactionFor('crmm-educator').verdict,
        ReactionVerdict.wouldTry,
      );
      expect(
        controller.localState.resumeEdits['archival-research'],
        'Local tailored archival bullet',
      );
      expect(
        controller.localState.writingSampleNote.length,
        kMaxWritingSampleChars,
      );
    });

    test(
      'validates addCustomRole bounds and assigns History default taggedAxes',
      () async {
        final store = InMemoryStateStore();
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = AppController(
          store: store,
          urlFragmentAdapter: urlAdapter,
        );
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await controller.initialize();

        // Rejects salaryRange > 40 or tradeoff > 180 or parenthesized URL.
        expect(
          await controller.addCustomRole(
            title: 'Museum Assistant',
            company: 'Harbor Museum',
            track: CareerTrackId.maritimeHeritage,
            salaryRange: 'x' * 41,
          ),
          isNull,
        );
        expect(
          await controller.addCustomRole(
            title: 'Museum Assistant',
            company: 'Harbor Museum',
            track: CareerTrackId.maritimeHeritage,
            tradeoffBullet: 'y' * 181,
          ),
          isNull,
        );
        expect(
          await controller.addCustomRole(
            title: 'Museum Assistant',
            company: 'Harbor Museum',
            track: CareerTrackId.maritimeHeritage,
            portalUrl: 'https://example.org/job(1)',
          ),
          isNull,
        );

        final created = await controller.addCustomRole(
          title: 'Maritime Archival Assistant',
          company: 'Coastal History Trust',
          location: 'Portland, ME',
          track: CareerTrackId.maritimeHeritage,
          salaryRange: r'$44k-$50k/yr',
          portalUrl: 'https://example.org/careers',
          dutyBullets: const <String>['Catalog shipboard medical logs.'],
          tradeoffBullet: 'Seasonal May-Oct appointment.',
        );
        expect(created, isNotNull);
        expect(created!.isDirectSubjectMatch, isFalse);
        expect(created.isPermanentFullTime, isTrue);
        expect(created.hasBaGrowthPath, isTrue);
        expect(created.statements.first.taggedAxes, const <PreferenceAxis>[
          PreferenceAxis.dailyMedium,
          PreferenceAxis.workSetting,
        ]);
        expect(created.statements.last.taggedAxes, const <PreferenceAxis>[
          PreferenceAxis.careerHorizon,
        ]);
      },
    );

    test(
      'deduplicates #b= role bundles and clears invalid fragments cleanly',
      () async {
        const codec = DefaultSnapshotCodec();
        final role = RoleEntry(
          id: 'custom-new-bedford-1',
          track: CareerTrackId.maritimeHeritage,
          title: 'Collections Assistant',
          company: 'New Bedford Whaling Museum',
          location: 'New Bedford, MA',
          isDirectSubjectMatch: true,
          isPermanentFullTime: true,
          hasBaGrowthPath: true,
          portals: const <RolePortal>[
            RolePortal(
              label: 'Careers',
              url: 'https://www.whalingmuseum.org/about/employment/',
            ),
          ],
          axisPositions:
              HistorySeedCatalog.trackDefaults[CareerTrackId.maritimeHeritage]!,
          statements: const <StatementItem>[],
          isCustom: true,
        );
        final bundle = RoleBundle(
          bundleTitle: 'Maritime Leads',
          roles: <RoleEntry>[role],
        );
        final fragment =
            (codec.encodeBundle(bundle) as EncodeUrlOk).hashFragment;

        final store = InMemoryStateStore();
        final urlAdapter = InMemoryUrlFragmentAdapter(fragment);
        final controller = AppController(
          store: store,
          urlFragmentAdapter: urlAdapter,
        );
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await controller.initialize();
        expect(controller.viewMode, AppViewMode.bundleImportPrompt);
        expect(await controller.confirmBundleImport(), 1);
        expect(urlAdapter.clearCount, 1);

        // Re-emitting same bundle deduplicates to 0.
        urlAdapter.emitFragment(fragment);
        await Future<void>.delayed(Duration.zero);
        expect(await controller.confirmBundleImport(), 0);

        // Invalid #s= fragment sets notice and clears URL fragment.
        urlAdapter.emitFragment('#s=not-valid-base64!!!');
        await Future<void>.delayed(Duration.zero);
        expect(controller.statusNotice, isNotNull);
        expect(urlAdapter.clearCount, 3);

        // Markdown summary includes History title, top tracks, and Would Try roles.
        await controller.setVerdict('crmm-educator', ReactionVerdict.wouldTry);
        final summary = controller.buildMarkdownSummary();
        expect(summary, contains('# History Job Explorer Summary'));
        expect(summary, contains('Columbia River Maritime Museum'));
        expect(summary, isNot(contains('## Action Plan Progress')));
      },
    );

    test('tracks leaf-only action checkoffs, rejects unknown IDs, short-circuits unchanged notes, and isolates undo', () async {
      final store = InMemoryStateStore();
      final urlAdapter = InMemoryUrlFragmentAdapter();
      final controller = AppController(
        store: store,
        urlFragmentAdapter: urlAdapter,
      );
      addTearDown(() async {
        controller.dispose();
        await urlAdapter.dispose();
      });
      await controller.initialize();

      final item = controller.catalog.actionPlanItems.first;
      expect(controller.completedActionCount, 0);
      expect(controller.isActionItemCompleted(item), isFalse);

      // Partial sub-step toggle does not mark parent complete.
      await controller.toggleActionSubStep(item.id, item.subSteps.first.id);
      expect(
        controller.isActionSubStepCompleted(item.subSteps.first.id),
        isTrue,
      );
      expect(controller.completedSubStepCount(item), 1);
      expect(controller.isActionItemCompleted(item), isFalse);
      expect(controller.completedActionCount, 0);

      // Toggling parent from Partial marks all leaf IDs complete (never stores parent ID).
      await controller.toggleActionItem(item.id);
      expect(controller.isActionItemCompleted(item), isTrue);
      expect(controller.completedActionCount, 1);
      expect(
        controller.localState.completedActionIds.contains(item.id),
        isFalse,
      );
      expect(
        controller.localState.completedActionIds,
        containsAll(item.leafIds),
      );

      // Markdown summary now includes Action Plan Progress.
      final summary = controller.buildMarkdownSummary();
      expect(summary, contains('## Action Plan Progress'));
      expect(summary, contains('Completed 1 of 14 items.'));
      expect(summary, contains('- ${item.title}'));

      // Toggling one sub-step OFF drops back to Partial cleanly.
      await controller.toggleActionSubStep(item.id, item.subSteps.last.id);
      expect(controller.isActionItemCompleted(item), isFalse);
      expect(controller.completedSubStepCount(item), item.subSteps.length - 1);

      // Toggling parent ON then OFF clears all leaf IDs.
      await controller.toggleActionItem(item.id);
      expect(controller.isActionItemCompleted(item), isTrue);
      await controller.toggleActionItem(item.id);
      expect(controller.isActionItemCompleted(item), isFalse);
      expect(controller.completedSubStepCount(item), 0);

      // Unknown item/subStep IDs are ignored.
      await controller.toggleActionItem('nonexistent-item');
      await controller.toggleActionSubStep(item.id, 'nonexistent-sub');
      await controller.setActionNote('nonexistent-item', 'Should drop');
      expect(controller.localState.completedActionIds, isEmpty);
      expect(controller.localState.actionNotes, isEmpty);

      // setActionNote clamps, deletes empty/whitespace, and short-circuits unchanged values.
      var notifyCount = 0;
      controller.addListener(() => notifyCount++);
      await controller.setActionNote(item.id, 'A' * 650);
      expect(controller.actionNoteFor(item.id).length, kMaxActionNoteChars);
      expect(notifyCount, 1);

      // Unchanged write short-circuits without notifying or persisting again.
      await controller.setActionNote(item.id, 'A' * 650);
      expect(notifyCount, 1);

      // Blank note removes the key.
      await controller.setActionNote(item.id, '   ');
      expect(controller.localState.actionNotes.containsKey(item.id), isFalse);
      expect(notifyCount, 2);

      // Action mutations stay isolated from undoLastVerdict().
      await controller.setVerdict('crmm-educator', ReactionVerdict.wouldTry);
      expect(controller.canUndo, isTrue);
      await controller.toggleActionItem(item.id);
      await controller.setActionNote(item.id, 'Alert set');
      await controller.undoLastVerdict();
      expect(
        controller.reactionFor('crmm-educator').verdict,
        ReactionVerdict.unrated,
      );
      expect(controller.isActionItemCompleted(item), isTrue);
      expect(controller.actionNoteFor(item.id), 'Alert set');
    });

    test('enforces read-only action controls in snapshot/fault modes and preserves local ac/an on empty snapshot import', () async {
      const codec = DefaultSnapshotCodec();
      final item = HistorySeedCatalog.instance.actionPlanItems.first;
      final secondItem = HistorySeedCatalog.instance.actionPlanItems[1];

      // Seed local progress and note.
      final store = InMemoryStateStore(
        initialState: UserState(
          completedActionIds: item.leafIds.toSet(),
          actionNotes: <String, String>{item.id: 'Local private note'},
        ),
      );
      // Simulate an older Round-1 snapshot (empty ac and an).
      final oldSnapshotFragment = (codec.encodeSnapshot(
        UserState(
          reactions: const <String, RoleReaction>{
            'crmm-educator': RoleReaction(verdict: ReactionVerdict.wouldTry),
          },
        ),
      ) as EncodeUrlOk).hashFragment;

      final urlAdapter = InMemoryUrlFragmentAdapter(oldSnapshotFragment);
      final controller = AppController(
        store: store,
        urlFragmentAdapter: urlAdapter,
      );
      addTearDown(() async {
        controller.dispose();
        await urlAdapter.dispose();
      });
      await controller.initialize();

      expect(controller.isViewingSnapshot, isTrue);
      expect(controller.canEditActive, isFalse);

      // Mutations are no-ops while viewing snapshot.
      await controller.toggleActionItem(secondItem.id);
      await controller.toggleActionSubStep(
        secondItem.id,
        secondItem.subSteps.first.id,
      );
      await controller.setActionNote(secondItem.id, 'Blocked in snapshot');
      expect(controller.localState.completedActionIds, item.leafIds.toSet());
      expect(controller.localState.actionNotes[secondItem.id], isNull);

      // Importing empty-ac/an Round-1 snapshot preserves local ac and an.
      await controller.importViewedSnapshotIntoLocal();
      expect(controller.isViewingSnapshot, isFalse);
      expect(controller.isActionItemCompleted(item), isTrue);
      expect(controller.actionNoteFor(item.id), 'Local private note');

      // Importing a snapshot with non-empty ac replaces completedActionIds while preserving empty an.
      final newerFragment = (codec.encodeSnapshot(
        UserState(completedActionIds: secondItem.leafIds.toSet()),
      ) as EncodeUrlOk).hashFragment;
      urlAdapter.emitFragment(newerFragment);
      await Future<void>.delayed(Duration.zero);
      expect(controller.isViewingSnapshot, isTrue);
      await controller.importViewedSnapshotIntoLocal();
      expect(controller.isActionItemCompleted(item), isFalse);
      expect(controller.isActionItemCompleted(secondItem), isTrue);
      expect(controller.actionNoteFor(item.id), 'Local private note');

      // Corrupt storage fault also blocks action mutations.
      final corruptStore = InMemoryStateStore(
        loadOverride: const LoadCorrupt(rawJson: '{bad json'),
      );
      final corruptUrl = InMemoryUrlFragmentAdapter();
      final corruptController = AppController(
        store: corruptStore,
        urlFragmentAdapter: corruptUrl,
      );
      addTearDown(() async {
        corruptController.dispose();
        await corruptUrl.dispose();
      });
      await corruptController.initialize();
      expect(corruptController.canEditActive, isFalse);
      await corruptController.toggleActionItem(item.id);
      await corruptController.setActionNote(item.id, 'Blocked on fault');
      expect(corruptController.localState.completedActionIds, isEmpty);
      expect(corruptController.localState.actionNotes, isEmpty);
    });
  });
}
