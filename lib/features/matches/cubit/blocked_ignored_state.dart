import 'package:swan_match/shared/models/user.dart';

class BlockedIgnoredState {
  final bool isLoading;
  final List<User> users;

  BlockedIgnoredState({required this.isLoading, required this.users});

  factory BlockedIgnoredState.initial() {
    return BlockedIgnoredState(isLoading: false, users: []);
  }

  BlockedIgnoredState copyWith({bool? isLoading, List<User>? users}) {
    return BlockedIgnoredState(
      isLoading: isLoading ?? this.isLoading,
      users: users ?? this.users,
    );
  }
}
