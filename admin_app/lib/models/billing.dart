import 'json_utils.dart';

class PaymentMethod {
  const PaymentMethod({
    required this.brand,
    required this.last4,
    required this.holderName,
    required this.expMonth,
    required this.expYear,
  });

  final String brand;
  final String last4;
  final String holderName;
  final int expMonth;
  final int expYear;

  String get maskedNumber => '$brand •••• $last4';

  String get expiryFormatted {
    final mm = expMonth.toString().padLeft(2, '0');
    final yy = (expYear % 100).toString().padLeft(2, '0');
    return '$mm/$yy';
  }

  factory PaymentMethod.fromJson(Map<String, dynamic> json) => PaymentMethod(
        brand: json['brand'] as String? ?? 'CARD',
        last4: json['last4'] as String? ?? '****',
        holderName: json['holderName'] as String? ?? '',
        expMonth: asInt(json['expMonth'], 1),
        expYear: asInt(json['expYear'], 2026),
      );

  Map<String, dynamic> toJson() => {
        'brand': brand,
        'last4': last4,
        'holderName': holderName,
        'expMonth': expMonth,
        'expYear': expYear,
      };
}

class PaymentMethodInput {
  const PaymentMethodInput({
    required this.holderName,
    required this.cardNumber,
    required this.brand,
    required this.expMonth,
    required this.expYear,
  });

  final String holderName;
  final String cardNumber;
  final String brand;
  final int expMonth;
  final int expYear;

  Map<String, dynamic> toJson() => {
        'holderName': holderName,
        'cardNumber': cardNumber,
        'brand': brand,
        'expMonth': expMonth,
        'expYear': expYear,
      };

  static String detectBrand(String rawNumber) {
    final digits = rawNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('4')) return 'VISA';
    if (RegExp(r'^(5[1-5]|2[2-7])').hasMatch(digits)) return 'MASTERCARD';
    if (RegExp(r'^3[47]').hasMatch(digits)) return 'AMEX';
    return 'CARD';
  }
}

class BillingTransaction {
  const BillingTransaction({
    required this.id,
    required this.planCode,
    required this.amountPen,
    required this.currency,
    required this.status,
    required this.cardBrand,
    required this.cardLast4,
    this.createdAt,
  });

  final String id;
  final String planCode;
  final double amountPen;
  final String currency;
  final String status;
  final String cardBrand;
  final String cardLast4;
  final DateTime? createdAt;

  factory BillingTransaction.fromJson(Map<String, dynamic> json) => BillingTransaction(
        id: json['id'] as String? ?? '',
        planCode: json['planCode'] as String? ?? '',
        amountPen: asDouble(json['amountPen']),
        currency: json['currency'] as String? ?? 'PEN',
        status: json['status'] as String? ?? 'PAID',
        cardBrand: json['cardBrand'] as String? ?? '',
        cardLast4: json['cardLast4'] as String? ?? '',
        createdAt: json['createdAt'] is String ? DateTime.tryParse(json['createdAt'] as String) : null,
      );
}

class BillingInfo {
  const BillingInfo({
    required this.planCode,
    required this.planName,
    required this.monthlyPricePen,
    this.paymentMethod,
    this.transactions = const [],
  });

  final String planCode;
  final String planName;
  final double monthlyPricePen;
  final PaymentMethod? paymentMethod;
  final List<BillingTransaction> transactions;

  factory BillingInfo.fromJson(Map<String, dynamic> json) => BillingInfo(
        planCode: json['planCode'] as String? ?? '',
        planName: json['planName'] as String? ?? '',
        monthlyPricePen: asDouble(json['monthlyPricePen']),
        paymentMethod: json['paymentMethod'] is Map<String, dynamic>
            ? PaymentMethod.fromJson(json['paymentMethod'] as Map<String, dynamic>)
            : null,
        transactions: (json['transactions'] as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(BillingTransaction.fromJson)
            .toList(),
      );
}
