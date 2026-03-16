import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swan_match/features/home/data/home_repository.dart';
import 'package:swan_match/features/matches/cubit/blocked_ignored_state.dart';
import 'package:swan_match/features/matches/data/matches_repository.dart';
import 'package:swan_match/match_status.dart';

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

  sendRequest(String matchId, String userId) async {
    removeMatch(matchId);
    repository.sentRequest(userId, matchId);
  }

  Future<void> acceptRequest(String id) async {
    removeMatch(id);

    await matchRepository.acceptRequest(id);
  }
}
