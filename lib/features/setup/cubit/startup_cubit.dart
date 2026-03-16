import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:swan_match/core/di/service_locator.dart';
import 'package:swan_match/core/locale/locale_cubit.dart';
import 'package:swan_match/core/router/route_names.dart';
import 'package:swan_match/core/services/socket_service.dart';
import 'package:swan_match/core/storage/app_prefs.dart';
import 'package:swan_match/core/storage/pref_names.dart';
import 'package:swan_match/core/storage/squlite_db_storage.dart';
import 'package:swan_match/features/setup/cubit/startup_state.dart';
import 'package:swan_match/features/setup/data/startup_repository.dart';
import 'package:restart/restart.dart';

class StartupCubit extends Cubit<StartupState> {
  final StartupRepository repo;

  StartupCubit(this.repo)
    : super(
        StartupState.initial(
          splashFinished: false,
          languageSelected: repo.isLanguageDone(),
          intentSelected: repo.isIntentDone(),
          welcomeSelected: repo.isWelcomeDone(),
          isLoggedIn: repo.isLoggedIn(),
          isOnoarding: repo.isOnBoardingDone(),
          isEmailOtpSent: repo.isLoggedIn(),
        ),
      );

  Future<void> completeSplash() async {
    emit(state.copyWith(splashFinished: true));
  }

  Future<void> selectLanguage() async {
    //   await repo.setLanguageDone(languageCode: languageCode);
    emit(state.copyWith(languageSelected: true));
  }

  Future<void> completeWelcome() async {
    await repo.setWelcomeDone();

    emit(state.copyWith(welcomeSelected: true));
  }

  Future<void> loginComplete() async {
    emit(state.copyWith(isLoggedIn: true));
  }

  Future<void> userCreated() async {
    emit(state.copyWith(isEmailOtpSent: true));
  }

  Future<void> loggedIn() async {
    emit(state.copyWith(isLoggedIn: true));

    if (repo.isOnBoardingDone()) {
      emit(state.copyWith(isOnoarding: true));
    }
  }

  Future<void> setOnboardingDone() async {
    await repo.setOnboardingDone();
    emit(state.copyWith(isOnoarding: true));
  }

  Future<void> setIntentDone(String type) async {
    await AppPrefs.setString(PrefNames.marriagePriority, type);
    await repo.setIntentDone(intentType: type);
    emit(state.copyWith(intentSelected: true));
  }

  bool homeScreenMove() {
    return state.isLoggedIn && state.isOnoarding;
  }

  Future<void> logout(BuildContext context) async {
    try {
      /// 1️⃣ get language before clearing anything
      final languageCode = AppPrefs.getString(PrefNames.languageCodeKey);

      /// 2️⃣ clear session
      await repo.clearSession();

      /// 3️⃣ clear database
      await SQLiteDbStorage.clearFullDb();

      /// 4️⃣ disconnect socket
      if (getIt.isRegistered<SocketService>()) {
        getIt<SocketService>().disconnect();
      }

      /// 5️⃣ reset dependency injection
      await getIt.reset();

      /// 6️⃣ rebuild dependencies
      await setupDI();

      /// 7️⃣ restore language
      await AppPrefs.setBool(PrefNames.languageKey, true);
      await AppPrefs.setString(PrefNames.languageCodeKey, languageCode);

      /// 8️⃣ go to login
      if (context.mounted) {
        context.go(RouteNames.login);
      }
    } catch (e) {
      debugPrint("Logout error: $e");
    }
  }
}
