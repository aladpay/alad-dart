/// A hosted checkout session.
class Checkout {
  Checkout({
    required this.orderId,
    required this.token,
    required this.status,
    required this.amount,
    required this.currency,
    this.paymentMethod,
    this.paymentReference,
    this.payUrl,
    this.expiresAt,
    required this.raw,
  });

  final String orderId;
  final String token;
  final String status;
  final double amount;
  final String currency;
  final String? paymentMethod;
  final String? paymentReference;
  final String? payUrl;
  final String? expiresAt;

  /// The full decoded response object.
  final Map<String, dynamic> raw;

  bool get isPaid => status == 'paid' || status == 'completed';

  factory Checkout.fromMap(Map<String, dynamic> m) {
    String? str(List<String> keys) {
      for (final k in keys) {
        final v = m[k];
        if (v is String && v.isNotEmpty) return v;
      }
      return null;
    }

    double num_(List<String> keys) {
      for (final k in keys) {
        final v = m[k];
        if (v is num) return v.toDouble();
      }
      return 0;
    }

    return Checkout(
      orderId: str(['order_id', 'sessionId', 'session_id']) ?? '',
      token: str(['token']) ?? '',
      status: str(['status']) ?? '',
      amount: num_(['amount', 'totalAmount', 'total_amount']),
      currency: str(['currency']) ?? '',
      paymentMethod: str(['payment_method']),
      paymentReference: str(['payment_reference']),
      payUrl: str(['pay_url', 'paymentUrl', 'payment_url']),
      expiresAt: str(['expires_at']),
      raw: m,
    );
  }
}

/// The outcome of a payment verification.
class VerifyResult {
  VerifyResult({
    required this.valid,
    required this.status,
    this.bank,
    required this.cached,
    this.data,
    this.error,
    required this.raw,
  });

  final bool valid;
  final String status;
  final String? bank;
  final bool cached;
  final Map<String, dynamic>? data;
  final String? error;
  final Map<String, dynamic> raw;

  factory VerifyResult.fromMap(Map<String, dynamic> m) => VerifyResult(
        valid: m['valid'] == true,
        status: m['status'] is String ? m['status'] as String : '',
        bank: m['bank'] is String ? m['bank'] as String : null,
        cached: m['cached'] == true,
        data: m['data'] is Map
            ? Map<String, dynamic>.from(m['data'] as Map)
            : null,
        error: m['error'] is String ? m['error'] as String : null,
        raw: m,
      );
}

/// Inputs to [Alad.createCheckout].
class CheckoutParams {
  CheckoutParams({
    this.amount,
    this.items,
    this.successUrl,
    this.failureUrl,
    this.cancelUrl,
    this.callbackUrl,
    this.nonce,
    this.expiresMinutes,
    this.name,
    this.phone,
    this.email,
    this.metadata,
    this.settlementAccounts,
  });

  final double? amount;
  final List<Map<String, dynamic>>? items;
  final String? successUrl;
  final String? failureUrl;
  final String? cancelUrl;
  final String? callbackUrl;
  final String? nonce;
  final int? expiresMinutes;
  final String? name;
  final String? phone;
  final String? email;
  final Map<String, dynamic>? metadata;
  final List<Map<String, dynamic>>? settlementAccounts;

  Map<String, dynamic> toJson() {
    final m = <String, dynamic>{
      'amount': amount,
      'items': items,
      'success_url': successUrl,
      'failure_url': failureUrl,
      'cancel_url': cancelUrl,
      'callback_url': callbackUrl,
      'nonce': nonce,
      'expires_minutes': expiresMinutes,
      'name': name,
      'phone': phone,
      'email': email,
      'metadata': metadata,
      'settlement_accounts': settlementAccounts,
    };
    m.removeWhere((_, v) => v == null);
    return m;
  }
}

/// Inputs to [Alad.confirmCheckout].
class ConfirmParams {
  ConfirmParams(
      {this.paymentMethod,
      this.paymentReference,
      this.phone,
      this.accountNumber});

  final String? paymentMethod;
  final String? paymentReference;
  final String? phone;
  final String? accountNumber;

  Map<String, dynamic> toJson() {
    final m = <String, dynamic>{
      'payment_method': paymentMethod,
      'payment_reference': paymentReference,
      'phone': phone,
      'account_number': accountNumber,
    };
    m.removeWhere((_, v) => v == null);
    return m;
  }
}

/// Inputs to [Alad.verify]. Provide a receipt url, or bank + reference.
class VerifyParams {
  VerifyParams({
    this.url,
    this.bank,
    this.reference,
    this.phone,
    this.accountNumber,
    this.settlementAccount,
    this.expectedAmount,
  });

  final String? url;
  final String? bank;
  final String? reference;
  final String? phone;
  final String? accountNumber;
  final String? settlementAccount;
  final double? expectedAmount;

  Map<String, String> toQuery() {
    final m = <String, String?>{
      'url': url,
      'bank': bank,
      'reference': reference,
      'phone': phone,
      'account_number': accountNumber,
      'settlement_account': settlementAccount,
      'expected_amount': expectedAmount?.toString(),
    };
    final out = <String, String>{};
    m.forEach((k, v) {
      if (v != null && v.isNotEmpty) out[k] = v;
    });
    return out;
  }
}
