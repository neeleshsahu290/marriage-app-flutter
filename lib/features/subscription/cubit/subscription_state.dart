import '../model/subscription_model.dart';

class SubscriptionState {
  final bool loading;
  final SubscriptionModel? subscription;
  final String? error;

  const SubscriptionState({
    this.loading = false,
    this.subscription,
    this.error,
  });

  SubscriptionState copyWith({
    bool? loading,
    SubscriptionModel? subscription,
    String? error,
  }) {
    return SubscriptionState(
      loading: loading ?? this.loading,
      subscription: subscription ?? this.subscription,
      error: error,
    );
  }
}
