import '../../../core/api/end_points.dart';
import 'model/inspection_order.dart';

class RequestRepo {
  Future<Catalog> catalog() async => throw EndPoints.catalog.unavailable;

  Future<Quote> quote({
    required String package,
    required List<Service> services,
    required int? area,
    required Quote estimate,
  }) async => throw EndPoints.quote.unavailable;

  Future<OrderResult> paymentStatus(
    OrderResult previous,
    String language,
  ) async => throw EndPoints.paymentStatus.unavailable;

  Future<OrderResult> submit(InspectionOrder order, String language) async =>
      throw EndPoints.submitOrder.unavailable;
}
