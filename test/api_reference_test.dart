import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:eba_client/core/api/end_points.dart';
import 'package:eba_client/core/error/exceptions.dart';
import 'package:eba_client/features/inspection_request/cubit/request_cubit.dart';
import 'package:eba_client/features/inspection_request/cubit/request_state.dart';
import 'package:eba_client/features/inspection_request/data/model/inspection_order.dart';
import 'package:eba_client/features/main_screen/cubit/main_cubit.dart';
import 'package:eba_client/features/main_screen/data/model/inspection_project.dart';
import 'package:eba_client/features/notifications/data/notifications_repo.dart';
import 'package:eba_client/features/project/cubit/project_cubit.dart';
import 'package:eba_client/features/project/cubit/report.dart';
import 'package:eba_client/features/project/data/model/inspection.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/local_portfolio.dart';
import 'support/login.dart';

class _Requests extends LocalRequests {
  _Requests(super.account);
  int checks = 0;
  int submissions = 0;
  Quote? price;
  final status = Completer<OrderResult>();

  @override
  Future<Quote> quote({
    required String package,
    required List<Service> services,
    required int? area,
    required Quote estimate,
  }) async => price ?? (throw const ServerException());

  @override
  Future<OrderResult> submit(InspectionOrder order, String language) async {
    submissions++;
    expect(order.quote, same(price));
    return const OrderResult(PaymentStatus.pending, reference: 'order');
  }

  @override
  Future<OrderResult> paymentStatus(OrderResult previous, String language) {
    checks++;
    return status.future;
  }
}

class _Projects extends LocalPortfolio {
  final alerts = Completer<List<String>>();
  int requests = 0;

  @override
  Future<List<String>> getNotifications(String language) {
    requests++;
    return alerts.future;
  }

  @override
  Future<Inspection> getInspection(String projectId, String language) async {
    final data = await super.getInspection(projectId, language);
    return Inspection(rooms: data.rooms, notes: data.notes);
  }

  @override
  Future<List<Observation>> getReportArchive(
    String projectId,
    ReportVersion version,
    String language, {
    required bool confirmation,
  }) async {
    final data = await super.getInspection(projectId, language);
    return confirmation ? data.confirmationArchive! : data.inspectionArchive!;
  }

  @override
  Future<Uri?> getShareLink(String projectId) async =>
      Uri.parse('http://example.org');
}

void main() {
  test('no fake fixtures live inside lib and unconfigured repos throw', () {
    expect(Directory('lib/fake').existsSync(), isFalse);
    final notifications = NotificationsRepo();
    expect(
      notifications.getNotifications('ar'),
      throwsA(isA<ServerException>()),
    );
    expect(
      notifications.setReadStatus('id', isRead: true),
      throwsA(isA<ServerException>()),
    );
    expect(notifications.markAllAsRead(), throwsA(isA<ServerException>()));
  });

  test('HTML tracks every operation and its HTTP contract', () {
    final html = File('agents/api-reference.html').readAsStringSync();
    final json = html
        .split('<script id="inventory" type="application/json">')
        .last
        .split('</script>')
        .first;
    final rows = (jsonDecode(json) as List).cast<Map<String, dynamic>>();
    expect(
      rows.map((row) => row['id']),
      unorderedEquals(EndPoints.values.map((e) => e.name)),
    );
    for (final row in rows) {
      final endpoint = EndPoints.values.byName(row['id']);
      expect(row['path'], endpoint.path, reason: endpoint.name);
      expect(row['method'], endpoint.method, reason: endpoint.name);
      if (row['status'] == 'pending') {
        expect(endpoint.path, isNull);
        expect(endpoint.method, isNull);
        expect(() => endpoint.url, throwsA(isA<ServerException>()));
      } else {
        expect(row['status'], anyOf('legacy', 'done'));
        expect(endpoint.path, isNotEmpty);
        expect(endpoint.method, isNotEmpty);
      }
    }
  });

  final portfolio = LocalPortfolio();
  late _Requests requests;
  late RequestCubit cubit;
  Future<void> next() =>
      cubit.next('en', packageLabel: 'Basic', purposeLabel: 'Sale');

  Future<void> details() async {
    requests = _Requests(portfolio);
    cubit = RequestCubit(requests, await portfolio.getProjects('en'));
    addTearDown(cubit.close);
    await cubit.load();
    cubit.edit('package', 'basic');
    await next();
    cubit.edit('city', 'الرياض');
    cubit.edit('email', 'owner@example.org');
    cubit.edit('purpose', 'sale');
    cubit.edit('area', 'small');
    cubit.edit('floors', '1');
  }

  test(
    'failed review blocks payment and editing invalidates the quote',
    () async {
      await details();
      await next();
      expect(cubit.state.step, RequestStep.details);
      expect(cubit.state.errors['form'], 'service_unavailable');
      requests.price = const Quote(300, 300, 45);
      await next();
      expect(cubit.state.quote.total, 345);
      cubit.back();
      cubit.edit('area', 'large');
      cubit.edit('size', '401');
      cubit.edit('confirmed', 'yes');
      expect(cubit.state.reviewedQuote, isNull);
      requests.price = const Quote(300, 301, 45);
      await next();
      expect(cubit.state.quote.total, 346);
    },
  );

  for (final reference in ['order', 'another']) {
    test(
      'status refresh checks reference $reference without resubmitting',
      () async {
        await details();
        requests.price = const Quote(300, 300, 45);
        await next();
        cubit.edit('payment', 'card');
        await next();
        final pending = cubit.refreshPayment('en');
        await cubit.refreshPayment('en');
        await next();
        requests.status.complete(
          OrderResult(PaymentStatus.paid, reference: reference),
        );
        await pending;
        expect(requests.checks, 1);
        expect(requests.submissions, 1);
        expect(
          cubit.state.result!.status,
          reference == 'order' ? PaymentStatus.paid : PaymentStatus.pending,
        );
        expect(cubit.state.locked, isTrue);
        expect(cubit.state.busy, isFalse);
      },
    );
  }

  test('notification responses are discarded after logout', () async {
    final repo = _Projects();
    final main = MainCubit(repo, InternalLogin());
    addTearDown(main.close);
    await main.load('en');
    final first = main.loadNotifications('en');
    await main.loadNotifications('en');
    await main.logout();
    repo.alerts.complete(['old account']);
    expect(await first, isNull);
    expect(repo.requests, 1);
  });

  test(
    'approved archives load independently and unsafe links are rejected',
    () async {
      final repo = _Projects();
      final project = (await repo.getProjects('en')).projects.first;
      final cubit = ProjectCubit(repo, project);
      addTearDown(cubit.close);
      await cubit.load('en');
      final report = await cubit.loadArchive(ReportType.inspection, 'en');
      expect(report!.inspectionArchive, isNotEmpty);
      expect(report.confirmationArchive, isNull);
      expect(cubit.state.inspection!.inspectionArchive, isNull);
      expect(await cubit.shareLink(), isNull);
    },
  );
}
