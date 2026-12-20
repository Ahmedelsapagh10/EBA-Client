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

class RequestState {
  const RequestState({
    this.catalog,
    this.step = RequestStep.package,
    this.values = const {},
    this.custom = const {},
    this.errors = const {},
    this.busy = false,
    this.result,
    this.reviewedQuote,
  });
  final Catalog? catalog;
  final RequestStep step;
  final Map<String, String> values, errors;
  final Set<String> custom;
  final bool busy;
  final OrderResult? result;
  final Quote? reviewedQuote;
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

  RequestState update({
    Catalog? catalog,
    RequestStep? step,
    Map<String, String>? values,
    Set<String>? custom,
    Map<String, String> errors = const {},
    bool busy = false,
    OrderResult? result,
    Quote? reviewedQuote,
  }) => RequestState(
    catalog: catalog ?? this.catalog,
    step: step ?? this.step,
    values: values ?? this.values,
    custom: custom ?? this.custom,
    errors: errors,
    busy: busy,
    result: result,
    reviewedQuote: switch (step ?? this.step) {
      RequestStep.payment ||
      RequestStep.receipt => reviewedQuote ?? this.reviewedQuote,
      _ => null,
    },
  );
}
