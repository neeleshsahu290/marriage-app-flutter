import 'package:swan_match/shared/models/user.dart';

class DeclinedRequestsState {
  final bool isLoading;
  final List<User> theyDeclined;
  final List<User> iDeclined;

  DeclinedRequestsState({
    required this.isLoading,
    required this.theyDeclined,
    required this.iDeclined,
  });

  factory DeclinedRequestsState.initial() {
    return DeclinedRequestsState(
      isLoading: false,
      theyDeclined: [],
      iDeclined: [],
    );
  }

  DeclinedRequestsState copyWith({
    bool? isLoading,
    List<User>? theyDeclined,
    List<User>? iDeclined,
  }) {
    return DeclinedRequestsState(
      isLoading: isLoading ?? this.isLoading,
      theyDeclined: theyDeclined ?? this.theyDeclined,
      iDeclined: iDeclined ?? this.iDeclined,
    );
  }
}