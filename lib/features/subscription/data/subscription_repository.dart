import '../model/subscription_model.dart';

abstract class SubscriptionRepository {
  Future<void> createSubscription({required String plan, String? paymentId});

  Future<SubscriptionModel> checkSubscription();

  Future<void> cancelSubscription();
}
