import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/error/exceptions.dart';
import '../../main_screen/data/model/inspection_project.dart';
import '../data/model/inspection_order.dart';
import '../data/request_repo.dart';
import 'request_state.dart';

class RequestCubit extends Cubit<RequestState> {
  RequestCubit(this._repo, Portfolio portfolio)
    : super(
        RequestState(
          values: {
            'name': portfolio.name,
            'phone': portfolio.phone,
            'invoice': 'simple_invoice',
          },
        ),
      );
  final RequestRepo _repo;

  Future<void> load() async {
    if (state.locked || state.catalog != null) return;
    emit(state.update(busy: true));
    try {
      final catalog = await _repo.catalog();
      if (!isClosed) emit(state.update(catalog: catalog));
    } on ServerException {
      if (!isClosed) {
        emit(state.update(errors: {'form': 'service_unavailable'}));
      }
    }
  }

  void edit(String key, String value) {
    if (state.locked) return;
    if (state.step == RequestStep.payment &&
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
    if (key == 'purpose' && value != 'other') errors.remove('reason');
    if (key == 'payment' && value != 'sadad') errors.remove('national_id');
    if (key == 'invoice' && value != 'tax_invoice') {
      errors.removeWhere((k, _) => billingFields.contains(k));
    }
    emit(state.update(values: fields, errors: errors));
  }

  void toggle(String key) {
    if (state.locked || state.step != RequestStep.package) return;
    final selected = {...state.custom};
    if (!selected.add(key)) selected.remove(key);
    emit(state.update(custom: selected));
  }

  void back({bool packages = false}) {
    if (state.locked || state.step == RequestStep.package) return;
    emit(
      state.update(
        step: packages
            ? RequestStep.package
            : RequestStep.values[state.step.index - 1],
      ),
    );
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
          'city',
          'area',
          'purpose',
          'floors',
          if (get('purpose') == 'other') 'reason',
        ]);
        if (!RegExp(
          r'^(05\d{8}|\+9665\d{8})$',
        ).hasMatch(get('phone').replaceAll(RegExp(r'\s+'), ''))) {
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
      case RequestStep.payment:
        requiredFields(['payment', if (state.taxInvoice) ...billingFields]);
        if (state.sadad && !RegExp(r'^\d{10}$').hasMatch(get('national_id'))) {
          errors['national_id'] = 'id_error';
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
      emit(state.update(errors: errors));
      return;
    }
    if (state.step == RequestStep.package) {
      emit(state.update(step: RequestStep.details));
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
      'phone': state.value('phone').replaceAll(RegExp(r'\s+'), ''),
      'packageLabel': packageLabel,
      'purposeLabel': purposeLabel,
    };
    if (!state.large) {
      fields.remove('size');
      fields.remove('confirmed');
    }
    if (fields['purpose'] != 'other') fields.remove('reason');
    final order = InspectionOrder(
      package: state.package,
      services: state.included,
      fields: Map.unmodifiable(fields),
      quote: state.quote,
      payment: PaymentMethod.values.byName(state.value('payment')),
      taxInvoice: state.taxInvoice,
      largeArea: state.large,
    );
    emit(state.update(busy: true));
    try {
      final result = await _repo.submit(order, language);
      if (isClosed) return;
      final safe = {...fields}
        ..remove('national_id')
        ..removeWhere((k, v) => billingFields.contains(k));
      if (result.accepted || result.status == PaymentStatus.pending) {
        emit(
          state.update(step: RequestStep.receipt, result: result, values: safe),
        );
      } else {
        emit(
          state.update(
            result: result,
            errors: {'form': 'payment_${result.status.name}'},
          ),
        );
      }
    } on ServerException {
      if (!isClosed) {
        emit(state.update(errors: {'form': 'service_unavailable'}));
      }
    }
  }

  Future<void> _reviewQuote() async {
    emit(state.update(busy: true));
    try {
      final quote = await _repo.quote(
        package: state.package,
        services: state.included,
        area: state.large ? int.parse(state.value('size').trim()) : null,
        estimate: state.quote,
      );
      if (!isClosed) {
        emit(state.update(step: RequestStep.payment, reviewedQuote: quote));
      }
    } on ServerException {
      if (!isClosed) {
        emit(state.update(errors: {'form': 'service_unavailable'}));
      }
    }
  }

  Future<void> refreshPayment(String language) async {
    if (state.busy || !state.canRefreshPayment) return;
    final previous = state.result!;
    emit(state.update(busy: true, result: previous));
    try {
      final result = await _repo.paymentStatus(previous, language);
      if (isClosed) return;
      if (result.reference != previous.reference) {
        throw const ServerException();
      }
      emit(state.update(result: result));
    } on ServerException {
      if (!isClosed) {
        emit(
          state.update(
            result: previous,
            errors: {'form': 'service_unavailable'},
          ),
        );
      }
    }
  }
}
