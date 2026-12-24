import '../data/model/inspection_order.dart';

enum RequestStep { package, details, addons, payment, receipt }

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

const _keepValue = Object();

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
    this.addons = const {},
    this.errors = const {},
    this.result,
    this.reviewedQuote,
    this.selectedCategoryId,
    this.quotation,
    this.quotationFingerprint,
  });

  final Catalog? catalog;
  final RequestStep step;
  final Map<String, String> values;
  final Map<String, String> errors;
  final Set<String> custom;
  final Set<String> addons;
  final OrderResult? result;
  final Quote? reviewedQuote;
  final int? selectedCategoryId;
  final RegistrationQuotation? quotation;
  final String? quotationFingerprint;

  bool get busy => this is RequestLoading;

  String value(String key) => values[key] ?? '';
  String get package => value('package');
  bool get isCustom => package == 'custom';
  bool get large => value('area') == 'large';
  bool get taxInvoice => value('invoice') == 'tax_invoice';
  bool get sadad => value('payment') == 'sadad';
  bool get usesLocationLookups => catalog?.supportsLocationLookups == true;
  bool get isOtherPurpose =>
      value('purpose') == 'other' || value('purpose_is_other') == 'true';

  int? get selectedRegionId => int.tryParse(value('region_id'));
  int? get selectedCityId => int.tryParse(value('city_id'));
  int? get selectedDistrictId => int.tryParse(value('district_id'));
  int? get selectedPurposeId => int.tryParse(value('purpose'));

  int get effectiveArea =>
      large ? (int.tryParse(value('size').trim()) ?? 400) : 400;

  List<InspectionPackage> get visiblePackages {
    final all = catalog?.packages ?? const <InspectionPackage>[];
    final categoryId = selectedCategoryId;
    if (categoryId == null) return all;
    return all.where((p) => p.categoryId == categoryId).toList();
  }

  List<Service> get additionalServices =>
      catalog?.services.where((s) => s.extra).toList() ?? const [];

  List<Service> get selectedAddons =>
      catalog?.services
          .where((s) => s.extra && addons.contains(s.key))
          .toList() ??
      const [];

  bool get hasAddonsStep =>
      usesLocationLookups && !isCustom && additionalServices.isNotEmpty;

  List<RequestStep> get visibleSteps => [
    RequestStep.package,
    RequestStep.details,
    if (hasAddonsStep) RequestStep.addons,
    RequestStep.payment,
    RequestStep.receipt,
  ];

  bool get visualLocked =>
      isCustom &&
      (catalog?.services.any(
            (s) => custom.contains(s.key) && s.requiresVisual,
          ) ??
          false);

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
    final keys = isCustom ? custom : bundle?.included;
    return catalog?.services
            .where((s) => keys?.contains(s.key) ?? false)
            .toList() ??
        [];
  }

  Quote get quote {
    if (reviewedQuote != null) return reviewedQuote!;
    if (usesLocationLookups) {
      return Quote.calculateReal(
        package: isCustom ? null : bundle,
        services: isCustom ? included : selectedAddons,
        area: effectiveArea,
        taxPercent: catalog?.taxPercent ?? 15,
      );
    }
    return Quote.calculate(
      bundle?.riyals ?? included.fold<int>(0, (sum, s) => sum + s.riyals),
      large ? int.tryParse(value('size')) ?? 0 : 0,
      catalog?.taxPercent ?? 0,
    );
  }

  int get payableTotalHalalas => quotation?.quotationCostHalalas ?? quote.total;
}

class RequestInitial extends RequestState {
  const RequestInitial({super.values = const {}});
}

class RequestLoading extends RequestState {
  RequestLoading.from(
    RequestState current, {
    super.result,
    Object? selectedCategoryId = _keepValue,
  }) : super(
         catalog: current.catalog,
         step: current.step,
         values: current.values,
         custom: current.custom,
         addons: current.addons,
         reviewedQuote: current.reviewedQuote,
         selectedCategoryId: identical(selectedCategoryId, _keepValue)
             ? current.selectedCategoryId
             : selectedCategoryId as int?,
         quotation: current.quotation,
         quotationFingerprint: current.quotationFingerprint,
       );
}

class RequestLoaded extends RequestState {
  RequestLoaded.from(
    RequestState current, {
    Catalog? catalog,
    RequestStep? step,
    Map<String, String>? values,
    Set<String>? custom,
    Set<String>? addons,
    super.errors = const {},
    super.result,
    Quote? reviewedQuote,
    Object? selectedCategoryId = _keepValue,
    Object? quotation = _keepValue,
    Object? quotationFingerprint = _keepValue,
  }) : super(
         catalog: catalog ?? current.catalog,
         step: step ?? current.step,
         values: values ?? current.values,
         custom: custom ?? current.custom,
         addons: addons ?? current.addons,
         reviewedQuote: _resolveReviewedQuote(
           step ?? current.step,
           reviewedQuote,
           current.reviewedQuote,
         ),
         selectedCategoryId: identical(selectedCategoryId, _keepValue)
             ? current.selectedCategoryId
             : selectedCategoryId as int?,
         quotation: identical(quotation, _keepValue)
             ? current.quotation
             : quotation as RegistrationQuotation?,
         quotationFingerprint: identical(quotationFingerprint, _keepValue)
             ? current.quotationFingerprint
             : quotationFingerprint as String?,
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
         addons: current.addons,
         reviewedQuote: _resolveReviewedQuote(
           step ?? current.step,
           reviewedQuote,
           current.reviewedQuote,
         ),
         selectedCategoryId: current.selectedCategoryId,
         quotation: current.quotation,
         quotationFingerprint: current.quotationFingerprint,
       );
}

class RequestError extends RequestState {
  RequestError.from(
    RequestState current, {
    required super.errors,
    super.result,
    RequestStep? step,
  }) : super(
         catalog: current.catalog,
         step: step ?? current.step,
         values: current.values,
         custom: current.custom,
         addons: current.addons,
         reviewedQuote: current.reviewedQuote,
         selectedCategoryId: current.selectedCategoryId,
         quotation: current.quotation,
         quotationFingerprint: current.quotationFingerprint,
       );
}
