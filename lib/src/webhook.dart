import 'dart:convert';

/// Parse a webhook request body into a map.
///
/// Alad does not yet sign webhooks. Treat the payload as a notification and
/// confirm the authoritative status with [Alad.getCheckout] before fulfilling.
Map<String, dynamic> parseWebhook(String body) {
  final v = jsonDecode(body);
  if (v is! Map<String, dynamic>) {
    throw const FormatException('Invalid webhook body: not a JSON object');
  }
  return v;
}

/// Whether a parsed webhook event represents a completed payment.
bool webhookIsPaid(Map<String, dynamic> event) {
  final s = event['status'];
  return s == 'paid' || s == 'completed';
}
