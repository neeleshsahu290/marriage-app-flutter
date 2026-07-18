import 'dart:async';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayPaymentService {
  /// Start Razorpay payment flow and return payment verification details if successful.
  static Future<Map<String, dynamic>?> startPayment({
    required String orderId,
    required int amount,
    required String key,
    required String planName,
    String? email,
    String? phone,
  }) {
    final completer = Completer<Map<String, dynamic>?>();
    final razorpay = Razorpay();

    razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse response) {
      debugPrint("Razorpay success: ${response.paymentId}");
      
      // Complete with verification data needed by backend
      completer.complete({
        "razorpay_order_id": response.orderId ?? orderId,
        "razorpay_payment_id": response.paymentId,
        "razorpay_signature": response.signature,
      });
      razorpay.clear();
    });

    razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse response) {
      debugPrint("Razorpay payment error: ${response.code} - ${response.message}");
      if (!completer.isCompleted) {
        completer.complete(null);
      }
      razorpay.clear();
    });

    razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse response) {
      debugPrint("Razorpay external wallet: ${response.walletName}");
      if (!completer.isCompleted) {
        completer.complete(null);
      }
      razorpay.clear();
    });

    final options = {
      'key': key,
      'amount': amount,
      'name': 'Zawaje Premium',
      'description': planName,
      'order_id': orderId,
      'prefill': {
        'contact': phone ?? '',
        'email': email ?? '',
      },
      'external': {
        'wallets': ['paytm']
      }
    };

    try {
      razorpay.open(options);
    } catch (e) {
      debugPrint("Error opening Razorpay: $e");
      if (!completer.isCompleted) {
        completer.complete(null);
      }
      razorpay.clear();
    }

    return completer.future;
  }
}
