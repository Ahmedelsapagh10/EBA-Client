import 'package:eba_client/features/login/data/model/login_challenge.dart';
import 'dart:async';
import 'package:eba_client/features/inspection_request/cubit/request_cubit.dart';
import 'package:eba_client/features/inspection_request/cubit/request_state.dart';
import 'package:eba_client/features/inspection_request/data/request_repo.dart';
import 'package:eba_client/features/login/cubit/login_cubit.dart';
import 'package:eba_client/features/login/cubit/login_state.dart';
import 'package:eba_client/features/login/data/login_repo.dart';
import 'package:eba_client/features/main_screen/cubit/main_cubit.dart';
import 'package:eba_client/features/main_screen/data/main_repo.dart';
import 'package:eba_client/features/main_screen/data/model/inspection_project.dart';
import 'package:eba_client/features/project/cubit/project_cubit.dart';
import 'package:eba_client/features/project/cubit/notes_cubit.dart';
import 'package:eba_client/features/project/cubit/report.dart';
import 'package:eba_client/features/project/data/model/inspection.dart';
import 'package:eba_client/features/project/presentation/widgets/report_export.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eba_client/fake/local_portfolio.dart';
import 'package:eba_client/fake/login.dart';

class DelayedPortfolio extends MainRepo {
  final calls = <Completer<Portfolio>>[];
  @override
  Future<Portfolio> getProjects(String language) {
    final pending = Completer<Portfolio>();
    calls.add(pending);
    return pending.future;
  }
}

class DelayedLogin extends InternalLogin {
  final response = Completer<bool>();
  @override
  Future<bool> verifyCode(LoginChallenge challenge, String input) =>
      response.future;
}

void main() {
  test('a late OTP result cannot navigate after editing the phone', () async {
    final repo = DelayedLogin();
    final cubit = LoginCubit(repo);
    await cubit.requestCode(InternalLogin.phone);
    final pending = cubit.verifyCode(InternalLogin.code);
    cubit.editPhone();
    repo.response.complete(true);
    expect(await pending, isFalse);
    expect(cubit.state, isA<LoginPhoneEntry>());
    expect(repo.signedIn, isFalse);
    await cubit.close();
  });

  final local = LocalPortfolio();
  test(
    'default entry does not accept local login or expose local projects',
    () async {
      final login = LoginRepo();
      final auth = LoginCubit(login);
      await auth.requestCode(InternalLogin.phone);
      expect((auth.state as LoginPhoneEntry).issue, LoginIssue.unavailable);
      expect(login.signedIn, isFalse);
      final main = MainCubit(MainRepo(), login);
      await main.load('ar');
      expect(main.state.failed, isTrue);
      expect(main.state.portfolio, isNull);
      await main.close();
      await auth.close();
    },
  );
  test(
    'language changes ignore stale responses, filters leave totals intact',
    () async {
      final repo = DelayedPortfolio();
      final main = MainCubit(repo, LoginRepo());
      final first = main.load('ar');
      final latest = main.load('en');
      repo.calls.last.complete(await local.getProjects('en'));
      await latest;
      repo.calls.first.complete(await local.getProjects('ar'));
      await first;
      main.filter('Yasmin', InspectionStatus.confirmationApproved);
      expect(main.state.visible.single.id, 'P-1042');
      expect(main.state.portfolio!.reportCount, 4);
      expect(main.state.portfolio!.observationCount, 109);
      main.filter('Yasmin', InspectionStatus.scheduled);
      expect(main.state.visible, isEmpty);
      await main.close();
    },
  );
  test(
    'export includes both unresolved high severity electrical findings after changing the search',
    () async {
      final project = (await local.getProjects('ar')).projects.first;
      final data = await local.getInspection(project.id, 'ar');
      final cubit = NotesCubit()
        ..filter('specialty', 'elec')
        ..filter('severity', 'high')
        ..filter('outcome', 'notfixed');
      final results = cubit.state.apply(data.notes, (s) => s);
      expect(results.map((n) => n.code), ['N-020', 'N-034']);
      cubit.select(results);
      cubit.search('N-034');
      final report = Report(project, data, ReportType.selected, cubit.state);
      expect(report.notes, results);
      final html = reportHtml(report, 'اختيار العميل', '2026', 'ar', (s) => s);
      expect(html, contains('N-020'));
      expect(html, contains('N-034'));
      expect(html, isNot(contains('N-001')));
      await cubit.close();
    },
  );
  test('scheduled projects have no accessible findings or tour', () async {
    final project = (await local.getProjects('en')).projects.last;
    final cubit = ProjectCubit(local, project);
    await cubit.load('en');
    cubit.tab(ProjectTab.tour);
    expect(cubit.state.tab, ProjectTab.overview);
    expect(cubit.state.available, isFalse);
    expect(project.inspectionDate, isNotNull);
    expect(project.reportCount, 0);
    await cubit.close();
  });
  test('reference counts, normalized pins and connected rooms', () async {
    final portfolio = await local.getProjects('ar');
    expect(portfolio.projects.map((p) => p.status.progress), [6, 4, 3, 1]);
    expect(portfolio.projects.map((p) => p.observationCount), [38, 52, 19, 0]);
    for (final p in portfolio.projects) {
      final data = await local.getInspection(p.id, 'ar');
      expect(data.notes.length, p.observationCount);
      expect(data.notes.map((n) => n.code).toSet().length, data.notes.length);
      for (final r in data.rooms) {
        expect(data.byRoom.keys, containsAll(r.doors));
      }
      for (final n in data.notes) {
        expect(n.room.bounds.contains(n.planPoint), isTrue);
        expect(n.viewpoint.dx, inInclusiveRange(0, 1));
        expect(n.viewpoint.dy, inInclusiveRange(0, 1));
      }
    }
  });
  test(
    'same selection and focused location across matrix, filters, plan and tour',
    () async {
      final project = (await local.getProjects('ar')).projects.first;
      final c = ProjectCubit(local, project);
      await c.load('ar');
      final data = c.state.inspection!;
      expect(data.repairRate, 53);
      final n = data.notes.singleWhere((n) => n.code == 'N-020');
      final high = data.notes.singleWhere((n) => n.code == 'N-034');
      expect(high.outcome, Outcome.notfixed);
      expect(high.severity, Severity.high);
      final list = NotesCubit()..search('N-020');
      List<Observation> visible() => list.state.apply(data.notes, (s) => s);
      expect(visible().single, n);
      list.select(visible());
      list.resetFilters();
      expect(visible().single, n);
      list.search('');
      list.drillDown(high.room, high.specialty);
      expect(visible(), contains(high));
      list.filter('severity', 'high');
      expect(visible().every((x) => x.severity == Severity.high), isTrue);
      list.filter('building', high.room.building);
      expect(list.state.filters.containsKey('room'), isFalse);
      expect(list.state.filters.containsKey('floor'), isFalse);
      c.locate(n, ProjectTab.plan);
      expect(c.state.floorId, n.room.floorId);
      c.tab(ProjectTab.tour);
      expect(c.state.focus, n);
      c.filter(high.specialty);
      c.step(-1);
      expect(c.state.focus, c.state.sequence.last);
      c.step(1);
      expect(c.state.focus, c.state.sequence.first);
      expect(list.state.selected, {'N-020'});
      final report = Report(project, data, ReportType.selected, list.state);
      expect(report.notes.single, n);
      final html = reportHtml(report, '<script>', '2026', 'ar', (s) => s);
      expect(html, contains('dir="rtl"'));
      expect(html, contains('&lt;script&gt;'));
      expect(html, contains('N-020'));
      expect(html, isNot(contains('N-034')));
      expect(html, contains('window.print()'));
      final inspection = Report(
        project,
        data,
        ReportType.inspection,
        list.state,
      );
      expect(inspection.notes.any((n) => n.outcome == Outcome.fresh), isFalse);
      expect(inspection.showOutcome, isFalse);
      expect(
        Report(project, data, ReportType.confirmation, list.state).notes.length,
        38,
      );
      await list.close();
      await c.close();
    },
  );

  test(
    'MainCubit emits explicit Initial, Loading, Loaded and Error states',
    () async {
      final main = MainCubit(local, LoginRepo());
      expect(main.state, isA<MainInitial>());
      final states = <MainState>[];
      final sub = main.stream.listen(states.add);
      await main.load('ar');
      await Future<void>.delayed(Duration.zero);
      expect(states.map((s) => s.runtimeType), [MainLoading, MainLoaded]);
      await sub.cancel();
      await main.close();

      final failing = MainCubit(MainRepo(), LoginRepo());
      final failStates = <MainState>[];
      final failSub = failing.stream.listen(failStates.add);
      await failing.load('ar');
      await Future<void>.delayed(Duration.zero);
      expect(failStates.map((s) => s.runtimeType), [MainLoading, MainError]);
      await failSub.cancel();
      await failing.close();
    },
  );

  test(
    'ProjectCubit emits explicit Initial, Loading, Loaded and Error states',
    () async {
      final project = (await local.getProjects('ar')).projects.first;
      final cubit = ProjectCubit(local, project);
      expect(cubit.state, isA<ProjectInitial>());
      final states = <ProjectState>[];
      final sub = cubit.stream.listen(states.add);
      await cubit.load('ar');
      await Future<void>.delayed(Duration.zero);
      expect(states.map((s) => s.runtimeType), [ProjectLoading, ProjectLoaded]);
      await sub.cancel();
      await cubit.close();

      final failing = ProjectCubit(MainRepo(), project);
      final failStates = <ProjectState>[];
      final failSub = failing.stream.listen(failStates.add);
      await failing.load('ar');
      await Future<void>.delayed(Duration.zero);
      expect(failStates.map((s) => s.runtimeType), [
        ProjectLoading,
        ProjectError,
      ]);
      await failSub.cancel();
      await failing.close();
    },
  );

  test(
    'RequestCubit emits explicit Initial, Loading, Loaded, Success and Error states',
    () async {
      final account = LocalPortfolio();
      final portfolio = await account.getProjects('ar');
      final cubit = RequestCubit(LocalRequests(account), portfolio);
      expect(cubit.state, isA<RequestInitial>());
      final states = <RequestState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.load();
      await Future<void>.delayed(Duration.zero);
      expect(states.map((s) => s.runtimeType), [RequestLoading, RequestLoaded]);

      states.clear();
      cubit.edit('package', 'basic');
      await cubit.next('ar', packageLabel: 'الأساسية', purposeLabel: '');
      cubit.edit('city', 'الرياض');
      cubit.edit('email', 'owner@example.org');
      cubit.edit('area', 'small');
      cubit.edit('purpose', 'purchase');
      cubit.edit('floors', '2');
      await cubit.next('ar', packageLabel: 'الأساسية', purposeLabel: 'شراء');
      cubit.edit('payment', 'card');
      await Future<void>.delayed(Duration.zero);
      states.clear();
      await cubit.next('ar', packageLabel: 'الأساسية', purposeLabel: 'شراء');
      await Future<void>.delayed(Duration.zero);
      expect(states.map((s) => s.runtimeType), [
        RequestLoading,
        RequestSuccess,
      ]);
      await sub.cancel();
      await cubit.close();

      final failing = RequestCubit(RequestRepo(), portfolio);
      final failStates = <RequestState>[];
      final failSub = failing.stream.listen(failStates.add);
      await failing.load();
      await Future<void>.delayed(Duration.zero);
      expect(failStates.map((s) => s.runtimeType), [
        RequestLoading,
        RequestError,
      ]);
      await failSub.cancel();
      await failing.close();
    },
  );

  test(
    'LoginCubit emits explicit Loading, Error and Verified states',
    () async {
      final cubit = LoginCubit(InternalLogin(acceptAny: false));
      expect(cubit.state, isA<LoginPhoneEntry>());
      final states = <LoginState>[];
      final sub = cubit.stream.listen(states.add);

      await cubit.requestCode('123');
      await Future<void>.delayed(Duration.zero);
      expect(states.single, isA<LoginPhoneError>());

      states.clear();
      await cubit.requestCode(InternalLogin.phone);
      await Future<void>.delayed(Duration.zero);
      expect(states.map((s) => s.runtimeType), [
        LoginPhoneLoading,
        LoginCodeEntry,
      ]);

      states.clear();
      await cubit.verifyCode('0000');
      await Future<void>.delayed(Duration.zero);
      expect(states.map((s) => s.runtimeType), [
        LoginCodeLoading,
        LoginCodeError,
      ]);

      states.clear();
      await cubit.verifyCode(InternalLogin.code);
      await Future<void>.delayed(Duration.zero);
      expect(states.map((s) => s.runtimeType), [
        LoginCodeLoading,
        LoginVerified,
      ]);

      await sub.cancel();
      await cubit.close();
    },
  );
}
