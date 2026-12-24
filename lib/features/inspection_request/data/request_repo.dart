import 'package:flutter/foundation.dart' show debugPrint;

import '../../../core/api/base_api_consumer.dart';
import '../../../core/api/end_points.dart';
import '../../../core/error/exceptions.dart';
import 'model/inspection_order.dart';

class RequestRepo {
  RequestRepo({BaseApiConsumer? api}) : _api = api;

  static const _defaultTaxPercent = 15;
  final BaseApiConsumer? _api;

  Future<Catalog> catalog() async {
    final api = _api;
    if (api == null) throw EndPoints.catalog.unavailable;

    final packagesFuture = _tryFetchList(api, EndPoints.packagesUrl);
    final categoriesFuture = _tryFetchList(api, EndPoints.packageCategoriesUrl);
    final servicesFuture = _tryFetchList(api, EndPoints.servicesUrl);
    final purposesFuture = _tryFetchLookups(
      api,
      EndPoints.purposeExaminationsUrl,
      queryParameters: const {'page': 1},
      sortAscendingByIdWhenComplete: true,
    );
    final regionsFuture = _tryFetchLookups(
      api,
      EndPoints.regionsUrl,
      queryParameters: const {'per_page': 100, 'page': 1},
    );

    final packagesRaw = await packagesFuture;
    final categoriesRaw = await categoriesFuture;
    final servicesRaw = await servicesFuture;
    final purposesPage = await purposesFuture;
    final regionsPage = await regionsFuture;

    if (packagesRaw == null && servicesRaw == null) {
      throw const FetchDataException();
    }

    final packages = <InspectionPackage>[];
    final servicesByKey = <String, Service>{};
    final categoriesById = <int, LookupItem>{};

    for (final item in categoriesRaw ?? const <Map<String, dynamic>>[]) {
      final category = LookupItem.fromJson(item);
      if (category.id > 0) categoriesById[category.id] = category;
    }

    for (final item in servicesRaw ?? const <Map<String, dynamic>>[]) {
      final service = Service.fromJson(item);
      if (service.key.isNotEmpty) servicesByKey[service.key] = service;
    }

    for (final item in packagesRaw ?? const <Map<String, dynamic>>[]) {
      final pkg = InspectionPackage.fromJson(item);
      packages.add(pkg);
      if (pkg.categoryId != null) {
        categoriesById.putIfAbsent(
          pkg.categoryId!,
          () => LookupItem(
            id: pkg.categoryId!,
            nameAr: pkg.categoryNameAr,
            nameEn: pkg.categoryNameEn,
          ),
        );
      }
      final nested = item['services'];
      if (nested is List) {
        for (final raw in nested) {
          if (raw is! Map) continue;
          final map = raw is Map<String, dynamic>
              ? raw
              : Map<String, dynamic>.from(raw);
          final service = Service.fromJson(map);
          if (service.key.isNotEmpty) {
            servicesByKey.putIfAbsent(service.key, () => service);
          }
        }
      }
    }

    packages.sort((a, b) => (a.id ?? 1 << 30).compareTo(b.id ?? 1 << 30));

    final categories = categoriesById.values.toList()
      ..sort((a, b) => a.id.compareTo(b.id));

    final services = servicesByKey.values.toList()
      ..sort((a, b) => (a.id ?? 1 << 30).compareTo(b.id ?? 1 << 30));

    final regions = [...?regionsPage?.items]
      ..sort(
        (a, b) =>
            (a.nameAr ?? a.nameEn ?? '').compareTo(b.nameAr ?? b.nameEn ?? ''),
      );

    return Catalog(
      packages,
      services,
      const [],
      _defaultTaxPercent,
      categories: categories,
      purposes: purposesPage?.items ?? const [],
      purposesHasMore: purposesPage?.hasMore ?? false,
      regions: regions,
      regionsHasMore: regionsPage?.hasMore ?? false,
      supportsLocationLookups: true,
    );
  }

  Future<List<InspectionPackage>> getPackages({int? categoryId}) async {
    final api = _api;
    if (api == null) throw EndPoints.catalog.unavailable;
    final response = await api.get(
      EndPoints.packagesUrl,
      queryParameters: {'package_category_id': ?categoryId},
    );
    final packages = _extractList(
      response,
    ).map(InspectionPackage.fromJson).toList();
    packages.sort((a, b) => (a.id ?? 1 << 30).compareTo(b.id ?? 1 << 30));
    return packages;
  }

  Future<PaginatedResult<LookupItem>> getPurposeExaminations({
    int page = 1,
    String? search,
    String language = 'ar',
  }) async {
    final api = _api;
    if (api == null) throw EndPoints.purposeExaminations.unavailable;
    final term = search?.trim() ?? '';
    final response = await api.get(
      EndPoints.purposeExaminationsUrl,
      queryParameters: {
        'page': page,
        if (term.isNotEmpty) (language == 'ar' ? 'name_ar' : 'name_en'): term,
      },
    );
    return _parsePaginatedLookups(
      response,
      page,
      sortAscendingByIdWhenComplete: true,
    );
  }

  Future<PaginatedResult<LookupItem>> getCountries({int page = 1}) async {
    final api = _api;
    if (api == null) throw EndPoints.countries.unavailable;
    final response = await api.get(
      EndPoints.countriesUrl,
      queryParameters: {'page': page},
    );
    return _parsePaginatedLookups(response, page);
  }

  Future<PaginatedResult<LookupItem>> getRegions({
    int page = 1,
    int? countryId,
    String? search,
  }) async {
    final api = _api;
    if (api == null) throw EndPoints.regions.unavailable;
    final term = search?.trim() ?? '';
    final response = await api.get(
      EndPoints.regionsUrl,
      queryParameters: {
        'per_page': 100,
        'page': page,
        'country_id': ?countryId,
        if (term.isNotEmpty) 'name': term,
      },
    );
    final result = _parsePaginatedLookups(response, page);
    final sorted = [...result.items]
      ..sort(
        (a, b) =>
            (a.nameAr ?? a.nameEn ?? '').compareTo(b.nameAr ?? b.nameEn ?? ''),
      );
    return PaginatedResult(
      items: sorted,
      currentPage: result.currentPage,
      lastPage: result.lastPage,
      total: result.total,
      hasNextLink: result.hasNextLink,
    );
  }

  Future<PaginatedResult<LookupItem>> getCities({
    int page = 1,
    int? regionId,
    String? search,
    String language = 'ar',
  }) async {
    final api = _api;
    if (api == null) throw EndPoints.cities.unavailable;
    final term = search?.trim() ?? '';
    final response = await api.get(
      EndPoints.citiesUrl,
      queryParameters: {
        'per_page': 50,
        'page': page,
        'region_id': ?regionId,
        if (term.isNotEmpty) 'name': term,
      },
    );
    return _parsePaginatedLookups(response, page);
  }

  Future<PaginatedResult<LookupItem>> getDistricts({
    int page = 1,
    int? cityId,
    int? regionId,
    String? search,
  }) async {
    final api = _api;
    if (api == null) throw EndPoints.districts.unavailable;
    final term = search?.trim() ?? '';
    final response = await api.get(
      EndPoints.districtsUrl,
      queryParameters: {
        'per_page': 50,
        'page': page,
        'city_id': ?cityId,
        'region_id': ?regionId,
        if (term.isNotEmpty) 'name': term,
      },
    );
    return _parsePaginatedLookups(response, page);
  }

  Future<RegistrationQuotation> registerProject({
    required String? packageId,
    required List<int> serviceIds,
    required String ownerName,
    required String ownerPhone,
    required String ownerEmail,
    required int districtId,
    required int purposeExaminationId,
    required String? otherPurposeExamination,
    required int numberOfFloors,
    required num area,
  }) async {
    final api = _api;
    if (api == null) throw EndPoints.submitOrder.unavailable;

    final response = await api.post(
      EndPoints.submitOrder.url,
      body: {
        'package_id': packageId,
        'service_ids': serviceIds,
        'owner_name': ownerName,
        'owner_phone': ownerPhone,
        'owner_email': ownerEmail,
        'district_id': districtId,
        'purpose_examination_id': purposeExaminationId,
        'other_purpose_examination': otherPurposeExamination,
        'number_of_floors': numberOfFloors,
        'area': area,
      },
    );

    if (response is! Map || response['success'] == false) {
      throw FetchDataException(
        response is Map ? response['message']?.toString() : null,
      );
    }

    final map = response is Map<String, dynamic>
        ? response
        : Map<String, dynamic>.from(response);
    final quotation = RegistrationQuotation.fromJson(map);
    if (quotation.paymentLink.isEmpty) {
      throw FetchDataException(quotation.message);
    }
    return quotation;
  }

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

  Future<List<Map<String, dynamic>>?> _tryFetchList(
    BaseApiConsumer api,
    String url,
  ) async {
    try {
      final response = await api.get(url);
      return _extractList(response);
    } on ServerException catch (error) {
      debugPrint('Catalog fetch failed for $url: ${error.message}');
      return null;
    }
  }

  Future<PaginatedResult<LookupItem>?> _tryFetchLookups(
    BaseApiConsumer api,
    String url, {
    Map<String, dynamic>? queryParameters,
    bool sortAscendingByIdWhenComplete = false,
  }) async {
    try {
      final response = await api.get(url, queryParameters: queryParameters);
      return _parsePaginatedLookups(
        response,
        1,
        sortAscendingByIdWhenComplete: sortAscendingByIdWhenComplete,
      );
    } on ServerException catch (error) {
      debugPrint('Lookup fetch failed for $url: ${error.message}');
      return null;
    }
  }

  PaginatedResult<LookupItem> _parsePaginatedLookups(
    dynamic response,
    int requestedPage, {
    bool sortAscendingByIdWhenComplete = false,
  }) {
    final rawItems = _extractList(response);
    final items = rawItems
        .map(LookupItem.fromJson)
        .where((item) => item.id > 0)
        .toList();

    final map = response as Map;
    final meta = map['meta'] is Map ? map['meta'] as Map : null;
    final links = map['links'] is Map ? map['links'] as Map : null;
    final currentPage = _toInt(meta?['current_page']) ?? requestedPage;
    final lastPage = _toInt(meta?['last_page']) ?? currentPage;
    final total = _toInt(meta?['total']) ?? items.length;
    final nextLink = links?['next']?.toString().trim();
    final hasNextLink = nextLink != null && nextLink.isNotEmpty;

    if (sortAscendingByIdWhenComplete && currentPage == 1 && lastPage <= 1) {
      items.sort((a, b) => a.id.compareTo(b.id));
    }

    return PaginatedResult(
      items: items,
      currentPage: currentPage,
      lastPage: lastPage,
      total: total,
      hasNextLink: hasNextLink,
    );
  }

  List<Map<String, dynamic>> _extractList(dynamic response) {
    if (response is! Map || response['success'] == false) {
      throw FetchDataException(
        response is Map ? response['message']?.toString() : null,
      );
    }
    final data = response['data'];
    if (data is! List) {
      throw const FetchDataException();
    }
    return data
        .whereType<Map>()
        .map(
          (item) => item is Map<String, dynamic>
              ? item
              : Map<String, dynamic>.from(item),
        )
        .toList();
  }

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value.trim());
    return null;
  }
}
