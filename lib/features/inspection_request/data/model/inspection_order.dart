import 'package:eba_client/features/main_screen/data/model/inspection_project.dart';

enum PaymentMethod { card, stc, sadad }

enum PaymentStatus { paid, due, pending, cancelled, failed }

class Service {
  const Service(this.key, this.riyals, {this.extra = false});
  final String key;
  final int riyals;
  final bool extra;
}

class InspectionPackage {
  const InspectionPackage(this.key, this.riyals, this.included);
  final String key;
  final int riyals;
  final Set<String> included;
}

class Catalog {
  const Catalog(this.packages, this.services, this.cities, this.taxPercent);
  final List<InspectionPackage> packages;
  final List<Service> services;
  final List<String> cities;
  final int taxPercent;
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
  });
  final PaymentStatus status;
  final String? reference, paymentNumber, biller, billerCode;
  final InspectionProject? project;
  bool get accepted =>
      status == PaymentStatus.paid || status == PaymentStatus.due;
}
