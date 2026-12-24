import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/error/exceptions.dart';
import '../../main_screen/data/model/inspection_project.dart';
import '../data/model/inspection_order.dart';
import '../data/request_repo.dart';
import 'request_state.dart';

class RequestCubit extends Cubit<RequestState> {
  RequestCubit(this._repo, Portfolio portfolio)
    : super(
        RequestInitial(
          values: {
            'name': portfolio.name,
            'phone': portfolio.phone,
            'invoice': 'simple_invoice',
          },
        ),
      );

  final RequestRepo _repo;
  int _categoryGeneration = 0;
  final Set<int> _fetchedCategoryIds = {};

  static final _saudiPhonePattern = RegExp(
    r'^(?:0?5\d{8}|0(?:11|12|13|14|16|17)\d{7}|9200\d{5,6}|800\d{7})$',
  );

  static String? normalizeSaudiPhone(String raw) {
    final ascii = raw.replaceAllMapped(RegExp(r'[٠-٩۰-۹]'), (match) {
      final code = match[0]!.codeUnitAt(0);
      return (code >= 0x06F0 ? code - 0x06F0 : code - 0x0660).toString();
    });
    var cleaned = ascii.replaceAll(RegExp(r'[\s.\-()]'), '');
    if (cleaned.startsWith('+966')) {
      cleaned = cleaned.substring(4);
    } else if (cleaned.startsWith('00966')) {
      cleaned = cleaned.substring(5);
    } else if (cleaned.startsWith('966') && cleaned.length >= 12) {
      cleaned = cleaned.substring(3);
    }
    if (!_saudiPhonePattern.hasMatch(cleaned)) return null;
    if (cleaned.length == 9 && cleaned.startsWith('5')) {
      return '0$cleaned';
    }
    return cleaned;
  }

  Future<void> load() async {
    if (state.locked || state.catalog != null) return;
    emit(RequestLoading.from(state));
    try {
      final catalog = await _repo.catalog();
      if (isClosed) return;
      final defaultCategoryId = catalog.categories.isNotEmpty
          ? catalog.categories.first.id
          : null;
      emit(
        RequestLoaded.from(
          state,
          catalog: catalog,
          selectedCategoryId: defaultCategoryId,
        ),
      );
    } on ServerException {
      if (isClosed) return;
      emit(
        RequestError.from(state, errors: const {'form': 'service_unavailable'}),
      );
    }
  }

  Future<void> selectCategory(int? categoryId) async {
    final currentCatalog = state.catalog;
    if (state.locked ||
        currentCatalog == null ||
        state.selectedCategoryId == categoryId) {
      return;
    }
    final generation = ++_categoryGeneration;
    final values = {...state.values};
    final visible = categoryId == null
        ? currentCatalog.packages
        : currentCatalog.packages
              .where((p) => p.categoryId == categoryId)
              .toList();
    if (state.package.isNotEmpty &&
        !state.isCustom &&
        !visible.any((p) => p.key == state.package)) {
      values.remove('package');
    }
    emit(
      RequestLoaded.from(state, values: values, selectedCategoryId: categoryId),
    );
    if (categoryId == null ||
        visible.isNotEmpty ||
        _fetchedCategoryIds.contains(categoryId)) {
      return;
    }
    _fetchedCategoryIds.add(categoryId);
    try {
      final fetched = await _repo.getPackages(categoryId: categoryId);
      if (isClosed ||
          generation != _categoryGeneration ||
          state.catalog == null ||
          fetched.isEmpty) {
        return;
      }
      final existing = state.catalog!.packages;
      final mergedByKey = <String, InspectionPackage>{
        for (final pkg in existing) pkg.key: pkg,
        for (final pkg in fetched) pkg.key: pkg,
      };
      final merged = mergedByKey.values.toList()
        ..sort((a, b) => (a.id ?? 1 << 30).compareTo(b.id ?? 1 << 30));
      emit(
        RequestLoaded.from(
          state,
          catalog: state.catalog!.copyWith(packages: merged),
        ),
      );
    } on ServerException {
      _fetchedCategoryIds.remove(categoryId);
    }
  }

  void selectPurpose(LookupItem item, String language) {
    if (state.locked) return;
    final fields = {
      ...state.values,
      'purpose': item.id.toString(),
      'purpose_label': item.localizedName(language),
      'purpose_is_other': item.isOther ? 'true' : 'false',
    };
    final errors = {...state.errors}
      ..remove('purpose')
      ..remove('form');
    if (!item.isOther) {
      fields.remove('reason');
      errors.remove('reason');
    }
    emit(RequestLoaded.from(state, values: fields, errors: errors));
  }

  void selectRegion(LookupItem item, String language) {
    if (state.locked) return;
    final changed = state.selectedRegionId != item.id;
    final fields = {
      ...state.values,
      'region_id': item.id.toString(),
      'region_label': item.localizedName(language),
    };
    final errors = {...state.errors}
      ..remove('region_id')
      ..remove('form');
    if (changed) {
      fields
        ..remove('city_id')
        ..remove('city')
        ..remove('district_id')
        ..remove('district_label');
      errors
        ..remove('city_id')
        ..remove('city')
        ..remove('district_id');
    }
    emit(RequestLoaded.from(state, values: fields, errors: errors));
  }

  void selectCity(LookupItem item, String language) {
    if (state.locked) return;
    final changed = state.selectedCityId != item.id;
    final fields = {
      ...state.values,
      'city_id': item.id.toString(),
      'city': item.localizedName(language),
    };
    final errors = {...state.errors}
      ..remove('city_id')
      ..remove('city')
      ..remove('form');
    if (changed) {
      fields
        ..remove('district_id')
        ..remove('district_label');
      errors.remove('district_id');
    }
    emit(RequestLoaded.from(state, values: fields, errors: errors));
  }

  void selectDistrict(LookupItem item, String language) {
    if (state.locked) return;
    final fields = {
      ...state.values,
      'district_id': item.id.toString(),
      'district_label': item.localizedName(language),
    };
    final errors = {...state.errors}
      ..remove('district_id')
      ..remove('form');
    emit(RequestLoaded.from(state, values: fields, errors: errors));
  }

  Future<PaginatedResult<LookupItem>> fetchPurposeExaminations({
    int page = 1,
    String? search,
    String language = 'ar',
  }) => _repo.getPurposeExaminations(
    page: page,
    search: search,
    language: language,
  );

  Future<PaginatedResult<LookupItem>> fetchRegions({
    int page = 1,
    String? search,
  }) => _repo.getRegions(page: page, search: search);

  Future<PaginatedResult<LookupItem>> fetchCities({
    int page = 1,
    String? search,
    String language = 'ar',
  }) => _repo.getCities(
    page: page,
    regionId: state.selectedRegionId,
    search: search,
    language: language,
  );

  Future<PaginatedResult<LookupItem>> fetchDistricts({
    int page = 1,
    String? search,
  }) => _repo.getDistricts(
    page: page,
    cityId: state.selectedCityId,
    regionId: state.selectedRegionId,
    search: search,
  );

  void edit(String key, String value) {
    if (state.locked) return;
    if (state.step == RequestStep.payment &&
        !state.usesLocationLookups &&
        !{
          'invoice',
          'payment',
          'national_id',
          ...billingFields,
        }.contains(key)) {
      return;
    }
    final fields = {...state.values, key: value};
    if (key == 'size' || key == 'area') fields.remove('confirmed');
    if (key == 'payment' && value != 'sadad') fields.remove('national_id');
    if (key == 'invoice' && value != 'tax_invoice') {
      fields.removeWhere((k, v) => billingFields.contains(k));
    }
    final errors = {...state.errors}
      ..remove(key)
      ..remove('form');
    if (key == 'package') errors.clear();
    if (key == 'area' && value != 'large') {
      errors.remove('size');
      errors.remove('confirmed');
    }
    if (key == 'purpose' && value != 'other') {
      fields.remove('purpose_is_other');
      errors.remove('reason');
    }
    if (key == 'payment' && value != 'sadad') errors.remove('national_id');
    if (key == 'invoice' && value != 'tax_invoice') {
      errors.removeWhere((k, _) => billingFields.contains(k));
    }
    final nextAddons = key == 'package' && value == 'custom'
        ? <String>{}
        : state.addons;
    emit(
      RequestLoaded.from(
        state,
        values: fields,
        addons: nextAddons,
        errors: errors,
      ),
    );
  }

  void toggle(String key) {
    if (state.locked) return;
    if (state.step == RequestStep.addons) {
      final selected = {...state.addons};
      if (!selected.add(key)) selected.remove(key);
      emit(RequestLoaded.from(state, addons: selected));
      return;
    }
    if (state.step != RequestStep.package) return;

    final services = state.catalog?.services ?? const <Service>[];
    final target = services.where((s) => s.key == key).firstOrNull;
    final visual = services.where((s) => s.isVisual).firstOrNull;
    final selected = {...state.custom};

    if (selected.contains(key)) {
      if (target != null && target.isVisual && state.visualLocked) return;
      selected.remove(key);
    } else {
      selected.add(key);
      if (target != null && target.requiresVisual && visual != null) {
        selected.add(visual.key);
      }
    }
    emit(RequestLoaded.from(state, custom: selected));
  }

  void back({bool packages = false}) {
    if (state.locked || state.step == RequestStep.package) return;
    if (packages) {
      emit(RequestLoaded.from(state, step: RequestStep.package));
      return;
    }
    final steps = state.visibleSteps;
    final index = steps.indexOf(state.step);
    final previous = index > 0 ? steps[index - 1] : RequestStep.package;
    emit(RequestLoaded.from(state, step: previous));
  }

  Map<String, String> _validate() {
    final errors = <String, String>{};
    String get(String key) => state.value(key).trim();
    void requiredFields(List<String> keys) {
      for (final k in keys) {
        if (get(k).isEmpty) errors[k] = 'required';
      }
    }

    switch (state.step) {
      case RequestStep.package:
        if (state.included.isEmpty) errors['package'] = 'choose_service';
      case RequestStep.details:
        requiredFields([
          'name',
          'phone',
          'email',
          if (state.usesLocationLookups) ...[
            'region_id',
            'city_id',
            'district_id',
          ] else
            'city',
          'area',
          'purpose',
          'floors',
          if (state.isOtherPurpose) 'reason',
        ]);
        if (normalizeSaudiPhone(get('phone')) == null) {
          errors['phone'] = 'login_invalid_phone';
        }
        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(get('email'))) {
          errors['email'] = 'email_invalid';
        }
        if ((int.tryParse(get('floors')) ?? 0) < 1) {
          errors['floors'] = 'positive_number';
        }
        if (state.large) {
          if ((int.tryParse(get('size')) ?? 0) <= 400) {
            errors['size'] = 'area_error';
          }
          if (get('confirmed') != 'yes') errors['confirmed'] = 'required';
        }
      case RequestStep.addons:
        break;
      case RequestStep.payment:
        if (!state.usesLocationLookups) {
          requiredFields(['payment', if (state.taxInvoice) ...billingFields]);
          if (state.sadad &&
              !RegExp(r'^\d{10}$').hasMatch(get('national_id'))) {
            errors['national_id'] = 'id_error';
          }
        }
      case RequestStep.receipt:
        break;
    }
    return errors;
  }

  Future<void> next(
    String language, {
    required String packageLabel,
    required String purposeLabel,
  }) async {
    if (state.locked || state.catalog == null) return;
    final errors = _validate();
    if (errors.isNotEmpty) {
      emit(RequestError.from(state, errors: errors));
      return;
    }
    if (state.step == RequestStep.package) {
      emit(RequestLoaded.from(state, step: RequestStep.details));
      return;
    }
    if (state.usesLocationLookups) {
      if (state.step == RequestStep.details) {
        if (state.hasAddonsStep) {
          emit(RequestLoaded.from(state, step: RequestStep.addons));
        } else {
          await _registerProject();
        }
        return;
      }
      if (state.step == RequestStep.addons) {
        await _registerProject();
        return;
      }
      return;
    }
    if (state.step == RequestStep.details) {
      await _reviewQuote();
      return;
    }
    if (state.reviewedQuote == null) {
      return;
    }
    final fields = {
      for (final field in state.values.entries) field.key: field.value.trim(),
      'phone':
          normalizeSaudiPhone(state.value('phone')) ??
          state.value('phone').replaceAll(RegExp(r'\s+'), ''),
      'packageLabel': packageLabel,
      'purposeLabel': purposeLabel,
    };
    if (!state.large) {
      fields.remove('size');
      fields.remove('confirmed');
    }
    if (!state.isOtherPurpose) fields.remove('reason');
    final order = InspectionOrder(
      package: state.package,
      services: state.included,
      fields: Map.unmodifiable(fields),
      quote: state.quote,
      payment: PaymentMethod.values.byName(state.value('payment')),
      taxInvoice: state.taxInvoice,
      largeArea: state.large,
    );
    emit(RequestLoading.from(state));
    try {
      final result = await _repo.submit(order, language);
      if (isClosed) return;
      final safe = {...fields}
        ..remove('national_id')
        ..removeWhere((k, v) => billingFields.contains(k));
      if (result.accepted || result.status == PaymentStatus.pending) {
        emit(
          RequestSuccess.from(
            state,
            step: RequestStep.receipt,
            result: result,
            values: safe,
          ),
        );
      } else {
        emit(
          RequestError.from(
            state,
            result: result,
            errors: {'form': 'payment_${result.status.name}'},
          ),
        );
      }
    } on ServerException {
      if (isClosed) return;
      emit(
        RequestError.from(state, errors: const {'form': 'service_unavailable'}),
      );
    }
  }

  Future<void> _registerProject() async {
    final packageId = state.isCustom
        ? null
        : (state.bundle?.id?.toString() ?? state.package);
    final selectedServices = state.isCustom
        ? state.included
        : state.selectedAddons;
    final serviceIds =
        selectedServices.map((s) => s.id).whereType<int>().toSet().toList()
          ..sort();
    final ownerName = state.value('name').trim();
    final ownerPhone = normalizeSaudiPhone(state.value('phone'))!;
    final ownerEmail = state.value('email').trim();
    final districtId = state.selectedDistrictId!;
    final purposeExaminationId = state.selectedPurposeId!;
    final otherPurposeExamination = state.isOtherPurpose
        ? state.value('reason').trim()
        : null;
    final numberOfFloors = int.parse(state.value('floors').trim());
    final area = state.effectiveArea;

    final fingerprint = jsonEncode({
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
    });

    if (state.quotation != null && state.quotationFingerprint == fingerprint) {
      emit(RequestLoaded.from(state, step: RequestStep.payment));
      return;
    }

    emit(RequestLoading.from(state));
    try {
      final quotation = await _repo.registerProject(
        packageId: packageId,
        serviceIds: serviceIds,
        ownerName: ownerName,
        ownerPhone: ownerPhone,
        ownerEmail: ownerEmail,
        districtId: districtId,
        purposeExaminationId: purposeExaminationId,
        otherPurposeExamination: otherPurposeExamination,
        numberOfFloors: numberOfFloors,
        area: area,
      );
      if (isClosed) return;
      emit(
        RequestLoaded.from(
          state,
          step: RequestStep.payment,
          quotation: quotation,
          quotationFingerprint: fingerprint,
        ),
      );
    } on ValidationException catch (error) {
      if (isClosed) return;
      final mapped = _mapValidationErrors(error);
      final goBackToDetails = mapped.keys.any(
        (key) => {
          'name',
          'phone',
          'email',
          'district_id',
          'purpose',
          'reason',
          'floors',
          'size',
          'area',
        }.contains(key),
      );
      emit(
        RequestError.from(
          state,
          step: goBackToDetails ? RequestStep.details : state.step,
          errors: mapped,
        ),
      );
    } on ServerException catch (error) {
      if (isClosed) return;
      final message = error.message?.trim();
      emit(
        RequestError.from(
          state,
          errors: {
            'form': (message != null && message.isNotEmpty)
                ? message
                : 'service_unavailable',
          },
        ),
      );
    }
  }

  Map<String, String> _mapValidationErrors(ValidationException error) {
    final mapped = <String, String>{};
    for (final entry in error.errors.entries) {
      final localKey = switch (entry.key) {
        'owner_name' => 'name',
        'owner_phone' => 'phone',
        'owner_email' => 'email',
        'district_id' => 'district_id',
        'purpose_examination_id' => 'purpose',
        'other_purpose_examination' => 'reason',
        'number_of_floors' => 'floors',
        'area' => state.large ? 'size' : 'area',
        'package_id' || 'service_ids' => 'form',
        _ => 'form',
      };
      mapped.putIfAbsent(localKey, () => entry.value);
    }
    if (mapped.isEmpty) {
      final message = error.message?.trim();
      mapped['form'] = (message != null && message.isNotEmpty)
          ? message
          : 'service_unavailable';
    } else if (!mapped.containsKey('form')) {
      mapped['form'] = mapped.values.first;
    }
    return mapped;
  }

  void completeWebPayment() {
    final quotation = state.quotation;
    if (state.locked || quotation == null) return;
    emit(
      RequestSuccess.from(
        state,
        step: RequestStep.receipt,
        result: OrderResult(
          PaymentStatus.paid,
          reference: quotation.referenceLabel,
          quotation: quotation,
        ),
      ),
    );
  }

  void markWebPaymentIncomplete() {
    if (state.locked) return;
    emit(
      RequestError.from(state, errors: const {'form': 'payment_incomplete'}),
    );
  }

  Future<void> _reviewQuote() async {
    emit(RequestLoading.from(state));
    try {
      final quote = await _repo.quote(
        package: state.package,
        services: state.included,
        area: state.large ? int.parse(state.value('size').trim()) : null,
        estimate: state.quote,
      );
      if (isClosed) return;
      emit(
        RequestLoaded.from(
          state,
          step: RequestStep.payment,
          reviewedQuote: quote,
        ),
      );
    } on ServerException {
      if (isClosed) return;
      emit(
        RequestError.from(state, errors: const {'form': 'service_unavailable'}),
      );
    }
  }

  Future<void> refreshPayment(String language) async {
    if (state.busy || !state.canRefreshPayment) return;
    final previous = state.result!;
    emit(RequestLoading.from(state, result: previous));
    try {
      final result = await _repo.paymentStatus(previous, language);
      if (isClosed) return;
      if (result.reference != previous.reference) {
        throw const ServerException();
      }
      emit(RequestSuccess.from(state, result: result));
    } on ServerException {
      if (isClosed) return;
      emit(
        RequestError.from(
          state,
          result: previous,
          errors: const {'form': 'service_unavailable'},
        ),
      );
    }
  }
}
