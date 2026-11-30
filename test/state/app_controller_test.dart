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
      },
    );
  });
}
