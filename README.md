# alad_dart

[![pub package](https://img.shields.io/pub/v/alad_dart.svg)](https://pub.dev/packages/alad_dart)
[![CI](https://github.com/aladpay/alad-dart/actions/workflows/ci.yml/badge.svg)](https://github.com/aladpay/alad-dart/actions/workflows/ci.yml)

Official Dart / Flutter client for the [Alad](https://alad.et) payments API —
hosted checkout and payment verification for Ethiopian banks and wallets.

```bash
dart pub add alad_dart      # or: flutter pub add alad_dart
```

## Usage

```dart
import 'package:alad_dart/alad_dart.dart';

final alad = Alad('lk_live_...'); // your API key

final checkout = await alad.createCheckout(CheckoutParams(
  amount: 250, // ETB
  successUrl: 'https://shop.example/success',
  callbackUrl: 'https://shop.example/webhooks/alad',
  name: 'Abebe',
  phone: '0911000000',
));

// Open checkout.payUrl in a browser / WebView.
```

Point at a sandbox: `Alad(key, baseUrl: 'https://sandbox.api.alad.et')`.

## API

| Method | Description |
|---|---|
| `createCheckout(params)` | Create a hosted checkout; open `checkout.payUrl`. |
| `getCheckout(token)` | Fetch a session by token or order id. |
| `cancelCheckout(token)` | Cancel an open session. |
| `confirmCheckout(token, params)` | Submit a payment reference. |
| `verify(params)` | Verify a payment at the source. |
| `listInstitutions()` / `listPlans()` / `getStatus()` | Reference data. |

Non-2xx responses throw `AladException` (`statusCode`, `message`, `body`).

## Webhooks

```dart
final event = parseWebhook(requestBody);
if (webhookIsPaid(event)) {
  // fulfil order event['order_id']
}
```

Webhooks are not yet signed — confirm with `getCheckout` before fulfilling.

## Examples

- [`example/example.dart`](example/example.dart) — create, fetch and verify.
- [`example/shop.dart`](example/shop.dart) — a small `dart:io` web shop with a pay button,
  success page, webhook handler and a `/verify` endpoint.

```bash
ALAD_API_KEY=lk_test_... PUBLIC_URL=https://your-tunnel.example dart run example/shop.dart
```

In a Flutter app, call your own backend to create the checkout (never ship your API key in
the app), then open `payUrl` with `url_launcher` or a WebView.

## Releasing

Bump `version` in `pubspec.yaml`, add a matching `## X.Y.Z` section to `CHANGELOG.md` and merge it.
Then push the tag `vX.Y.Z`, or create a GitHub Release with that tag. The
[publish workflow](.github/workflows/publish.yml) runs the checks and tests, publishes to
pub.dev with GitHub OIDC, and creates the GitHub Release if there isn't one.

## License

MIT
