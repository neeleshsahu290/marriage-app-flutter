import 'package:swan_match/core/utils/utils.dart';
import 'package:swan_match/features/chat/model/chat_model.dart';
import 'package:swan_match/features/home/data/home_repository.dart';
import 'package:swan_match/features/matches/data/matches_repository.dart';
import 'package:swan_match/features/matches/cubit/matches_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swan_match/match_status.dart';
import 'package:swan_match/shared/models/user.dart';

class MatchesCubit extends Cubit<MatchesState> {
  final MatchRepository repository;
  final HomeRepository homeRepository;

  MatchesCubit(this.repository, this.homeRepository)
    : super(MatchesState.initial());

  // ================= LOADERS =================

  Future<void> loadAllMatches() async {
    try {
      await homeRepository.getAllMatches();
      loadAll();
    } catch (e) {
      // log("error in getAllMatches $e");
      //Utils.showError("Failed to load matches. Please try again.");
    }
  }

  Future<void> loadAll() async =>
      Future.wait([loadReceived(), loadAccepted(), loadSent()]);

  Future<void> _load(
    MatchStatus status,
    void Function(List<User>) setList,
    void Function(MatchesLoadStatus) setStatus,
  ) async {
    setStatus(MatchesLoadStatus.loading);

    try {
      final list = await repository.getMatches(status.name);

      setList(list);
      setStatus(
        list.isEmpty ? MatchesLoadStatus.empty : MatchesLoadStatus.success,
      );
    } catch (e) {
      setStatus(MatchesLoadStatus.error);
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> loadReceived() async => _load(
    MatchStatus.RECIEVED,
    (list) => emit(state.copyWith(received: list)),
    (s) => emit(state.copyWith(receivedStatus: s)),
  );

  Future<void> loadAccepted() async => _load(
    MatchStatus.ACCEPTED,
    (list) => emit(state.copyWith(accepted: list)),
    (s) => emit(state.copyWith(acceptedStatus: s)),
  );

  Future<void> loadSent() async => _load(
    MatchStatus.SENT,
    (list) => emit(state.copyWith(sent: list)),
    (s) => emit(state.copyWith(sentStatus: s)),
  );

  // ================= ACTIONS =================

  Future<void> acceptRequest(String id) async {
    try {
      await repository.acceptRequest(id);
      removeRecieved(id);
      await loadAccepted();
    } catch (e) {
      Utils.showError("Failed to accept request: ${e.toString()}");
    }
  }

  Future<void> rejectRequest(String id) async {
    final originalList = List<User>.from(state.received);
    try {
      removeRecieved(id);
      await repository.rejectRequest(id);
    } catch (e) {
      emit(state.copyWith(
        received: originalList,
        receivedStatus: originalList.isEmpty ? MatchesLoadStatus.empty : MatchesLoadStatus.success,
      ));
      Utils.showError("Failed to decline request: ${e.toString()}");
    }
  }

  Future<void> removeRequest(String id) async {
    final originalList = List<User>.from(state.accepted);
    try {
      removeAccepted(id);
      await repository.revokeRequest(id);
    } catch (e) {
      emit(state.copyWith(
        accepted: originalList,
        acceptedStatus: originalList.isEmpty ? MatchesLoadStatus.empty : MatchesLoadStatus.success,
      ));
      Utils.showError("Failed to remove request: ${e.toString()}");
    }
  }

  Future<void> cancelRequest(String id) async {
    final originalList = List<User>.from(state.sent);
    try {
      removeSent(id);
      await repository.cancelRequest(id);
    } catch (e) {
      emit(state.copyWith(
        sent: originalList,
        sentStatus: originalList.isEmpty ? MatchesLoadStatus.empty : MatchesLoadStatus.success,
      ));
      Utils.showError("Failed to cancel request: ${e.toString()}");
    }
  }

  // ================= LOCAL REMOVERS =================

  void _remove(
    List<User> list,
    String id,
    void Function(List<User>) setList,
    void Function(MatchesLoadStatus) setStatus,
  ) {
    final updated = List<User>.from(list)..removeWhere((u) => u.matchId == id);

    setList(updated);
    setStatus(
      updated.isEmpty ? MatchesLoadStatus.empty : MatchesLoadStatus.success,
    );
  }

  void removeSent(String id) => _remove(
    state.sent,
    id,
    (l) => emit(state.copyWith(sent: l)),
    (s) => emit(state.copyWith(sentStatus: s)),
  );

  void removeRecieved(String id) => _remove(
    state.received,
    id,
    (l) => emit(state.copyWith(received: l)),
    (s) => emit(state.copyWith(receivedStatus: s)),
  );

  void removeAccepted(String id) => _remove(
    state.accepted,
    id,
    (l) => emit(state.copyWith(accepted: l)),
    (s) => emit(state.copyWith(acceptedStatus: s)),
  );

  Future<ChatModel?> createConversation(String matchId, String userId) async {
    try {
      return await repository.createChat(matchId, userId);
    } catch (e) {
      Utils.showError(e.toString());
    }
    return null;
  }

  Future<ChatModel?> acceptAndChat(String matchId, String userId) async {
    try {
      // accept the request
      await repository.acceptRequest(matchId);

      // remove locally from received list
      removeRecieved(matchId);

      // refresh accepted list
      await loadAccepted();

      // create conversation
      final chat = await repository.createChat(matchId, userId);

      return chat;
    } catch (e) {
      Utils.showError(e.toString());
      return null;
    }
  }
}
