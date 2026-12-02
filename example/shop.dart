// Example shop: a tiny web app that takes payments through Alad, using
// dart:io's HttpServer so it needs nothing beyond the SDK.
//
//   GET  /                 product page with a "Pay" button
//   POST /checkout         creates a hosted checkout and redirects to Alad
//   GET  /success          where Alad sends the payer back
//   POST /webhooks/alad    Alad's callback; re-checks the session before fulfilling
//   GET  /verify?bank=cbe&reference=FT...   verify a transfer reference
//
//   ALAD_API_KEY=lk_test_... PUBLIC_URL=https://your-tunnel.example dart run example/shop.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:alad_dart/alad_dart.dart';

const productName = 'Habesha coffee, 500g';
const productPrice = 250.0;

final paidOrders = <String>{}; // use your database in a real app

Future<void> main() async {
  final env = Platform.environment;
  final port = int.parse(env['PORT'] ?? '8000');
  final publicUrl = (env['PUBLIC_URL'] ?? 'http://localhost:$port')
      .replaceAll(RegExp(r'/+$'), '');
  final alad = Alad(
    env['ALAD_API_KEY'] ?? 'lk_test_replace_me',
    baseUrl: env['ALAD_BASE_URL'] ?? defaultBaseUrl,
  );

  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  print('Example shop on http://localhost:$port');

  await for (final req in server) {
    try {
      await handle(req, alad, publicUrl);
    } on AladException catch (e) {
      await sendJson(
          req, e.statusCode == 0 ? 502 : e.statusCode, {'error': e.message});
    } catch (e) {
      await sendJson(req, 400, {'error': '$e'});
    }
  }
}

Future<void> handle(HttpRequest req, Alad alad, String publicUrl) async {
  final route = '${req.method} ${req.uri.path}';
  switch (route) {
    case 'GET /':
      return sendHtml(req, 200, '''
<!doctype html><meta charset="utf-8"><title>Alad example shop</title>
<body style="font-family:system-ui;max-width:32rem;margin:4rem auto">
<h1>$productName</h1><p>${productPrice.toStringAsFixed(2)} ETB</p>
<form method="post" action="/checkout"><button>Pay with Alad</button></form></body>''');

    case 'POST /checkout':
      final checkout = await alad.createCheckout(CheckoutParams(
        amount: productPrice,
        items: [
          {'name': productName, 'quantity': 1, 'price': productPrice},
        ],
        successUrl: '$publicUrl/success',
        cancelUrl: '$publicUrl/',
        callbackUrl: '$publicUrl/webhooks/alad',
        nonce: randomId(), // idempotency key
      ));
      req.response
        ..statusCode = HttpStatus.seeOther
        ..headers.set(HttpHeaders.locationHeader, checkout.payUrl ?? '/');
      return req.response.close();

    case 'GET /success':
      final order =
          htmlEscape.convert(req.uri.queryParameters['order_id'] ?? '');
      return sendHtml(
          req, 200, '<p>Thanks! Order $order is being confirmed.</p>');

    case 'POST /webhooks/alad':
      final event = parseWebhook(await utf8.decodeStream(req));
      final ref = (event['order_id'] ?? event['sessionId'] ?? '').toString();
      // Webhooks are unsigned: always re-check with the API before fulfilling.
      final checkout = await alad.getCheckout(ref);
      if (checkout.isPaid && paidOrders.add(checkout.orderId)) {
        print('fulfil order ${checkout.orderId}: '
            '${checkout.amount.toStringAsFixed(2)} ${checkout.currency}');
      }
      return sendJson(req, 200, {'received': true});

    case 'GET /verify':
      final q = req.uri.queryParameters;
      final r = await alad.verify(VerifyParams(
          url: q['url'], bank: q['bank'], reference: q['reference']));
      return sendJson(req, 200, {
        'valid': r.valid,
        'status': r.status,
        'bank': r.bank,
        'data': r.data
      });

    default:
      req.response.statusCode = HttpStatus.notFound;
      req.response.write('not found');
      return req.response.close();
  }
}

Future<void> sendHtml(HttpRequest req, int status, String body) {
  req.response
    ..statusCode = status
    ..headers.contentType = ContentType.html
    ..write(body);
  return req.response.close();
}

Future<void> sendJson(HttpRequest req, int status, Object body) {
  req.response
    ..statusCode = status
    ..headers.contentType = ContentType.json
    ..write(jsonEncode(body));
  return req.response.close();
}

String randomId() {
  final r = Random.secure();
  return List.generate(
      16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}
