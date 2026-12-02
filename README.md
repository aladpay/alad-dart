# alad

Official Dart / Flutter client for the [Alad](https://alad.et) payments API —
hosted checkout and payment verification for Ethiopian banks and wallets.

```yaml
dependencies:
  alad: ^0.1.0
```

## Usage

```dart
import 'package:alad/alad.dart';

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

## License

MIT
