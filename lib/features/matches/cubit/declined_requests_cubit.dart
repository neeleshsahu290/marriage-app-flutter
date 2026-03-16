import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swan_match/features/home/data/home_repository.dart';
import 'package:swan_match/features/matches/cubit/declined_requests_state.dart';
import 'package:swan_match/shared/models/user.dart';

import 'package:swan_match/match_status.dart';

class DeclinedRequestsCubit extends Cubit<DeclinedRequestsState> {
  final HomeRepository homeRepository;

  DeclinedRequestsCubit(this.homeRepository)
    : super(DeclinedRequestsState.initial());

  Future<void> loadData() async {
    emit(state.copyWith(isLoading: true));

    final theyDeclined = await homeRepository.getRecommendedMatches(
      status: MatchStatus.REJECTED.name,
      theyDeclined: true,
    );

    final iDeclined = await homeRepository.getRecommendedMatches(
      status: MatchStatus.REJECTED.name,
      theyDeclined: false,
    );

    emit(
      state.copyWith(
        theyDeclined: theyDeclined,
        iDeclined: iDeclined,
        isLoading: false,
      ),
    );
  }

  void removeMatch(String matchId) {
    final updatedUsers = state.iDeclined
        .where((u) => u.matchId != matchId)
        .toList();

    emit(state.copyWith(iDeclined: updatedUsers));
  }

  Future<void> acceptAgain(User user) async {
    removeMatch(user.matchId ?? "");
    await homeRepository.sentRequest(user.matchId ?? "", user.userId ?? "");
  }
}
