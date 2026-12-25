import 'package:flutter/foundation.dart';

enum PaymentProviderType {
  mock('MOCK'),
  xendit('XENDIT'),
  unknown('UNKNOWN');

  const PaymentProviderType(this.apiValue);
  final String apiValue;

  static PaymentProviderType fromApi(String? raw) {
    final normalized = raw?.trim().toUpperCase();
    for (final value in values) {
      if (value.apiValue == normalized) return value;
    }
    return PaymentProviderType.unknown;
  }
}

enum PaymentStatus {
  pending('PENDING'),
  processing('PROCESSING'),
  paid('PAID'),
  failed('FAILED'),
  expired('EXPIRED'),
  cancelled('CANCELLED'),
  unknown('UNKNOWN');

  const PaymentStatus(this.apiValue);
  final String apiValue;

  static PaymentStatus fromApi(String? raw) {
    final normalized = raw?.trim().toUpperCase();
    return switch (normalized) {
      'PENDING' || 'ACTIVE' => PaymentStatus.pending,
      'PROCESSING' || 'AUTHORIZING' => PaymentStatus.processing,
      'PAID' || 'SUCCEEDED' || 'COMPLETED' || 'SETTLED' => PaymentStatus.paid,
      'FAILED' => PaymentStatus.failed,
      'EXPIRED' => PaymentStatus.expired,
      'CANCELLED' || 'CANCELED' => PaymentStatus.cancelled,
      _ => PaymentStatus.unknown,
    };
  }

  bool get isActive =>
      this == PaymentStatus.pending || this == PaymentStatus.processing;

  bool get isTerminal =>
      this == PaymentStatus.paid ||
      this == PaymentStatus.failed ||
      this == PaymentStatus.expired ||
      this == PaymentStatus.cancelled;

  bool get isRetryable =>
      this == PaymentStatus.failed || this == PaymentStatus.expired;

  bool get isSuccessful => this == PaymentStatus.paid;

  String get displayLabel => switch (this) {
    PaymentStatus.pending => 'PENDING PAYMENT',
    PaymentStatus.processing => 'PROCESSING',
    PaymentStatus.paid => 'PAID',
    PaymentStatus.failed => 'FAILED',
    PaymentStatus.expired => 'EXPIRED',
    PaymentStatus.cancelled => 'CANCELLED',
    PaymentStatus.unknown => 'UNRESOLVED',
  };
}

enum PaymentChannelGroup {
  all('ALL', 'All Payment Methods', 'VA, QRIS, E-Wallet & Cards on Xendit'),
  va('VA', 'Virtual Account', 'BCA, BNI, BRI, Mandiri & Permata'),
  qris('QRIS', 'QRIS', 'Scan with any Indonesian banking or e-wallet app'),
  ewallet('EWALLET', 'E-Wallet', 'OVO, DANA, ShopeePay & LinkAja'),
  card('CARD', 'Credit / Debit Card', 'Visa, Mastercard & JCB via Xendit');

  const PaymentChannelGroup(this.apiValue, this.label, this.subtitle);

  final String apiValue;
  final String label;
  final String subtitle;

  static PaymentChannelGroup? fromApi(String? raw) {
    final normalized = raw?.trim().toUpperCase();
    if (normalized == null || normalized.isEmpty) return null;
    for (final value in values) {
      if (value.apiValue == normalized) return value;
    }
    return null;
  }
}

@immutable
class PaymentModel {
  const PaymentModel({
    required this.id,
    required this.orderId,
    this.orderNumber,
    required this.provider,
    required this.referenceId,
    this.providerSessionId,
    this.providerPaymentRef,
    required this.amount,
    this.currency = 'IDR',
    required this.status,
    required this.attemptNumber,
    this.hostedUrl,
    this.channelGroup,
    this.paymentMethod,
    required this.expiresAt,
    this.paidAt,
    this.failureReason,
    this.requiresReconciliation = false,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String orderId;
  final String? orderNumber;
  final PaymentProviderType provider;
  final String referenceId;
  final String? providerSessionId;
  final String? providerPaymentRef;
  final double amount;
  final String currency;
  final PaymentStatus status;
  final int attemptNumber;
  final String? hostedUrl;
  final PaymentChannelGroup? channelGroup;
  final String? paymentMethod;
  final DateTime expiresAt;
  final DateTime? paidAt;
  final String? failureReason;
  final bool requiresReconciliation;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get hasHostedUrl => hostedUrl != null && hostedUrl!.trim().isNotEmpty;

  bool isExpiredAt(DateTime now) => now.isAfter(expiresAt);

  bool canContinueAt(DateTime now) =>
      !requiresReconciliation &&
      status.isActive &&
      hasHostedUrl &&
      !isExpiredAt(now);

  bool isRetryEligibleForOrder(String orderStatus) =>
      !requiresReconciliation &&
      orderStatus.trim().toUpperCase() == 'PENDING_PAYMENT' &&
      status.isRetryable;

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      orderNumber: json['orderNumber'] as String?,
      provider: PaymentProviderType.fromApi(json['provider'] as String?),
      referenceId: json['referenceId'] as String? ?? '',
      providerSessionId: json['providerSessionId'] as String?,
      providerPaymentRef: json['providerPaymentRef'] as String?,
      amount: _parseAmount(json['amount']),
      currency: (json['currency'] as String?) ?? 'IDR',
      status: PaymentStatus.fromApi(json['status'] as String?),
      attemptNumber: (json['attemptNumber'] as num?)?.toInt() ?? 1,
      hostedUrl: json['hostedUrl'] as String?,
      channelGroup: PaymentChannelGroup.fromApi(json['channelGroup'] as String?),
      paymentMethod: json['paymentMethod'] as String?,
      expiresAt: _parseRequiredDate(json['expiresAt']),
      paidAt: _parseOptionalDate(json['paidAt']),
      failureReason: json['failureReason'] as String?,
      requiresReconciliation: json['requiresReconciliation'] as bool? ?? false,
      createdAt: _parseRequiredDate(json['createdAt']),
      updatedAt: _parseRequiredDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'orderId': orderId,
      if (orderNumber != null) 'orderNumber': orderNumber,
      'provider': provider.apiValue,
      'referenceId': referenceId,
      'providerSessionId': providerSessionId,
      'providerPaymentRef': providerPaymentRef,
      'amount': amount,
      'currency': currency,
      'status': status.apiValue,
      'attemptNumber': attemptNumber,
      'hostedUrl': hostedUrl,
      'channelGroup': channelGroup?.apiValue,
      'paymentMethod': paymentMethod,
      'expiresAt': expiresAt.toUtc().toIso8601String(),
      'paidAt': paidAt?.toUtc().toIso8601String(),
      'failureReason': failureReason,
      'requiresReconciliation': requiresReconciliation,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt.toUtc().toIso8601String(),
    };
  }

  PaymentModel copyWith({
    String? id,
    String? orderId,
    String? orderNumber,
    PaymentProviderType? provider,
    String? referenceId,
    String? providerSessionId,
    String? providerPaymentRef,
    double? amount,
    String? currency,
    PaymentStatus? status,
    int? attemptNumber,
    String? hostedUrl,
    PaymentChannelGroup? channelGroup,
    String? paymentMethod,
    DateTime? expiresAt,
    DateTime? paidAt,
    String? failureReason,
    bool? requiresReconciliation,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      orderNumber: orderNumber ?? this.orderNumber,
      provider: provider ?? this.provider,
      referenceId: referenceId ?? this.referenceId,
      providerSessionId: providerSessionId ?? this.providerSessionId,
      providerPaymentRef: providerPaymentRef ?? this.providerPaymentRef,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      attemptNumber: attemptNumber ?? this.attemptNumber,
      hostedUrl: hostedUrl ?? this.hostedUrl,
      channelGroup: channelGroup ?? this.channelGroup,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      expiresAt: expiresAt ?? this.expiresAt,
      paidAt: paidAt ?? this.paidAt,
      failureReason: failureReason ?? this.failureReason,
      requiresReconciliation:
          requiresReconciliation ?? this.requiresReconciliation,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static double _parseAmount(Object? raw) {
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw) ?? 0;
    return 0;
  }

  static DateTime _parseRequiredDate(Object? raw) {
    final parsed = _parseOptionalDate(raw);
    return parsed ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  }

  static DateTime? _parseOptionalDate(Object? raw) {
    if (raw is DateTime) return raw;
    if (raw is String && raw.isNotEmpty) return DateTime.tryParse(raw);
    return null;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PaymentModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          orderId == other.orderId &&
          orderNumber == other.orderNumber &&
          provider == other.provider &&
          referenceId == other.referenceId &&
          providerSessionId == other.providerSessionId &&
          providerPaymentRef == other.providerPaymentRef &&
          amount == other.amount &&
          currency == other.currency &&
          status == other.status &&
          attemptNumber == other.attemptNumber &&
          hostedUrl == other.hostedUrl &&
          channelGroup == other.channelGroup &&
          paymentMethod == other.paymentMethod &&
          expiresAt == other.expiresAt &&
          paidAt == other.paidAt &&
          failureReason == other.failureReason &&
          requiresReconciliation == other.requiresReconciliation &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => Object.hashAll(<Object?>[
    id,
    orderId,
    orderNumber,
    provider,
    referenceId,
    providerSessionId,
    providerPaymentRef,
    amount,
    currency,
    status,
    attemptNumber,
    hostedUrl,
    channelGroup,
    paymentMethod,
    expiresAt,
    paidAt,
    failureReason,
    requiresReconciliation,
    createdAt,
    updatedAt,
  ]);
}
