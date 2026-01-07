// lib/config/app_config.dart
import 'dart:convert';

class AppConfig {
  // Dart defines
  static const String stripePrice10m =
      String.fromEnvironment('STRIPE_PRICE_10M', defaultValue: '');
  static const String checkoutFunctionUrl =
      String.fromEnvironment('FUNC_CHECKOUT_URL', defaultValue: '');
  static const String decrementCreditsFunctionUrl =
      String.fromEnvironment('FUNC_DECREMENT_CREDITS_URL', defaultValue: '');

  static bool get isPaymentConfigured =>
      stripePrice10m.isNotEmpty && checkoutFunctionUrl.isNotEmpty;

  static Map<String, String> authJsonHeaders(String? idToken) {
    return <String, String>{
      'Content-Type': 'application/json',
      if (idToken != null && idToken.isNotEmpty) 'Authorization': 'Bearer $idToken',
    };
  }

  static String successUrl(String currentHref) =>
      currentHref.isEmpty ? 'https://artifix.app/success' : currentHref;

  static String cancelUrl(String currentHref) =>
      currentHref.isEmpty ? 'https://artifix.app/cancel' : currentHref;

  static String encodeJsonBody(Map<String, Object?> body) => jsonEncode(body);
}


