import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:swan_match/core/constants/api_constants.dart';
import 'package:swan_match/core/network/api_client.dart';
import 'package:swan_match/core/services/subscription_manager.dart';
import 'package:swan_match/core/storage/app_prefs.dart';
import 'package:swan_match/core/storage/pref_names.dart';
import 'package:swan_match/features/auth/data/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final ApiClient api;

  AuthRepositoryImpl(this.api);

  @override
  Future<void> sendEmailOtp(String email) async {
    try {
      await api.post(ApiConstants.sendEmailOtp, data: {'email': email});
    } on DioException catch (e) {
      throw e.message ?? 'Something went wrong';
    }
  }

  @override
  Future<void> verifyEmailOtp({
    required String email,
    required String otp,
  }) async {
    log('verifyEmailOtp → email: $email, otp: $otp');

    try {
      await api.post(
        ApiConstants.verifyEmailOtp,
        data: {'email': email, 'otp': otp},
      );
    } on DioException catch (e) {
      throw e.message ?? 'Something went wrong';
    }
  }

  @override
  Future<void> sendPhoneOtp(String phone) async {
    try {
      await api.post(ApiConstants.sendPhoneOtp, data: {'phone': phone});
    } on DioException catch (e) {
      throw e.message ?? 'Something went wrong';
    }
  }

  @override
  Future<void> verifyPhoneOtp({
    required String phone,
    required String otp,
  }) async {
    try {
      await api.post(
        ApiConstants.verifyPhoneOtp,
        data: {'phone': phone, 'otp': otp},
      );
    } on DioException catch (e) {
      log(e.toString());
      throw e.message ?? 'Something went wrong';
    }
  }

  @override
  Future<void> createUser({
    required String phone,
    required String email,
    required String password,
    required bool emailVerified,
    required bool phoneVerified,
  }) async {
    try {
      final response = await api.post(
        ApiConstants.createUser,
        data: {
          'phone': phone,
          'email': email,
          'password': password,
          'phone_verified': phoneVerified,
          'email_verified': emailVerified,
        },
      );

      var data = response.data['data'];
      await AppPrefs.setString(PrefNames.authToken, data['access_token']);
      var user = data['user'];
      await AppPrefs.setString(PrefNames.userId, user['user_id']);
      await AppPrefs.setString(PrefNames.email, user['email']);
      await AppPrefs.setString(PrefNames.phone, user['phone']);
      await AppPrefs.setBool(PrefNames.isActive, user['is_active']);

      await AppPrefs.setBool(
        PrefNames.showOnlineStatus,
        user['show_online_status'],
      );

      await AppPrefs.setBool(PrefNames.showEmail, user['show_email']);

      await AppPrefs.setBool(PrefNames.showPhone, user['show_phone']);

      await AppPrefs.setString(
        PrefNames.photoVisibility,
        user['photo_visibility'],
      );

      await AppPrefs.setBool(
        PrefNames.onboardingCompleted,
        user['onboarding_completed'],
      );

      await SubscriptionManager.I.update(
        active: user['subscription_active'] ?? false,
        plan: user['subscription_plan'],
        expire: user['subscription_expire'] != null
            ? DateTime.parse(user['subscription_expire'])
            : null,
        sentRequests: user['sent_requests'] ?? 0,
      );

      await AppPrefs.setBool(PrefNames.isLoggedIn, true);
    } on DioException catch (e) {
      throw e.message ?? 'Something went wrong';
    }
  }

  @override
  Future<void> sendLoginOtp(String identifier) async {
    try {
      await api.post(
        ApiConstants.sendLoginOtp,
        data: {'identifier': identifier},
      );
    } on DioException catch (e) {
      throw e.message ?? 'Something went wrong';
    }
  }

  @override
  Future<void> sendForgotOtp({String? email, String? phone}) async {
    try {
      await api.post(
        ApiConstants.sendForgotOtp,
        data: {
          if (email != null) "email": email,
          if (phone != null) "phone": phone,
        },
      );
    } on DioException catch (e) {
      throw e.message ?? "Something went wrong";
    }
  }

  @override
  Future<void> verifyForgotOtp({
    String? email,
    String? phone,
    required String otp,
  }) async {
    try {
      await api.post(
        ApiConstants.verifyForgotOtp,
        data: {
          if (email != null) "email": email,
          if (phone != null) "phone": phone,
          "otp": otp,
        },
      );
    } on DioException catch (e) {
      throw e.message ?? "Something went wrong";
    }
  }

  @override
  Future<void> loginWithPassword({
    required String identifier,

    required String password,
  }) async {
    try {
      final response = await api.post(
        ApiConstants.loginEndpoint,
        data: {'identifier': identifier, 'password': password},
      );

      var data = response.data['data'];
      await AppPrefs.setString(PrefNames.authToken, data['access_token']);
      var user = data['user'];
      await AppPrefs.setString(PrefNames.userId, user['user_id']);
      await AppPrefs.setString(PrefNames.email, user['email']);
      await AppPrefs.setString(PrefNames.phone, user['phone']);

      await AppPrefs.setBool(PrefNames.isActive, user['is_active']);

      await AppPrefs.setBool(
        PrefNames.showOnlineStatus,
        user['show_online_status'],
      );

      await AppPrefs.setBool(PrefNames.showEmail, user['show_email']);

      await AppPrefs.setBool(PrefNames.showPhone, user['show_phone']);

      await AppPrefs.setString(
        PrefNames.photoVisibility,
        user['photo_visibility'],
      );

      await AppPrefs.setBool(
        PrefNames.onboardingCompleted,
        user['onboarding_completed'],
      );

      await SubscriptionManager.I.update(
        active: user['subscription_active'] ?? false,
        plan: user['subscription_plan'],
        expire: user['subscription_expire'] != null
            ? DateTime.parse(user['subscription_expire'])
            : null,
        sentRequests: user['sent_requests'] ?? 0,
      );

      await AppPrefs.setString(
        PrefNames.userProfile,
        jsonEncode(user['profile']),
      );

      await AppPrefs.setBool(PrefNames.isLoggedIn, true);
    } on DioException catch (e) {
      throw e.message ?? 'Something went wrong';
    }
  }

  @override
  Future<void> changePassword({
    String? email,
    String? phone,
    required String password,
  }) async {
    try {
      await api.post(
        ApiConstants.changePassword,
        data: {
          if (email != null) "email": email,
          if (phone != null) "phone": phone,
          "password": password,
        },
      );
    } on DioException catch (e) {
      throw e.message ?? "Something went wrong";
    }
  }

  @override
  Future<void> fetchAndStoreCurrentUserDetails() async {
    try {
      final res = await api.get(ApiConstants.getMe);
      final data = res.data["data"];
      if (data != null && data["user"] != null) {
        final user = data["user"];
        await AppPrefs.setString(PrefNames.userId, user['user_id'] ?? '');
        await AppPrefs.setString(PrefNames.email, user['email'] ?? '');
        await AppPrefs.setString(PrefNames.phone, user['phone'] ?? '');

        await AppPrefs.setBool(PrefNames.isActive, user['is_active'] ?? false);

        await AppPrefs.setBool(
          PrefNames.showOnlineStatus,
          user['show_online_status'] ?? false,
        );

        await AppPrefs.setBool(PrefNames.showEmail, user['show_email'] ?? false);

        await AppPrefs.setBool(PrefNames.showPhone, user['show_phone'] ?? false);

        await AppPrefs.setString(
          PrefNames.photoVisibility,
          user['photo_visibility'] ?? '',
        );

        await AppPrefs.setBool(
          PrefNames.onboardingCompleted,
          user['onboarding_completed'] ?? false,
        );

        await SubscriptionManager.I.update(
          active: user['subscription_active'] ?? false,
          plan: user['subscription_plan'],
          expire: user['subscription_expire'] != null
              ? DateTime.tryParse(user['subscription_expire'])
              : null,
          sentRequests: user['sent_requests'] ?? 0,
        );

        if (user['profile'] != null) {
          await AppPrefs.setString(
            PrefNames.userProfile,
            jsonEncode(user['profile']),
          );
        }
      }
    } on DioException catch (e) {
      throw e.message ?? "Something went wrong";
    }
  }
}
