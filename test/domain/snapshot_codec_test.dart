import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:history_job_finder/src/domain/history_seed_catalog.dart';
import 'package:history_job_finder/src/domain/models.dart';
import 'package:history_job_finder/src/domain/snapshot_codec.dart';

void main() {
  const codec = DefaultSnapshotCodec();

  group('DefaultSnapshotCodec', () {
    test('decodes golden v1 fixture losslessly including dm and wn', () {
      final raw = File('test/fixtures/history_user_state_v1.json')
          .readAsStringSync();
      final result = codec.decodeJson(raw);

      expect(result, isA<DecodeOk<UserState>>());
      final state = (result as DecodeOk<UserState>).value;
      expect(state.schemaVersion, 1);
      expect(state.domainId, kHistoryDomainId);
      expect(state.reactions.length, 3);
      expect(
        state.reactions['mystic-seaport-interpreter']?.verdict,
        ReactionVerdict.wouldTry,
      );
      expect(
        state.reactions['mutter-museum-educator']?.reasons,
        containsAll(<RejectionReason>[
          RejectionReason.gradSchoolGate,
          RejectionReason.weekendOrTravel,
        ]),
      );
      expect(state.customRoles.length, 1);
      expect(state.customRoles.first.isDirectSubjectMatch, isTrue);
      expect(state.customRoles.first.isPermanentFullTime, isTrue);
      expect(state.customRoles.first.hasBaGrowthPath, isTrue);
      expect(state.resumeEdits['archival-research'], isNotEmpty);
      expect(state.writingSampleNote, contains('wartime field medicine'));
      expect(state.completedActionIds, isEmpty);
      expect(state.actionNotes, isEmpty);
    });

    test('enforces dm-before-sv precedence: rejects untagged Physics v1 and foreign v2 as wrongDomain', () {
      const physicsV1 = '{"sv": 1, "rx": {}, "ts": "2026-11-28T00:00:00.000Z"}';
      final physicsRes = codec.decodeJson(physicsV1);
      expect(physicsRes, isA<DecodeErr<UserState>>());
      expect(
        (physicsRes as DecodeErr<UserState>).kind,
        CodecErrorKind.wrongDomain,
      );

      const foreignV2 =
          '{"sv": 2, "dm": "physics", "rx": {}, "ts": "2027-01-01T00:00:00Z"}';
      final foreignRes = codec.decodeJson(foreignV2);
      expect(foreignRes, isA<DecodeErr<UserState>>());
      expect(
        (foreignRes as DecodeErr<UserState>).kind,
        CodecErrorKind.wrongDomain,
      );

      const historyV2 =
          '{"sv": 2, "dm": "history", "rx": {}, "ts": "2027-01-01T00:00:00Z"}';
      final futureRes = codec.decodeJson(historyV2);
      expect(futureRes, isA<DecodeErr<UserState>>());
      final futureErr = futureRes as DecodeErr<UserState>;
      expect(futureErr.kind, CodecErrorKind.unsupportedVersion);
      expect(futureErr.foundVersion, 2);
    });

    test('rejects RoleBundle JSON pasted into decodeJson as invalidJson', () {
      const bundleJson = '''
        {
          "sv": 1,
          "dm": "history",
          "bt": "Maritime Leads",
          "ro": []
        }
        ''';
      final res = codec.decodeJson(bundleJson);
      expect(res, isA<DecodeErr<UserState>>());
      expect((res as DecodeErr<UserState>).kind, CodecErrorKind.invalidJson);
    });

    test('round-trips 24 rated roles under 2,000 chars and omits both rm and wn by default', () {
      const catalog = HistorySeedCatalog.instance;
      final reactions = <String, RoleReaction>{
        for (final role in catalog.roles)
          role.id: RoleReaction(
            verdict: ReactionVerdict.wouldTry,
            chips: <String, ChipSentiment>{
              role.statements.first.id: ChipSentiment.liked,
            },
            note: 'Strong fit',
          ),
      };
      final state = UserState(
        reactions: reactions,
        resumeEdits: const <String, String>{
          'archival-research': 'Private resume draft',
        },
        writingSampleNote: 'Private writing sample outline',
        updatedAtUtc: DateTime.utc(2026, 11, 29, 12),
      );

      final encoded = codec.encodeSnapshot(state);
      expect(encoded, isA<EncodeUrlOk>());
      final fragment = (encoded as EncodeUrlOk).hashFragment;
      expect(fragment.startsWith('#s='), isTrue);
      expect(fragment.length, lessThanOrEqualTo(2000));

      final decoded = codec.decodeSnapshot(fragment);
      expect(decoded, isA<DecodeOk<UserState>>());
      final roundTripped = (decoded as DecodeOk<UserState>).value;
      expect(roundTripped.reactions.length, 24);
      expect(roundTripped.resumeEdits, isEmpty);
      expect(roundTripped.writingSampleNote, isEmpty);
    });

    test('includes rm and wn when includePersonalEdits is true on encodeJson and strips Markdown fences', () {
      final state = UserState(
        resumeEdits: const <String, String>{
          'public-interpretation': 'Edited guide bullet',
        },
        writingSampleNote: 'Pages 4-8 excerpt with context note',
      );
      final defaultJson = codec.encodeJson(state);
      final optedInJson = codec.encodeJson(state, includePersonalEdits: true);

      expect(defaultJson, isNot(contains('Edited guide bullet')));
      expect(defaultJson, isNot(contains('Pages 4-8 excerpt')));
      expect(optedInJson, contains('Edited guide bullet'));
      expect(optedInJson, contains('Pages 4-8 excerpt'));

      final fenced = '\n  ```json\n$optedInJson\n```  \n';
      final decoded = codec.decodeJson(fenced);
      expect(decoded, isA<DecodeOk<UserState>>());
      final parsed = (decoded as DecodeOk<UserState>).value;
      expect(
        parsed.resumeEdits['public-interpretation'],
        'Edited guide bullet',
      );
      expect(parsed.writingSampleNote, 'Pages 4-8 excerpt with context note');
    });

    test('applies Postel defaults (ds:false, pf:true, bg:true, unknown enums) and clamps wn to 1,500 chars', () {
      final longNote = 'x' * 2100;
      final payload = jsonEncode(<String, Object?>{
        'sv': 1,
        'dm': 'history',
        'futureKey': 'ignored',
        'rx': <String, Object?>{
          'mystic-seaport-interpreter': <String, Object?>{
            'v': 'hardNo',
            'ch': <String, Object?>{'t1-r1-s1': 'futureSentiment'},
            're': <String>['brandNewReason'],
          },
        },
        'cr': <Object?>[
          <String, Object?>{
            'id': 'custom-minimal-role',
            'tr': 'unknownFutureTrack',
            'ti': 'Collections Intern',
            'co': 'Maritime Society',
            'lo': 'Boston, MA',
            'po': <Object?>[],
            'st': <Object?>[],
          },
        ],
        'wn': longNote,
        'ts': '2026-11-29T00:00:00Z',
      });

      final decoded = codec.decodeJson(payload);
      expect(decoded, isA<DecodeOk<UserState>>());
      final state = (decoded as DecodeOk<UserState>).value;

      expect(state.writingSampleNote.length, kMaxWritingSampleChars);
      final reaction = state.reactions['mystic-seaport-interpreter']!;
      expect(reaction.reasons, contains(RejectionReason.other));
      expect(reaction.chips, isEmpty);

      final customRole = state.customRoles.single;
      expect(customRole.track, CareerTrackId.maritimeHeritage);
      expect(customRole.isDirectSubjectMatch, isFalse);
      expect(customRole.isPermanentFullTime, isTrue);
      expect(customRole.hasBaGrowthPath, isTrue);
    });

    test(
      'returns EncodeOverflowToJson when encoded #s= exceeds 2,000 characters',
      () {
        final rng = Random(42);
        String randomToken(int length) {
          const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
          return List<String>.generate(
            length,
            (_) => chars[rng.nextInt(chars.length)],
          ).join();
        }

        final hugeCustomRoles = List<RoleEntry>.generate(
          25,
          (i) => RoleEntry(
            id: 'custom-role-$i-${randomToken(8)}',
            track: CareerTrackId.maritimeHeritage,
            title: 'Historian ${randomToken(24)}',
            company: 'Museum ${randomToken(18)}',
            location: 'City ${randomToken(14)}',
            isDirectSubjectMatch: true,
            isPermanentFullTime: true,
            hasBaGrowthPath: true,
            portals: <RolePortal>[
              RolePortal(
                label: 'Portal $i',
                url: 'https://example.org/${randomToken(32)}',
              ),
            ],
            axisPositions: HistorySeedCatalog
                .trackDefaults[CareerTrackId.maritimeHeritage]!,
            statements: <StatementItem>[
              StatementItem(
                id: 'c-$i-s1',
                category: StatementCategory.typicalTuesday,
                text: 'Duty ${randomToken(80)}',
              ),
            ],
            isCustom: true,
          ),
        );
        final encoded = codec.encodeSnapshot(
          UserState(customRoles: hugeCustomRoles),
        );
        expect(encoded, isA<EncodeOverflowToJson>());
        final overflow = encoded as EncodeOverflowToJson;
        expect(overflow.encodedChars, greaterThan(2000));
        expect(
          codec.decodeJson(overflow.jsonFallback),
          isA<DecodeOk<UserState>>(),
        );
      },
    );

    test(
      'round-trips RoleBundle via #b= hash and enforces 256 KB bomb cap',
      () {
        final bundle = RoleBundle(
          bundleTitle: 'Boston Maritime Leads',
          roles: <RoleEntry>[
            RoleEntry(
              id: 'custom-camm-lead',
              track: CareerTrackId.maritimeHeritage,
              title: 'Collections Fellow',
              company: 'New Bedford Whaling Museum',
              location: 'New Bedford, MA',
              isDirectSubjectMatch: true,
              isPermanentFullTime: false,
              hasBaGrowthPath: true,
              portals: const <RolePortal>[
                RolePortal(
                  label: 'Careers',
                  url: 'https://www.whalingmuseum.org/',
                ),
              ],
              axisPositions: HistorySeedCatalog
                  .trackDefaults[CareerTrackId.maritimeHeritage]!,
              statements: const <StatementItem>[],
              isCustom: true,
            ),
          ],
        );
        final encoded = codec.encodeBundle(bundle);
        expect(encoded, isA<EncodeUrlOk>());
        final fragment = (encoded as EncodeUrlOk).hashFragment;
        expect(fragment.startsWith('#b='), isTrue);

        final decoded = codec.decodeBundle(fragment);
        expect(decoded, isA<DecodeOk<RoleBundle>>());
        expect((decoded as DecodeOk<RoleBundle>).value.roles.length, 1);

        // 350 KB zlib bomb
        final bombBytes = utf8.encode(' ' * 350000);
        final compressed = const ZLibEncoder().encodeBytes(bombBytes);
        final token = base64UrlEncode(compressed).replaceAll('=', '');
        expect(token.length, lessThan(4096));

        final bombRes = codec.decodeSnapshot('#s=$token');
        expect(bombRes, isA<DecodeErr<UserState>>());
        expect(
          (bombRes as DecodeErr<UserState>).kind,
          CodecErrorKind.payloadTooLarge,
        );

        // Oversized raw JSON (> 256 KB)
        final hugeJson =
            '{"sv":1,"dm":"history","rx":{},"wn":"${'a' * 270000}"}';
        final hugeRes = codec.decodeJson(hugeJson);
        expect(hugeRes, isA<DecodeErr<UserState>>());
        expect(
          (hugeRes as DecodeErr<UserState>).kind,
          CodecErrorKind.payloadTooLarge,
        );
      },
    );

    test('serializes leaf-only ac by default, omits empty ac/an and private an, enforces caps, and keeps 24 roles + all 14 actions under 2,000 chars', () {
      const catalog = HistorySeedCatalog.instance;

      // Empty ac and an are omitted from toJson.
      final emptyMap = UserState.empty().toJson(includePersonalEdits: true);
      expect(emptyMap.containsKey('ac'), isFalse);
      expect(emptyMap.containsKey('an'), isFalse);

      // Full 24 rated roles + all 14 completed leaf sets fit under 2,000 chars.
      final allLeafIds = <String>{
        for (final item in catalog.actionPlanItems) ...item.leafIds,
      };
      final reactions = <String, RoleReaction>{
        for (final role in catalog.roles)
          role.id: RoleReaction(
            verdict: ReactionVerdict.wouldTry,
            chips: <String, ChipSentiment>{
              role.statements.first.id: ChipSentiment.liked,
            },
            note: 'Strong fit',
          ),
      };
      final state = UserState(
        reactions: reactions,
        completedActionIds: allLeafIds,
        actionNotes: const <String, String>{
          'w3-references': 'Professor Smith confirmed Jan 21',
        },
        updatedAtUtc: DateTime.utc(2026, 12, 18, 12),
      );

      final defaultJson = codec.encodeJson(state);
      expect(defaultJson, contains('"ac"'));
      expect(defaultJson, isNot(contains('"an"')));
      expect(defaultJson, isNot(contains('Professor Smith')));

      final optedInJson = codec.encodeJson(state, includePersonalEdits: true);
      expect(optedInJson, contains('"ac"'));
      expect(optedInJson, contains('"an"'));
      expect(optedInJson, contains('Professor Smith'));

      final encoded = codec.encodeSnapshot(state);
      expect(encoded, isA<EncodeUrlOk>());
      final fragment = (encoded as EncodeUrlOk).hashFragment;
      expect(fragment.length, lessThanOrEqualTo(2000));

      final roundTripped =
          (codec.decodeSnapshot(fragment) as DecodeOk<UserState>).value;
      expect(roundTripped.completedActionIds, allLeafIds);
      expect(roundTripped.actionNotes, isEmpty);

      // Decode bounds: key length (1..64), value clamp (500), entry caps (200 / 50).
      final boundedPayload = jsonEncode(<String, Object?>{
        'sv': 1,
        'dm': 'history',
        'rx': <String, Object?>{},
        'ac': <Object?>[
          '',
          '   ',
          'x' * (kMaxActionIdChars + 1),
          42,
          for (var i = 0; i < kMaxCompletedActionIds + 20; i++) 'leaf-$i',
        ],
        'an': <String, Object?>{
          '': 'drop empty key',
          'k' * (kMaxActionIdChars + 1): 'drop oversized key',
          'blank-val': '   ',
          'clamped-val': 'z' * (kMaxActionNoteChars + 100),
          for (var i = 0; i < kMaxActionNoteEntries + 10; i++)
            'note-$i': 'Entry $i',
        },
        'ts': '2026-12-18T00:00:00Z',
      });
      final parsed =
          (codec.decodeJson(boundedPayload) as DecodeOk<UserState>).value;
      expect(parsed.completedActionIds.length, kMaxCompletedActionIds);
      expect(parsed.actionNotes.length, kMaxActionNoteEntries);
      expect(parsed.actionNotes.containsKey('blank-val'), isFalse);
      expect(parsed.actionNotes['clamped-val']?.length, kMaxActionNoteChars);
    });
  });
}
