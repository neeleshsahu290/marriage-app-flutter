import 'dart:convert';
import 'dart:developer';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;

class StripeService {
  StripeService._();

  static final StripeService instance = StripeService._();

  /// ✅ publishable key
  static const String publishableKey = "pk_test_xxxxxxxxxxxxx";

  /// ⚠️ secret key (test only)
  static const String secretKey = "sk_test_xxxxxxxxxxxxx";

  bool _initialized = false;

  /// INIT STRIPE
  Future<void> init() async {
    if (_initialized) return;

    Stripe.publishableKey = publishableKey;

    await Stripe.instance.applySettings();

    _initialized = true;
  }

  /// MAIN PAYMENT
  Future<bool> makePayment({
    required int amount,
    required String currency,
  }) async {
    try {
      final intent = await _createPaymentIntent(amount, currency);

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: intent['client_secret'],
          merchantDisplayName: "Demo App",
        ),
      );

      await Stripe.instance.presentPaymentSheet();

      return true;
    } catch (e) {
      log("Stripe error: $e");
      print("Stripe error: $e");
      return false;
    }
  }

  /// CREATE INTENT (frontend only ⚠️)
  Future<Map<String, dynamic>> _createPaymentIntent(
    int amount,
    String currency,
  ) async {
    final response = await http.post(
      Uri.parse("https://api.stripe.com/v1/payment_intents"),
      headers: {
        "Authorization": "Bearer $secretKey",
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body: {
        "amount": amount.toString(),
        "currency": currency,
        "payment_method_types[]": "card",
      },
    );

    return jsonDecode(response.body);
  }
}
