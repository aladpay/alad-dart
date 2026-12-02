// Minimal end-to-end example for the Alad Dart SDK.
//
//   ALAD_API_KEY=lk_live_... dart run example/example.dart
import 'dart:io';

import 'package:alad_dart/alad_dart.dart';

Future<void> main() async {
  final alad = Alad(Platform.environment['ALAD_API_KEY'] ?? 'lk_live_...');
  try {
    // 1. Create a hosted checkout and send the payer to payUrl.
    final checkout = await alad.createCheckout(CheckoutParams(
      amount: 250, // ETB
      successUrl: 'https://shop.example/success',
      callbackUrl: 'https://shop.example/webhooks/alad',
      name: 'Abebe',
      phone: '0911000000',
    ));
    print('Pay URL: ${checkout.payUrl}');
    print('Order: ${checkout.orderId} status: ${checkout.status}');

    // 2. Later, confirm status (poll or from your webhook).
    final latest = await alad.getCheckout(checkout.token);
    print('Latest status: ${latest.status} paid: ${latest.isPaid}');

    // 3. Verify a bank reference directly.
    final result =
        await alad.verify(VerifyParams(bank: 'cbe', reference: 'FT25ABC123'));
    print('Verify: ${result.status} valid: ${result.valid}');
  } on AladException catch (e) {
    stderr.writeln('Alad error ${e.statusCode}: ${e.message}');
    exitCode = 1;
  } finally {
    alad.close();
  }
}
