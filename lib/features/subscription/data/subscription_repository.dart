import '../model/subscription_model.dart';

abstract class SubscriptionRepository {
  Future<void> createSubscription({required String plan, String? paymentId});

  Future<SubscriptionModel> checkSubscription();

  Future<void> cancelSubscription();

  Future<Map<String, dynamic>> createRazorpayOrder({required String plan});

  Future<bool> verifyRazorpayPayment({
    required String plan,
    required String orderId,
    required String paymentId,
    required String signature,
  });
}
