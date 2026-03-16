import 'package:flutter_bloc/flutter_bloc.dart';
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

  bool get isActive => state.subscription?.active ?? false;
}
