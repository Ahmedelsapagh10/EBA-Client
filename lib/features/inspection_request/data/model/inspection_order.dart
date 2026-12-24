import 'package:eba_client/features/main_screen/data/model/inspection_project.dart';

enum PaymentMethod { card, stc, sadad }

enum PaymentStatus { paid, due, pending, cancelled, failed }

class LookupItem {
  const LookupItem({required this.id, this.nameAr, this.nameEn});

  final int id;
  final String? nameAr;
  final String? nameEn;

  String localizedName(String language) =>
      (language == 'ar' ? (nameAr ?? nameEn) : (nameEn ?? nameAr)) ?? '#$id';

  bool get isOther {
    final en = nameEn?.trim().toLowerCase();
    final ar = nameAr?.trim();
    return en == 'other' || ar == 'أخرى' || ar == 'اخرى';
  }

  factory LookupItem.fromJson(Map<String, dynamic> json) {
    final fallback = _cleanText(json['name']) ?? _cleanText(json['title']);
    return LookupItem(
      id: _parseInt(json['id']) ?? 0,
      nameAr: _cleanText(json['name_ar']) ?? fallback,
      nameEn: _cleanText(json['name_en']) ?? fallback,
    );
  }
}

class PaginatedResult<T> {
  const PaginatedResult({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    this.hasNextLink = false,
  });

  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool hasNextLink;

  bool get hasMore => currentPage < lastPage || hasNextLink;
}

class Service {
  const Service(
    this.key,
    this.riyals, {
    this.extra = false,
    this.id,
    this.nameAr,
    this.nameEn,
    this.icon,
  });

  final int? id;
  final String key;
  final int riyals;
  final bool extra;
  final String? nameAr;
  final String? nameEn;
  final String? icon;

  bool get isVisual => key == 'visual' || id == 1;
  bool get requiresVisual =>
      key == 'defectsCost' || id == 9 || key == 'structReview' || id == 18;
  bool get isFixedPrice => key == 'verificationVisit' || id == 19;
  bool get isAsBuilt => key == 'asBuilt' || id == 16;

  String? localizedName(String language) =>
      language == 'ar' ? (nameAr ?? nameEn) : (nameEn ?? nameAr);

  factory Service.fromJson(Map<String, dynamic> json) {
    final id = _parseInt(json['id']);
    final key = _cleanText(json['key']) ?? id?.toString() ?? '';
    return Service(
      key,
      _parseInt(json['price']) ?? 0,
      extra: _parseBool(json['is_additional']),
      id: id,
      nameAr: _cleanText(json['name_ar']),
      nameEn: _cleanText(json['name_en']),
      icon: _parseHttpUrl(json['icon']),
    );
  }
}

class InspectionPackage {
  const InspectionPackage(
    this.key,
    this.riyals,
    this.included, {
    this.id,
    this.nameAr,
    this.nameEn,
    this.descriptionAr,
    this.descriptionEn,
    this.extraRate,
    this.categoryId,
    this.categoryNameAr,
    this.categoryNameEn,
  });

  final int? id;
  final String key;
  final int riyals;
  final Set<String> included;
  final String? nameAr;
  final String? nameEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final double? extraRate;
  final int? categoryId;
  final String? categoryNameAr;
  final String? categoryNameEn;

  String? localizedName(String language) =>
      language == 'ar' ? (nameAr ?? nameEn) : (nameEn ?? nameAr);

  String? localizedDescription(String language) => language == 'ar'
      ? (descriptionAr ?? descriptionEn)
      : (descriptionEn ?? descriptionAr);

  String? localizedCategory(String language) => language == 'ar'
      ? (categoryNameAr ?? categoryNameEn)
      : (categoryNameEn ?? categoryNameAr);

  factory InspectionPackage.fromJson(Map<String, dynamic> json) {
    final id = _parseInt(json['id']);
    final key =
        id?.toString() ??
        _cleanText(json['name_en'])?.toLowerCase() ??
        _cleanText(json['name_ar']) ??
        '';
    final rawServices = json['services'];
    final included = <String>{};
    if (rawServices is List) {
      for (final item in rawServices) {
        final map = _asMap(item);
        if (map == null) continue;
        final serviceKey =
            _cleanText(map['key']) ?? _parseInt(map['id'])?.toString();
        if (serviceKey != null) included.add(serviceKey);
      }
    }
    final category = _asMap(json['package_category']);
    return InspectionPackage(
      key,
      _parseInt(json['price']) ?? 0,
      included,
      id: id,
      nameAr: _cleanText(json['name_ar']),
      nameEn: _cleanText(json['name_en']),
      descriptionAr: _cleanText(json['description_ar']),
      descriptionEn: _cleanText(json['description_en']),
      extraRate: _parseDouble(json['extra_rate']),
      categoryId: _parseInt(category?['id']),
      categoryNameAr: _cleanText(category?['name_ar']),
      categoryNameEn: _cleanText(category?['name_en']),
    );
  }
}

class RegistrationQuotation {
  const RegistrationQuotation({
    required this.uuid,
    required this.quotationCost,
    required this.paymentLink,
    this.quotationNo,
    this.projectCost,
    this.quotationDate,
    this.paymentStatus,
    this.owner,
    this.ownerPhone,
    this.ownerEmail,
    this.message,
  });

  final int? quotationNo;
  final String uuid;
  final double quotationCost;
  final double? projectCost;
  final String? quotationDate;
  final String? paymentStatus;
  final String? owner;
  final String? ownerPhone;
  final String? ownerEmail;
  final String paymentLink;
  final String? message;

  int get quotationCostHalalas => (quotationCost * 100).round();

  String get referenceLabel => quotationNo != null ? '#$quotationNo' : uuid;

  factory RegistrationQuotation.fromJson(Map<String, dynamic> response) {
    final quotation = _asMap(response['quotation']) ?? response;
    return RegistrationQuotation(
      quotationNo: _parseInt(quotation['quotation_no']),
      uuid: _cleanText(quotation['uuid']) ?? '',
      quotationCost: _parseDouble(quotation['quotation_cost']) ?? 0,
      projectCost: _parseDouble(quotation['project_cost']),
      quotationDate: _cleanText(quotation['quotation_date']),
      paymentStatus: _cleanText(quotation['payment_status']),
      owner: _cleanText(quotation['owner']),
      ownerPhone: _cleanText(quotation['owner_phone']),
      ownerEmail: _cleanText(quotation['owner_email']),
      paymentLink: _parseHttpUrl(quotation['payment_link']) ?? '',
      message: _cleanText(response['data']),
    );
  }
}

class Catalog {
  const Catalog(
    this.packages,
    this.services,
    this.cities,
    this.taxPercent, {
    this.categories = const [],
    this.purposes = const [],
    this.purposesHasMore = false,
    this.regions = const [],
    this.regionsHasMore = false,
    this.supportsLocationLookups = false,
  });

  final List<InspectionPackage> packages;
  final List<Service> services;
  final List<String> cities;
  final int taxPercent;
  final List<LookupItem> categories;
  final List<LookupItem> purposes;
  final bool purposesHasMore;
  final List<LookupItem> regions;
  final bool regionsHasMore;
  final bool supportsLocationLookups;

  Catalog copyWith({List<InspectionPackage>? packages}) => Catalog(
    packages ?? this.packages,
    services,
    cities,
    taxPercent,
    categories: categories,
    purposes: purposes,
    purposesHasMore: purposesHasMore,
    regions: regions,
    regionsHasMore: regionsHasMore,
    supportsLocationLookups: supportsLocationLookups,
  );
}

class Quote {
  const Quote(this.base, this.subtotal, this.tax);
  final int base, subtotal, tax;
  int get total => subtotal + tax;

  // Currency values are halalas. Round the adjusted subtotal and tax once each.
  static Quote calculate(int riyals, int area, int taxPercent) {
    final base = riyals * 100;
    final subtotal = area <= 400 ? base : (base * area + 200) ~/ 400;
    return Quote(base, subtotal, (subtotal * taxPercent + 50) ~/ 100);
  }

  /// Exact pre-registration server pricing rule (in halalas):
  /// - Base area is up to 400 m².
  /// - Package > 400 m²: floor(price + extra_rate * (area - 400)).
  /// - Service > 400 m²:
  ///   - verificationVisit (id 19): fixed price regardless of area.
  ///   - asBuilt (id 16): floor(price + 17 * (area - 400)).
  ///   - others: floor(price + (price / 400) * (area - 400)).
  /// - VAT: floor(subtotal * taxPercent / 100).
  static Quote calculateReal({
    InspectionPackage? package,
    required List<Service> services,
    required int area,
    int taxPercent = 15,
  }) {
    final extraArea = area > 400 ? area - 400 : 0;
    var baseRiyals = 0;
    var subtotalRiyals = 0;

    if (package != null) {
      baseRiyals += package.riyals;
      if (extraArea == 0) {
        subtotalRiyals += package.riyals;
      } else {
        final rate = package.extraRate ?? (package.riyals / 400.0);
        subtotalRiyals += (package.riyals + rate * extraArea).floor();
      }
    }

    for (final service in services) {
      baseRiyals += service.riyals;
      subtotalRiyals += serviceAdjustedRiyals(service, area);
    }

    final vatRiyals = (subtotalRiyals * taxPercent / 100.0).floor();
    return Quote(baseRiyals * 100, subtotalRiyals * 100, vatRiyals * 100);
  }

  static int serviceAdjustedRiyals(Service service, int area) {
    final extraArea = area > 400 ? area - 400 : 0;
    if (extraArea == 0 || service.isFixedPrice) return service.riyals;
    if (service.isAsBuilt) {
      return (service.riyals + 17 * extraArea).floor();
    }
    return (service.riyals + (service.riyals / 400.0) * extraArea).floor();
  }
}

class InspectionOrder {
  const InspectionOrder({
    required this.package,
    required this.services,
    required this.fields,
    required this.quote,
    required this.payment,
    required this.taxInvoice,
    required this.largeArea,
  });
  final String package;
  final List<Service> services;
  final Map<String, String> fields;
  final Quote quote;
  final PaymentMethod payment;
  final bool taxInvoice, largeArea;
}

class OrderResult {
  const OrderResult(
    this.status, {
    this.reference,
    this.project,
    this.paymentNumber,
    this.biller,
    this.billerCode,
    this.quotation,
  });
  final PaymentStatus status;
  final String? reference, paymentNumber, biller, billerCode;
  final InspectionProject? project;
  final RegistrationQuotation? quotation;
  bool get accepted =>
      status == PaymentStatus.paid || status == PaymentStatus.due;
}

Map<String, dynamic>? _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}

String? _cleanText(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text;
}

String? _parseHttpUrl(dynamic value) {
  final text = _cleanText(value);
  if (text == null) return null;
  final uri = Uri.tryParse(text);
  if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
    return null;
  }
  return uri.host.isEmpty ? null : text;
}

int? _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

double? _parseDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}

bool _parseBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.trim().toLowerCase();
    return normalized == '1' || normalized == 'true';
  }
  return false;
}
