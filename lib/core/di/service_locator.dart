import 'package:get_it/get_it.dart';
import 'package:swan_match/core/locale/locale_cubit.dart';
import 'package:swan_match/core/network/api_client.dart';
import 'package:swan_match/core/services/socket_service.dart';
import 'package:swan_match/core/services/subscription_manager.dart';
import 'package:swan_match/core/services/supabase_service.dart';
import 'package:swan_match/core/storage/app_prefs.dart';
import 'package:swan_match/core/storage/squlite_db_storage.dart';
import 'package:swan_match/features/auth/cubit/auth_cubit.dart';
import 'package:swan_match/features/auth/cubit/ui_cubit.dart';
import 'package:swan_match/features/auth/data/auth_repository.dart';
import 'package:swan_match/features/auth/data/auth_repository_impl.dart';
import 'package:swan_match/features/chat/cubit/chat_cubit.dart';
import 'package:swan_match/features/chat/cubit/chat_list_cubit.dart';
import 'package:swan_match/features/chat/data/chat_Repository.dart';
import 'package:swan_match/features/chat/data/chat_repository_impl.dart';
import 'package:swan_match/features/home/cubit/home_cubit.dart';
import 'package:swan_match/features/home/data/home_repository.dart';
import 'package:swan_match/features/home/data/home_repository_impl.dart';
import 'package:swan_match/features/matches/cubit/blocked_ignored_cubit.dart';
import 'package:swan_match/features/matches/cubit/declined_requests_cubit.dart';
import 'package:swan_match/features/matches/data/matches_repository.dart';
import 'package:swan_match/features/matches/data/matches_repository_impl.dart';
import 'package:swan_match/features/matches/cubit/matches_cubit.dart';
import 'package:swan_match/features/onboarding/cubit/onboarding_form_cubit.dart';
import 'package:swan_match/features/onboarding/data/onboarding_repository.dart';
import 'package:swan_match/features/onboarding/data/onboarding_repository_impl.dart';
import 'package:swan_match/features/settings/cubit/settings_cubit.dart';
import 'package:swan_match/features/settings/data/settings_repository.dart';
import 'package:swan_match/features/settings/data/settings_repository_impl.dart';
import 'package:swan_match/features/setup/cubit/startup_cubit.dart';
import 'package:swan_match/features/setup/data/startup_repository.dart';
import 'package:swan_match/features/subscription/cubit/subscription_cubit.dart';
import 'package:swan_match/features/subscription/data/subscription_repository.dart';
import 'package:swan_match/features/subscription/data/subscription_repository.impl.dart';

final getIt = GetIt.instance;

Future<void> setupDI() async {
  // Shared Prefs
  await AppPrefs.init();
  await SocketService.initialize();

  // Supabase
  await SupabaseService.initialize();

  await SubscriptionManager.I.load();

  getIt.registerLazySingleton(() => LocaleCubit());
  getIt.registerLazySingleton(() => SocketService());
  // Api
  getIt.registerLazySingleton(() => ApiClient());
  getIt.registerLazySingleton(() => SQLiteDbStorage());

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(getIt()),
  );

  getIt.registerLazySingleton(() => StartupRepository());

  // Cubits
  getIt.registerLazySingleton(() => StartupCubit(getIt<StartupRepository>()));
  getIt.registerFactory<OnboardingRepository>(
    () => OnboardingRepositoryImpl(getIt()),
  );

  getIt.registerFactory(
    () => OnboardingFormCubit(getIt<OnboardingRepository>()),
  );

  getIt.registerLazySingleton(() => AuthCubit(getIt<AuthRepository>()));

  getIt.registerFactory(() => UiCubit());

  getIt.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(getIt<SQLiteDbStorage>(), getIt()),
  );

  getIt.registerLazySingleton(() => HomeCubit(getIt<HomeRepository>()));

  getIt.registerLazySingleton<MatchRepository>(
    () => MatchRepositoryImpl(getIt<SQLiteDbStorage>(), getIt()),
  );
  getIt.registerLazySingleton(
    () => MatchesCubit(getIt<MatchRepository>(), getIt<HomeRepository>()),
  );

  getIt.registerFactory<SettingsRepository>(
    () => SettingsRepositoryImpl(getIt()),
  );

  getIt.registerFactory(() => SettingsCubit(getIt<SettingsRepository>()));

  getIt.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(getIt()),
  );

  getIt.registerLazySingleton(() => ChatListCubit(getIt<ChatRepository>()));

  getIt.registerFactory(
    () => ChatCubit(
      getIt<SocketService>(),
      getIt<ChatRepository>(),
      getIt<MatchRepository>(),
    ),
  );

  getIt.registerFactory(() => DeclinedRequestsCubit(getIt<HomeRepository>()));

  getIt.registerFactory(
    () =>
        BlockedIgnoredCubit(getIt<HomeRepository>(), getIt<MatchRepository>()),
  );

  // Subscription
  getIt.registerLazySingleton<SubscriptionRepository>(
    () => SubscriptionRepositoryImpl(getIt()),
  );
  getIt.registerFactory(() => SubscriptionCubit(getIt<SubscriptionRepository>()));
}
