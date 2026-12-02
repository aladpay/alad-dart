import 'dart:convert';

import 'package:alad_dart/alad_dart.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  test('createCheckout maps data + top-level fields', () async {
    final mock = MockClient((req) async {
      expect(req.url.path, '/api/v1/checkout/session');
      expect(req.method, 'POST');
      expect(req.headers['authorization'], 'Bearer lk_test_key');
      return http.Response(
        jsonEncode({
          'success': true,
          'order_id': 'LK123',
          'pay_url': 'https://pay.alad.et/LK123',
          'data': {
            'sessionId': 'LK123',
            'token': 'tok_1',
            'paymentUrl': 'https://pay.alad.et/LK123',
            'totalAmount': 250,
            'currency': 'ETB',
          },
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final alad = Alad('lk_test_key', httpClient: mock);
    final co = await alad.createCheckout(
        CheckoutParams(amount: 250, successUrl: 'https://x/ok'));
    expect(co.orderId, 'LK123');
    expect(co.token, 'tok_1');
    expect(co.payUrl, 'https://pay.alad.et/LK123');
    expect(co.amount, 250);
    expect(co.currency, 'ETB');
  });

  test('verify hits v2 and maps result', () async {
    final mock = MockClient((req) async {
      expect(req.url.path, '/api/v2/verify');
      expect(req.url.queryParameters['reference'], 'FT123');
      return http.Response(
          jsonEncode({'valid': true, 'status': 'valid', 'bank': 'cbe'}), 200);
    });
    final alad = Alad('lk_test_key', httpClient: mock);
    final r = await alad.verify(VerifyParams(bank: 'cbe', reference: 'FT123'));
    expect(r.valid, isTrue);
    expect(r.status, 'valid');
    expect(r.bank, 'cbe');
  });

  test('non-2xx throws AladException', () async {
    final mock = MockClient((req) async {
      return http.Response(
          jsonEncode({'error': true, 'msg': 'invalid or missing API key'}),
          401);
    });
    final alad = Alad('lk_test_key', httpClient: mock);
    expect(
      () => alad.listInstitutions(),
      throwsA(isA<AladException>()
          .having((e) => e.statusCode, 'statusCode', 401)
          .having((e) => e.message, 'message', 'invalid or missing API key')),
    );
  });

  test('parseWebhook + webhookIsPaid', () {
    final e = parseWebhook('{"order_id":"LK1","status":"paid","amount":250}');
    expect(e['order_id'], 'LK1');
    expect(webhookIsPaid(e), isTrue);
  });
}
