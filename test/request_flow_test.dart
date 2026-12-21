import 'package:eba_client/features/inspection_request/cubit/request_cubit.dart';
import 'package:eba_client/features/inspection_request/cubit/request_state.dart';
import 'package:eba_client/features/inspection_request/data/model/inspection_order.dart';
import 'package:eba_client/features/main_screen/data/model/inspection_project.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eba_client/fake/local_portfolio.dart';

void main() {
  late RequestCubit cubit;
  late LocalPortfolio portfolio;
  Future<void> start([String scenario = '']) async {
    portfolio = LocalPortfolio();
    cubit = RequestCubit(
      LocalRequests(portfolio, paymentScenario: scenario),
      await portfolio.getProjects('ar'),
    );
    addTearDown(cubit.close);
    await cubit.load();
  }

  Future<void> next() =>
      cubit.next('ar', packageLabel: 'الباقة', purposeLabel: 'شراء');
  void details() {
    cubit.edit('city', 'الرياض');
    cubit.edit('email', 'owner@example.org');
    cubit.edit('area', 'small');
    cubit.edit('purpose', 'purchase');
    cubit.edit('floors', '2');
  }

  test('400 square metre boundary and tax are rounded to halalas', () {
    final comprehensive = Quote.calculate(3000, 600, 15);
    expect(comprehensive.subtotal, 450000);
    expect(comprehensive.total, 517500);
    expect(Quote.calculate(810, 400, 15).total, 93150);
    final adjusted = Quote.calculate(810, 401, 15);
    expect(adjusted.subtotal, 81203);
    expect(adjusted.tax, 12180);
  });
  test('custom selection, conditional area, reason and tax invoice', () async {
    await start();
    cubit.edit('package', 'custom');
    await next();
    expect(cubit.state.errors['package'], 'choose_service');
    cubit.toggle('visual');
    cubit.toggle('cost');
    expect(cubit.state.quote.base, 80000);
    await next();
    details();
    cubit.edit('purpose', 'other');
    cubit.edit('area', 'large');
    cubit.edit('size', '400');
    await next();
    expect(
      cubit.state.errors.keys,
      containsAll(['reason', 'size', 'confirmed']),
    );
    cubit.edit('reason', 'Inspection');
    cubit.edit('size', '401');
    cubit.edit('confirmed', 'yes');
    cubit.back();
    cubit.edit('package', 'basic');
    await next();
    expect(cubit.state.value('size'), '401');
    await next();
    expect(cubit.state.step, RequestStep.payment);
    cubit.edit('invoice', 'tax_invoice');
    cubit.edit('payment', 'sadad');
    cubit.edit('national_id', '123');
    await next();
    expect(
      cubit.state.errors.keys,
      containsAll([...billingFields, 'national_id']),
    );
    cubit.edit('invoice', 'simple_invoice');
    cubit.edit('national_id', '1234567890');
    await Future.wait([next(), next()]);
    expect(cubit.state.result!.status, PaymentStatus.due);
    expect(cubit.state.result!.paymentNumber, isNotNull);
    expect(cubit.state.values.containsKey('national_id'), isFalse);
    expect(portfolio.orders.single.status, InspectionStatus.requested);
    expect(portfolio.orders.single.inspectionDate, isNull);
    await next();
    expect(portfolio.orders.length, 1);
  });
  for (final outcome in [
    PaymentStatus.paid,
    PaymentStatus.failed,
    PaymentStatus.cancelled,
    PaymentStatus.pending,
  ]) {
    test('$outcome keeps receipt and portfolio consistent', () async {
      await start(outcome == PaymentStatus.paid ? '' : outcome.name);
      cubit.edit('package', 'advanced');
      await next();
      details();
      await next();
      cubit.edit('payment', 'card');
      await next();
      expect(cubit.state.result!.status, outcome);
      expect(
        cubit.state.locked,
        outcome == PaymentStatus.paid || outcome == PaymentStatus.pending,
      );
      expect(portfolio.orders.length, outcome == PaymentStatus.paid ? 1 : 0);
    });
  }
}
