import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:history_job_finder/src/domain/history_seed_catalog.dart';
import 'package:history_job_finder/src/domain/models.dart';

void main() {
  const catalog = HistorySeedCatalog.instance;

  group('HistorySeedCatalog structural integrity', () {
    test('seeds 24 roles (16 archetypes + 8 verified open listings, >= 2 per 8 tracks) with unique slugs, valid URLs, and filter counts', () {
      expect(catalog.roles.length, 24);
      final ids = catalog.roles.map((r) => r.id).toSet();
      expect(ids.length, 24);

      expect(catalog.roles.where((r) => r.isOpenListing).length, 8);
      expect(catalog.roles.where((r) => r.isDirectSubjectMatch).length, 13);
      expect(catalog.roles.where((r) => r.isPermanentFullTime).length, 13);
      expect(catalog.roles.where((r) => r.hasBaGrowthPath).length, 21);

      final slugPattern = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
      for (final role in catalog.roles) {
        expect(slugPattern.hasMatch(role.id), isTrue, reason: role.id);
        expect(role.portals, isNotEmpty, reason: role.id);
        expect(role.salaryRange, isNotEmpty, reason: role.id);
        expect(role.workSetting, isNotEmpty, reason: role.id);
        expect(role.typicalSchedule, isNotEmpty, reason: role.id);
        expect(role.hiringWindow, isNotEmpty, reason: role.id);
        expect(role.keySkills.length, greaterThanOrEqualTo(3), reason: role.id);
        expect(
          role.statements.length,
          greaterThanOrEqualTo(6),
          reason: role.id,
        );

        final categories = role.statements.map((s) => s.category).toSet();
        expect(categories, containsAll(StatementCategory.values));

        for (final portal in role.portals) {
          final uri = Uri.tryParse(portal.url);
          expect(uri, isNotNull, reason: portal.url);
          expect(uri!.scheme == 'https' || uri.scheme == 'http', isTrue);
          expect(portal.url.contains('('), isFalse, reason: portal.url);
          expect(portal.url.contains(')'), isFalse, reason: portal.url);
        }
        for (final axis in PreferenceAxis.values) {
          final pos = role.axisPositions[axis];
          expect(pos, isNotNull, reason: '${role.id} missing $axis');
          expect(pos!, inInclusiveRange(0.0, 1.0));
        }
      }

      for (final track in CareerTrackId.values) {
        final count = catalog.roles.where((r) => r.track == track).length;
        expect(
          count,
          greaterThanOrEqualTo(2),
          reason: 'Track $track should seed at least 2 roles',
        );
        expect(HistorySeedCatalog.trackDefaults.containsKey(track), isTrue);
      }
    });

    test('seeds 4 resume templates, 4 writing-sample items, 5 prompts, 21 boards + 5 queries, 10 hubs across 3 regions, and 4 waves + 6 milestones', () {
      expect(catalog.resumeTemplates.length, 4);
      expect(catalog.writingSampleGuideItems.length, 4);
      expect(catalog.alumniChatPrompts.length, 5);

      final boards = catalog.searchResources
          .where((r) => !r.isBooleanQuery)
          .toList();
      final queries = catalog.searchResources
          .where((r) => r.isBooleanQuery)
          .toList();
      expect(boards.length, 21);
      expect(queries.length, 5);

      final categories = catalog.searchResources.map((r) => r.category).toSet();
      expect(categories.length, 5);

      for (final resource in catalog.searchResources) {
        final uri = Uri.tryParse(resource.url);
        expect(uri, isNotNull, reason: resource.url);
        expect(uri!.scheme == 'https' || uri.scheme == 'http', isTrue);
        expect(resource.url.contains('('), isFalse, reason: resource.url);
        expect(resource.url.contains(')'), isFalse, reason: resource.url);
      }

      expect(catalog.targetEmployers.length, 10);
      for (final employer in catalog.targetEmployers) {
        expect(employer.name, isNotEmpty);
        expect(employer.location, isNotEmpty);
        expect(employer.focus, isNotEmpty);
        expect(employer.statusNote, isNotEmpty);
        final uri = Uri.tryParse(employer.careersUrl);
        expect(uri, isNotNull, reason: employer.careersUrl);
        expect(uri!.scheme == 'https' || uri.scheme == 'http', isTrue);
        expect(employer.careersUrl.contains('('), isFalse);
        expect(employer.careersUrl.contains(')'), isFalse);
      }

      expect(catalog.geographicHubs.length, 10);
      for (final region in HubRegion.values) {
        expect(
          catalog.geographicHubs.where((h) => h.region == region),
          isNotEmpty,
          reason: 'Missing hub in $region',
        );
      }

      expect(catalog.hiringWaves.length, 4);
      expect(catalog.hiringMilestones.length, 6);
    });

    test('seeds 14 Action Plan items across 4 phases with unique leaf slugs and valid links', () {
      expect(catalog.actionPlanItems.length, 14);
      final slugPattern = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
      final itemIds = <String>{};
      final leafIds = <String>{};

      for (final phase in ActionPhase.values) {
        expect(
          catalog.actionPlanItems.where((i) => i.phase == phase),
          isNotEmpty,
          reason: 'Missing action plan item for $phase',
        );
      }

      for (final item in catalog.actionPlanItems) {
        expect(slugPattern.hasMatch(item.id), isTrue, reason: item.id);
        expect(itemIds.add(item.id), isTrue, reason: 'Duplicate ${item.id}');
        expect(item.title, isNotEmpty, reason: item.id);
        expect(item.timeframe, isNotEmpty, reason: item.id);
        expect(item.summary, isNotEmpty, reason: item.id);
        expect(item.details, isNotEmpty, reason: item.id);
        expect(item.subSteps.length, greaterThanOrEqualTo(2), reason: item.id);

        for (final sub in item.subSteps) {
          expect(slugPattern.hasMatch(sub.id), isTrue, reason: sub.id);
          expect(leafIds.add(sub.id), isTrue, reason: 'Duplicate ${sub.id}');
          expect(sub.label, isNotEmpty, reason: sub.id);
        }

        for (final portal in item.links) {
          final uri = Uri.tryParse(portal.url);
          expect(uri, isNotNull, reason: portal.url);
          expect(uri!.scheme == 'https' || uri.scheme == 'http', isTrue);
          expect(portal.url.contains('('), isFalse, reason: portal.url);
          expect(portal.url.contains(')'), isFalse, reason: portal.url);
        }

        for (final template in item.templates) {
          expect(template.title, isNotEmpty, reason: item.id);
          expect(template.body, isNotEmpty, reason: item.id);
        }
      }
    });

    test('configures disjoint PWA manifest for /history_job_finder/', () {
      final manifest = jsonDecode(
        File('web/manifest.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      expect(manifest['name'], 'History Job Explorer');
      expect(manifest['short_name'], 'History Jobs');
      expect(manifest['id'], '/history_job_finder/');
      expect(manifest['start_url'], '.');
      expect(manifest['scope'], '.');
      expect(manifest['theme_color'], '#0F5257');
      expect(manifest['background_color'], '#F6F8F8');
    });
  });
}
