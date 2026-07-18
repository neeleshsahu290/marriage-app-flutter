import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/constants/api_constants.dart';

import '../model/subscription_model.dart';
import 'subscription_repository.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final ApiClient api;

  SubscriptionRepositoryImpl(this.api);

  /// CREATE
  @override
  Future<void> createSubscription({
    required String plan,
    String? paymentId,
  }) async {
    try {
      await api.post(
        ApiConstants.createSubscription,
        data: {"plan": plan, "payment_id": paymentId},
      );
    } on DioException catch (e) {
      throw e.message ?? "Something went wrong";
    }
  }

  /// CHECK
  @override
  Future<SubscriptionModel> checkSubscription() async {
    try {
      final res = await api.get(ApiConstants.checkSubscription);

      return SubscriptionModel.fromJson(res.data["data"]);
    } on DioException catch (e) {
      throw e.message ?? "Something went wrong";
    }
  }

  /// CANCEL
  @override
  Future<void> cancelSubscription() async {
    try {
      await api.post(ApiConstants.cancelSubscription);
    } on DioException catch (e) {
      throw e.message ?? "Something went wrong";
    }
  }

  /// CREATE RAZORPAY ORDER
  @override
  Future<Map<String, dynamic>> createRazorpayOrder({required String plan}) async {
    try {
      final res = await api.post(
        ApiConstants.createRazorpayOrder,
        data: {"plan": plan},
      );
      return Map<String, dynamic>.from(res.data["data"]);
    } on DioException catch (e) {
      throw e.message ?? "Something went wrong";
    }
  }

  /// VERIFY RAZORPAY PAYMENT
  @override
  Future<bool> verifyRazorpayPayment({
    required String plan,
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    try {
      final res = await api.post(
        ApiConstants.verifyRazorpayPayment,
        data: {
          "plan": plan,
          "razorpay_order_id": orderId,
          "razorpay_payment_id": paymentId,
          "razorpay_signature": signature,
        },
      );
      return res.data["success"] == true;
    } on DioException catch (e) {
      throw e.message ?? "Something went wrong";
    }
  }
}
