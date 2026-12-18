import 'package:flutter_test/flutter_test.dart';
import 'package:history_job_finder/src/domain/history_seed_catalog.dart';
import 'package:history_job_finder/src/domain/models.dart';
import 'package:history_job_finder/src/domain/preference_decoder.dart';

void main() {
  const catalog = HistorySeedCatalog.instance;
  const decoder = PreferenceDecoder();

  group('PreferenceDecoder', () {
    test('returns neutral axes and Early Signal when unrated', () {
      final profile = decoder.decode(
        catalog.roles,
        const <String, RoleReaction>{},
      );

      expect(profile.ratedCount, 0);
      expect(profile.totalCount, 26);
      expect(profile.hasClearPattern, isFalse);
      for (final axis in PreferenceAxis.values) {
        expect(profile.axisScores[axis], closeTo(0.5, 1e-6));
      }
      expect(profile.guardrails, isEmpty);
      expect(profile.trackRankings.length, CareerTrackId.values.length);
    });

    test('centers 0.0-pole roles to pull dailyMedium and workSetting toward 0.0 on wouldTry', () {
      final profile = decoder.decode(
        catalog.roles,
        const <String, RoleReaction>{
          'mystic-seaport-interpreter': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
          ),
          'nps-interpretive-ranger': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
          ),
        },
      );

      expect(profile.axisScores[PreferenceAxis.dailyMedium]!, lessThan(0.25));
      expect(profile.axisScores[PreferenceAxis.workSetting]!, lessThan(0.25));
      expect(
        profile.axisScores[PreferenceAxis.publicIntensity]!,
        greaterThan(0.75),
      );
    });

    test('applies positive reason-pull magnitudes in the right direction for all 5 axis-linked reasons and skips base verdict weight', () {
      // payTooLow -> (subjectVsPay, +1.0)
      final payProfile = decoder.decode(
        catalog.roles,
        const <String, RoleReaction>{
          'mystic-seaport-interpreter': RoleReaction(
            verdict: ReactionVerdict.hardNo,
            reasons: <RejectionReason>{RejectionReason.payTooLow},
          ),
        },
      );
      expect(
        payProfile.axisScores[PreferenceAxis.subjectVsPay]!,
        closeTo(1.0, 1e-6),
      );
      expect(
        payProfile.axisScores[PreferenceAxis.dailyMedium]!,
        closeTo(0.5, 1e-6),
      );
      expect(payProfile.guardrails, isEmpty);

      // gradSchoolGate -> (careerHorizon, -1.0)
      final gradProfile = decoder.decode(
        catalog.roles,
        const <String, RoleReaction>{
          'mutter-museum-educator': RoleReaction(
            verdict: ReactionVerdict.hardNo,
            reasons: <RejectionReason>{RejectionReason.gradSchoolGate},
          ),
        },
      );
      expect(
        gradProfile.axisScores[PreferenceAxis.careerHorizon]!,
        closeTo(0.0, 1e-6),
      );
      expect(
        gradProfile.axisScores[PreferenceAxis.publicIntensity]!,
        closeTo(0.5, 1e-6),
      );

      // seasonalOrTemp on maybe -> (careerHorizon, -1.0) with magnitude 0.5
      final seasonalMaybeProfile = decoder.decode(
        catalog.roles,
        const <String, RoleReaction>{
          'nps-interpretive-ranger': RoleReaction(
            verdict: ReactionVerdict.maybe,
            reasons: <RejectionReason>{RejectionReason.seasonalOrTemp},
          ),
        },
      );
      // sumDelta = -0.5, denom = max(1.0, 0.5) = 1.0 -> 0.5 + (-0.5 / 1.0) * 0.5 = 0.25
      expect(
        seasonalMaybeProfile.axisScores[PreferenceAxis.careerHorizon]!,
        closeTo(0.25, 1e-6),
      );

      // tooPublicFacing -> (publicIntensity, -1.0)
      final publicProfile = decoder.decode(
        catalog.roles,
        const <String, RoleReaction>{
          'crmm-educator': RoleReaction(
            verdict: ReactionVerdict.hardNo,
            reasons: <RejectionReason>{RejectionReason.tooPublicFacing},
          ),
        },
      );
      expect(
        publicProfile.axisScores[PreferenceAxis.publicIntensity]!,
        closeTo(0.0, 1e-6),
      );

      // tooDeskBound -> (workSetting, -1.0)
      final deskProfile = decoder.decode(
        catalog.roles,
        const <String, RoleReaction>{
          'brennan-center-research': RoleReaction(
            verdict: ReactionVerdict.hardNo,
            reasons: <RejectionReason>{RejectionReason.tooDeskBound},
          ),
        },
      );
      expect(
        deskProfile.axisScores[PreferenceAxis.workSetting]!,
        closeTo(0.0, 1e-6),
      );
    });

    test('deduplicates gradSchoolGate and seasonalOrTemp on careerHorizon per role', () {
      // Pair with a neutral/positive role on careerHorizon so a double-count
      // (-3.0 vs -1.5) changes the normalized axis output observably.
      final singleReason = decoder.decode(
        catalog.roles,
        const <String, RoleReaction>{
          'mystic-seaport-interpreter': RoleReaction(
            verdict: ReactionVerdict.hardNo,
            reasons: <RejectionReason>{RejectionReason.gradSchoolGate},
          ),
          'nps-interpretive-ranger': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
          ),
        },
      );

      final bothReasons = decoder.decode(
        catalog.roles,
        const <String, RoleReaction>{
          'mystic-seaport-interpreter': RoleReaction(
            verdict: ReactionVerdict.hardNo,
            reasons: <RejectionReason>{
              RejectionReason.gradSchoolGate,
              RejectionReason.seasonalOrTemp,
            },
          ),
          'nps-interpretive-ranger': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
          ),
        },
      );

      expect(
        bothReasons.axisScores[PreferenceAxis.careerHorizon]!,
        closeTo(singleReason.axisScores[PreferenceAxis.careerHorizon]!, 1e-9),
      );
    });

    test('clamps both roleDeltas to [-2.5, 2.5] and roleWeights to [0.0, 2.5] when liking 6 custom bullets', () {
      final statements = List<StatementItem>.generate(
        6,
        (i) => StatementItem(
          id: 'c-s$i',
          category: StatementCategory.typicalTuesday,
          text: 'Duty $i',
          taggedAxes: const <PreferenceAxis>[PreferenceAxis.dailyMedium],
        ),
      );
      final highPoleRole = RoleEntry(
        id: 'custom-high',
        track: CareerTrackId.policyLegalAdvocacy,
        title: 'Policy Analyst',
        company: 'Civic Lab',
        location: 'DC',
        isDirectSubjectMatch: false,
        isPermanentFullTime: true,
        hasBaGrowthPath: true,
        portals: const <RolePortal>[],
        axisPositions: const <PreferenceAxis, double>{
          PreferenceAxis.dailyMedium: 1.0,
          PreferenceAxis.publicIntensity: 0.5,
          PreferenceAxis.workSetting: 0.5,
          PreferenceAxis.careerHorizon: 0.5,
          PreferenceAxis.subjectVsPay: 0.5,
        },
        statements: statements,
        isCustom: true,
      );
      final lowPoleRole = RoleEntry(
        id: 'custom-low',
        track: CareerTrackId.maritimeHeritage,
        title: 'Shipwright Interpreter',
        company: 'Harbor Museum',
        location: 'Boston, MA',
        isDirectSubjectMatch: true,
        isPermanentFullTime: true,
        hasBaGrowthPath: true,
        portals: const <RolePortal>[],
        axisPositions: const <PreferenceAxis, double>{
          PreferenceAxis.dailyMedium: 0.0,
          PreferenceAxis.publicIntensity: 0.5,
          PreferenceAxis.workSetting: 0.5,
          PreferenceAxis.careerHorizon: 0.5,
          PreferenceAxis.subjectVsPay: 0.5,
        },
        statements: const <StatementItem>[],
        isCustom: true,
      );

      // highPoleRole raw delta = 2.0 + 6*0.4 = 4.4 -> clamped to +2.5
      // highPoleRole raw weight = 2.0 + 6*0.4 = 4.4 -> clamped to 2.5
      // lowPoleRole delta = -2.0, weight = 2.0
      // Combined sumDelta = +0.5, totalAbsWeight = 4.5 (NOT 6.4!)
      // Expected score = 0.5 + (0.5 / 4.5) * 0.5 = 0.555555...
      final profile = decoder.decode(
        <RoleEntry>[highPoleRole, lowPoleRole],
        <String, RoleReaction>{
          'custom-high': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
            chips: <String, ChipSentiment>{
              for (final s in statements) s.id: ChipSentiment.liked,
            },
          ),
          'custom-low': const RoleReaction(verdict: ReactionVerdict.wouldTry),
        },
      );

      expect(
        profile.axisScores[PreferenceAxis.dailyMedium]!,
        closeTo(0.5 + (0.5 / 4.5) * 0.5, 1e-6),
      );
    });

    test('routes non-axis reasons strictly to guardrails without altering axis scores', () {
      final baseProfile = decoder.decode(
        catalog.roles,
        const <String, RoleReaction>{
          'mystic-seaport-interpreter': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
          ),
        },
      );

      final withGuardrails = decoder.decode(
        catalog.roles,
        const <String, RoleReaction>{
          'mystic-seaport-interpreter': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
          ),
          'nps-interpretive-ranger': RoleReaction(
            verdict: ReactionVerdict.hardNo,
            reasons: <RejectionReason>{
              RejectionReason.militaryAdjacent,
              RejectionReason.locationOrPolitics,
              RejectionReason.weekendOrTravel,
              RejectionReason.other,
            },
          ),
        },
      );

      for (final axis in PreferenceAxis.values) {
        expect(
          withGuardrails.axisScores[axis],
          closeTo(baseProfile.axisScores[axis]!, 1e-6),
          reason: 'Non-axis guardrails must not alter $axis',
        );
      }
      expect(
        withGuardrails.guardrails.keys,
        containsAll(<RejectionReason>[
          RejectionReason.militaryAdjacent,
          RejectionReason.locationOrPolitics,
          RejectionReason.weekendOrTravel,
          RejectionReason.other,
        ]),
      );
      expect(
        withGuardrails.guardrails[RejectionReason.militaryAdjacent],
        contains(
          'Interpretive Park Ranger or Park Guide (GS-5) '
          '(National Park Service (WWII Home Front & Maritime Parks))',
        ),
      );
    });

    test('switches to Clear Pattern at 4 rated roles and breaks track ties deterministically', () {
      final profile = decoder.decode(
        catalog.roles,
        const <String, RoleReaction>{
          'mystic-seaport-interpreter': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
          ),
          'mutter-museum-educator': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
            chips: <String, ChipSentiment>{'t2-r3-s1': ChipSentiment.liked},
          ),
          'kff-health-policy-ra': RoleReaction(verdict: ReactionVerdict.maybe),
          'esa-cultural-resources': RoleReaction(
            verdict: ReactionVerdict.hardNo,
          ),
        },
      );

      expect(profile.ratedCount, 4);
      expect(profile.hasClearPattern, isTrue);
      expect(
        profile.trackRankings[0].track,
        CareerTrackId.medicalHistoryHealth,
      );
      expect(profile.trackRankings[1].track, CareerTrackId.maritimeHeritage);
    });
  });
}
