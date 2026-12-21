import 'dart:convert';
import 'dart:io';

import 'package:eba_client/core/error/exceptions.dart';
import 'package:eba_client/features/login/data/login_repo.dart';
import 'package:eba_client/features/main_screen/data/model/inspection_project.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:eba_client/fake/client_data.g.dart';
import 'package:eba_client/fake/local_portfolio.dart';
import 'package:eba_client/fake/login.dart';

void main() {
  test('the bundled internal copy matches the editable JSON', () {
    final source = File('dev/client.json').readAsStringSync();
    expect(
      jsonDecode(clientJson),
      jsonDecode(source),
      reason:
          'Run dart dev/generate_fixture.dart after editing dev/client.json',
    );
  });

  test(
    'only internal sign-in accepts arbitrary numbers and four digits',
    () async {
      final real = LoginRepo();
      final internal = InternalLogin();
      expect(real.nationalNumber('0551234567'), '551234567');
      expect(real.nationalNumber('551234567'), '551234567');
      expect(internal.nationalNumber(''), isNull);
      for (final phone in ['0', '77', '0123456789']) {
        expect(real.nationalNumber(phone), isNull);
        final challenge = (await internal.requestCode(
          internal.nationalNumber(phone)!,
        ))!;
        expect(await internal.verifyCode(challenge, '12'), isFalse);
        expect(await internal.verifyCode(challenge, '6847'), isTrue);
        expect(internal.signedIn, isTrue);
        await internal.signOut();
        expect(await internal.verifyCode(challenge, '6847'), isFalse);
        expect(internal.signedIn, isFalse);
      }
    },
  );

  test(
    'both languages resolve projects, rooms, archived reports and prices offline',
    () async {
      final repo = LocalPortfolio();
      final catalog = await LocalRequests(repo).catalog();
      expect(catalog.cities.toSet(), hasLength(24));
      expect(catalog.packages, hasLength(3));
      expect(catalog.services, hasLength(10));
      for (final bundle in catalog.packages) {
        expect(
          catalog.services.map((s) => s.key),
          containsAll(bundle.included),
        );
      }
      for (final lang in ['ar', 'en']) {
        final profile = await repo.getProjects(lang);
        expect(profile.name, isNotEmpty);
        expect(await repo.getNotifications(lang), hasLength(4));
        var rooms = 0;
        for (final p in profile.projects) {
          expect(File(p.image!).existsSync(), isTrue);
          final data = await repo.getInspection(p.id, lang);
          rooms += data.rooms.length;
          for (final n in data.notes) {
            expect(data.byRoom[n.room.id], same(n.room));
            expect([
              n.title,
              n.description,
              n.recommendation,
            ], everyElement(isNotEmpty));
          }
          for (final confirmation in [false, true]) {
            final version = confirmation
                ? p.confirmationReport
                : p.inspectionReport;
            if (version == null) continue;
            final archive = await repo.getReportArchive(
              p.id,
              version,
              lang,
              confirmation: confirmation,
            );
            expect(archive, isNotEmpty);
            expect(
              archive.map((n) => n.code).toSet(),
              hasLength(archive.length),
            );
            expect(
              archive.map((n) => n.code),
              (confirmation
                      ? data.confirmationArchive
                      : data.inspectionArchive)!
                  .map((n) => n.code),
            );
          }
        }
        expect(rooms, 103);
        expect(
          repo.getReportArchive(
            profile.projects.first.id,
            ReportVersion('unknown', DateTime(2026), 1),
            lang,
            confirmation: false,
          ),
          throwsA(isA<NotFoundException>()),
        );
      }
    },
  );
}
