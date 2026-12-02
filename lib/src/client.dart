import 'dart:convert';

import 'package:http/http.dart' as http;

import 'exception.dart';
import 'models.dart';

const String defaultBaseUrl = 'https://api.alad.et';
const String version = '0.1.0';

/// Client for the Alad payments API.
///
/// ```dart
/// final alad = Alad('lk_live_...');
/// final checkout = await alad.createCheckout(CheckoutParams(amount: 250));
/// // redirect the payer to checkout.payUrl
/// ```
class Alad {
  Alad(this._apiKey, {String baseUrl = defaultBaseUrl, http.Client? httpClient})
      : _baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), ''),
        _http = httpClient ?? http.Client() {
    if (_apiKey.isEmpty) {
      throw ArgumentError('apiKey is required');
    }
  }

  final String _apiKey;
  final String _baseUrl;
  final http.Client _http;

  /// Releases the underlying HTTP client.
  void close() => _http.close();

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    var uri = Uri.parse('$_baseUrl$path');
    if (query != null && query.isNotEmpty) {
      uri = uri.replace(queryParameters: query);
    }
    final headers = <String, String>{
      'Authorization': 'Bearer $_apiKey',
      'Accept': 'application/json',
      'User-Agent': 'alad-dart/$version',
      if (body != null) 'Content-Type': 'application/json',
    };

    final request = http.Request(method, uri)..headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);

    final streamed =
        await _http.send(request).timeout(const Duration(seconds: 30));
    final response = await http.Response.fromStream(streamed);

    Map<String, dynamic> decoded = {};
    if (response.body.isNotEmpty) {
      try {
        final v = jsonDecode(response.body);
        if (v is Map<String, dynamic>) decoded = v;
      } catch (_) {}
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final msg = _firstString(decoded, ['msg', 'error', 'message']) ??
          'HTTP ${response.statusCode}';
      throw AladException(msg, statusCode: response.statusCode, body: decoded);
    }
    return decoded;
  }

  /// Create a hosted checkout session. Direct the payer to [Checkout.payUrl].
  Future<Checkout> createCheckout(CheckoutParams params) async {
    final env = await _request('POST', '/api/v1/checkout/session',
        body: params.toJson());
    final data = _object(env, ['data']);
    if (!data.containsKey('order_id') && env.containsKey('order_id')) {
      data['order_id'] = env['order_id'];
    }
    if (!data.containsKey('pay_url') && env.containsKey('pay_url')) {
      data['pay_url'] = env['pay_url'];
    }
    return Checkout.fromMap(data);
  }

  /// Fetch a checkout session by its public token or order id.
  Future<Checkout> getCheckout(String token) async {
    final env = await _request(
        'GET', '/api/v1/checkouts/${Uri.encodeComponent(token)}');
    return Checkout.fromMap(_object(env, ['checkout', 'data']));
  }

  /// Cancel an open checkout session.
  Future<Checkout> cancelCheckout(String token) async {
    final env = await _request(
        'POST', '/api/v1/checkouts/${Uri.encodeComponent(token)}/cancel');
    return Checkout.fromMap(_object(env, ['checkout', 'data']));
  }

  /// Submit a payment reference against a session.
  Future<Checkout> confirmCheckout(String token, ConfirmParams params) async {
    final env = await _request(
        'POST', '/api/v1/checkouts/${Uri.encodeComponent(token)}/confirm',
        body: params.toJson());
    return Checkout.fromMap(_object(env, ['checkout', 'data']));
  }

  /// Verify a payment at the source.
  Future<VerifyResult> verify(VerifyParams params) async {
    final env =
        await _request('GET', '/api/v2/verify', query: params.toQuery());
    return VerifyResult.fromMap(env);
  }

  /// List supported banks and wallets.
  Future<List<Map<String, dynamic>>> listInstitutions() async {
    final env = await _request('GET', '/api/v1/institutions');
    return _list(env, 'data');
  }

  /// List public pricing plans.
  Future<List<Map<String, dynamic>>> listPlans() async {
    final env = await _request('GET', '/api/v1/plans');
    return _list(env, 'data');
  }

  /// Current platform status.
  Future<Map<String, dynamic>> getStatus() => _request('GET', '/api/v1/status');

  static String? _firstString(Map<String, dynamic> m, List<String> keys) {
    for (final k in keys) {
      final v = m[k];
      if (v is String && v.isNotEmpty) return v;
    }
    return null;
  }

  static Map<String, dynamic> _object(
      Map<String, dynamic> m, List<String> keys) {
    for (final k in keys) {
      final v = m[k];
      if (v is Map<String, dynamic>) return Map<String, dynamic>.from(v);
    }
    return {};
  }

  static List<Map<String, dynamic>> _list(Map<String, dynamic> m, String key) {
    final v = m[key];
    if (v is List) {
      return v
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return [];
  }
}
