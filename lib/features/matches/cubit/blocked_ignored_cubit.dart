import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swan_match/core/utils/utils.dart';
import 'package:swan_match/features/home/data/home_repository.dart';
import 'package:swan_match/features/matches/cubit/blocked_ignored_state.dart';
import 'package:swan_match/features/matches/data/matches_repository.dart';
import 'package:swan_match/match_status.dart';
import 'package:swan_match/shared/models/user.dart';

class BlockedIgnoredCubit extends Cubit<BlockedIgnoredState> {
  final HomeRepository repository;
  final MatchRepository matchRepository;

  BlockedIgnoredCubit(this.repository, this.matchRepository)
    : super(BlockedIgnoredState.initial());

  Future<void> load() async {
    emit(state.copyWith(isLoading: true));

    final blocked = await repository.getRecommendedMatches(
      status: MatchStatus.BLOCKED.name,
    );

    final ignored = await repository.getRecommendedMatches(
      status: MatchStatus.PASS.name,
    );

    emit(state.copyWith(users: [...blocked, ...ignored], isLoading: false));
  }

  void removeMatch(String matchId) {
    final updatedUsers = state.users
        .where((u) => u.matchId != matchId)
        .toList();

    emit(state.copyWith(users: updatedUsers));
  }

  Future<void> sendRequest(String matchId, String userId) async {
    final originalUsers = List<User>.from(state.users);
    removeMatch(matchId);
    try {
      await repository.sentRequest(userId, matchId);
    } catch (e) {
      emit(state.copyWith(users: originalUsers));
      Utils.showError("Failed to send interest: ${e.toString()}");
    }
  }

  Future<void> acceptRequest(String id) async {
    final originalUsers = List<User>.from(state.users);
    removeMatch(id);
    try {
      await matchRepository.acceptRequest(id);
    } catch (e) {
      emit(state.copyWith(users: originalUsers));
      Utils.showError("Failed to accept request: ${e.toString()}");
    }
  }
}
