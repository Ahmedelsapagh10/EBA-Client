import '../data/model/inspection_order.dart';

enum RequestStep { package, details, payment, receipt }

const purposes = [
  'purchase',
  'handover',
  'sale',
  'seller',
  'defects',
  'routine',
  'other',
];

const billingFields = [
  'business',
  'vat',
  'short_address',
  'building_number',
  'street',
  'district',
  'postal',
];

Quote? _resolveReviewedQuote(
  RequestStep step,
  Quote? reviewedQuote,
  Quote? fallback,
) => switch (step) {
  RequestStep.payment || RequestStep.receipt => reviewedQuote ?? fallback,
  _ => null,
};

abstract class RequestState {
  const RequestState({
    this.catalog,
    this.step = RequestStep.package,
    this.values = const {},
    this.custom = const {},
    this.errors = const {},
    this.result,
    this.reviewedQuote,
  });

  final Catalog? catalog;
  final RequestStep step;
  final Map<String, String> values;
  final Map<String, String> errors;
  final Set<String> custom;
  final OrderResult? result;
  final Quote? reviewedQuote;

  bool get busy => this is RequestLoading;

  String value(String key) => values[key] ?? '';
  String get package => value('package');
  bool get large => value('area') == 'large';
  bool get taxInvoice => value('invoice') == 'tax_invoice';
  bool get sadad => value('payment') == 'sadad';

  bool get canRefreshPayment =>
      step == RequestStep.receipt &&
      result?.reference?.trim().isNotEmpty == true &&
      (result?.status == PaymentStatus.pending ||
          result?.status == PaymentStatus.due);

  bool get locked =>
      busy ||
      result?.status == PaymentStatus.pending ||
      step == RequestStep.receipt;

  InspectionPackage? get bundle =>
      catalog?.packages.where((p) => p.key == package).firstOrNull;

  List<Service> get included {
    final keys = package == 'custom' ? custom : bundle?.included;
    return catalog?.services
            .where((s) => keys?.contains(s.key) ?? false)
            .toList() ??
        [];
  }

  Quote get quote =>
      reviewedQuote ??
      Quote.calculate(
        bundle?.riyals ?? included.fold<int>(0, (sum, s) => sum + s.riyals),
        large ? int.tryParse(value('size')) ?? 0 : 0,
        catalog?.taxPercent ?? 0,
      );
}

class RequestInitial extends RequestState {
  const RequestInitial({super.values = const {}});
}

class RequestLoading extends RequestState {
  RequestLoading.from(RequestState current, {super.result})
    : super(
        catalog: current.catalog,
        step: current.step,
        values: current.values,
        custom: current.custom,
        reviewedQuote: current.reviewedQuote,
      );
}

class RequestLoaded extends RequestState {
  RequestLoaded.from(
    RequestState current, {
    Catalog? catalog,
    RequestStep? step,
    Map<String, String>? values,
    Set<String>? custom,
    super.errors = const {},
    super.result,
    Quote? reviewedQuote,
  }) : super(
         catalog: catalog ?? current.catalog,
         step: step ?? current.step,
         values: values ?? current.values,
         custom: custom ?? current.custom,
         reviewedQuote: _resolveReviewedQuote(
           step ?? current.step,
           reviewedQuote,
           current.reviewedQuote,
         ),
       );
}

class RequestSuccess extends RequestState {
  RequestSuccess.from(
    RequestState current, {
    RequestStep? step,
    Map<String, String>? values,
    required OrderResult super.result,
    Quote? reviewedQuote,
  }) : super(
         catalog: current.catalog,
         step: step ?? current.step,
         values: values ?? current.values,
         custom: current.custom,
         reviewedQuote: _resolveReviewedQuote(
           step ?? current.step,
           reviewedQuote,
           current.reviewedQuote,
         ),
       );
}

class RequestError extends RequestState {
  RequestError.from(RequestState current, {required super.errors, super.result})
    : super(
        catalog: current.catalog,
        step: current.step,
        values: current.values,
        custom: current.custom,
        reviewedQuote: current.reviewedQuote,
      );
}
