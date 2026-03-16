import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_paypal_payment/flutter_paypal_payment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_paypal_payment/flutter_paypal_payment.dart';

class PaymentService {
  /// =========================
  /// START PAYPAL
  /// =========================

  static Future<Map<String, dynamic>?> startPaypalPayment({
    required BuildContext context,
    required String plan,
    required String price,
  }) async {
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (context) => _PaypalWrapper(plan: plan, price: price),
      ),
    );

    return result;
  }
}

/// ===============================
/// WRAPPER SCREEN (BACK BLOCK)
/// ===============================

class _PaypalWrapper extends StatelessWidget {
  final String plan;
  final String price;

  const _PaypalWrapper({required this.plan, required this.price});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,

      onPopInvoked: (didPop) async {
        if (didPop) return;

        final shouldExit = await _showCancelDialog(context);

        if (shouldExit == true) {
          Navigator.pop(context);
        }
      },

      child: Scaffold(
        body: PaypalCheckoutView(
          sandboxMode: true,

          clientId:
              "AUANDF-_eQ2blHuGrzpushtHYt48DD2NyVvm3mZws_mUZ6omGHcEnRaZrp3A7D6gSZLpn6jI3iS_16yt",

          secretKey:
              "ECt1b7VZUicL7x7hs9Uq2x-KsoRv8EWEIlM5Bov0KXO1xtkkT4P_qfWFLZTch71VhJQdwcVV7XVVpnMa",

          transactions: [
            {
              "amount": {"total": price, "currency": "USD"},
              "description": plan,
            },
          ],

          note: "Subscription payment",

          /// SUCCESS
          onSuccess: (params) async {
            log("PAYMENT SUCCESS: $params");

            Navigator.pop(context, params);
          },

          /// ERROR
          onError: (error) {
            debugPrint("PAYMENT ERROR: $error");

            Navigator.pop(context, null);
          },

          /// CANCEL FROM PAYPAL
          onCancel: () async {
            final shouldExit = await _showCancelDialog(context);

            if (shouldExit == true) {
              debugPrint("PAYMENT CANCEL: ");

              // ignore: use_build_context_synchronously
              Navigator.pop(context, null);
            }
          },
        ),
      ),
    );
  }

  /// ===============================
  /// CANCEL DIALOG
  /// ===============================

  Future<bool?> _showCancelDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Cancel Payment?"),
        content: const Text("Do you want to cancel the transaction?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("No"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes"),
          ),
        ],
      ),
    );
  }
}
