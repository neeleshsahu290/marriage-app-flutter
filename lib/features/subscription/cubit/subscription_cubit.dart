import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swan_match/core/services/subscription_manager.dart';
import 'package:swan_match/features/subscription/data/subscription_repository.dart';

import 'subscription_state.dart';

class SubscriptionCubit extends Cubit<SubscriptionState> {
  final SubscriptionRepository repo;

  SubscriptionCubit(this.repo) : super(const SubscriptionState());

  /// check
  Future<void> check() async {
    try {
      emit(state.copyWith(loading: true));

      final sub = await repo.checkSubscription();

      // Update local storage and cache via SubscriptionManager
      await SubscriptionManager.I.update(
        active: sub.active,
        plan: sub.plan,
        expire: sub.expire,
      );

      emit(state.copyWith(loading: false, subscription: sub));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  /// create
  Future<bool> subscribe({required String plan, String? paymentId}) async {
    try {
      emit(state.copyWith(loading: true));

      await repo.createSubscription(plan: plan, paymentId: paymentId);

      await check();
      return true;
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
    return false;
  }

  /// cancel
  Future<void> cancel(String userId) async {
    try {
      emit(state.copyWith(loading: true));

      await repo.cancelSubscription();

      await check();
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  /// Create Razorpay order
  Future<Map<String, dynamic>?> createRazorpayOrder({required String plan}) async {
    try {
      emit(state.copyWith(loading: true));
      final orderData = await repo.createRazorpayOrder(plan: plan);
      emit(state.copyWith(loading: false));
      return orderData;
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
      return null;
    }
  }

  /// Verify Razorpay payment
  Future<bool> verifyRazorpayPayment({
    required String plan,
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    try {
      emit(state.copyWith(loading: true));
      final verified = await repo.verifyRazorpayPayment(
        plan: plan,
        orderId: orderId,
        paymentId: paymentId,
        signature: signature,
      );
      if (verified) {
        await check();
        return true;
      }
      emit(state.copyWith(loading: false, error: "Payment verification failed"));
      return false;
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
      return false;
    }
  }

  bool get isActive => state.subscription?.active ?? false;
}
