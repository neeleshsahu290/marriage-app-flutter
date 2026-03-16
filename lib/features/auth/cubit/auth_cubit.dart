// ignore_for_file: use_build_context_synchronously

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swan_match/core/utils/extensions.dart';
import 'package:swan_match/core/utils/utils.dart';
import 'package:swan_match/core/utils/validator_utils.dart';
import 'package:swan_match/features/auth/data/auth_repository.dart';

import '../../../main.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repository;

  AuthCubit(this.repository) : super(AuthState.initial());

  // Login User
  Future<bool> loginUser({
    required String identifier,
    required String password,
  }) async {
    try {
      await repository.loginWithPassword(
        identifier: identifier,
        password: password,
      );
      return true;
    } catch (e) {
      Utils.showError(e.toString());
      return false;
    }
  }

  // Send Email OTP
  Future<bool> sendEmailOtp(String email) async {
    try {
      await repository.sendEmailOtp(email);
      emit(state.copyWith(email: email));
      return true;
    } catch (e) {
      Utils.showError(e.toString());
      return false;
    }
  }

  // Send Phone OTP
  Future<bool> sendPhoneOtp(String? phone) async {
    try {
      await repository.sendPhoneOtp(phone ?? state.phone);
      emit(state.copyWith(phone: phone));

      return true;
    } catch (e) {
      Utils.showError(e.toString());
      return false;
    }
  }

  // Verify Email OTP
  Future<bool> verifyEmailOtp({required String otp}) async {
    try {
      await repository.verifyEmailOtp(email: state.email, otp: otp);
      emit(state.copyWith(emailVerified: true));
      Utils.showSuccess(globalContext.tr.emailVerified);

      return true;
    } catch (e) {
      Utils.showError(e.toString());
      return false;
    }
  }

  // Verify Phone OTP
  Future<bool> verifyPhoneOtp({required String otp}) async {
    try {
      await repository.verifyPhoneOtp(phone: state.phone, otp: otp);
      emit(state.copyWith(phoneVerified: true));
      Utils.showSuccess(globalContext.tr.phoneVerified);
      return true;
    } catch (e) {
      Utils.showError(e.toString());
      return false;
    }
  }

  // Create User
  Future<bool> createUser({required String password}) async {
    try {
      await repository.createUser(
        phone: state.phone,
        email: state.email,
        password: password,
        phoneVerified: state.phoneVerified,
        emailVerified: state.emailVerified,
      );
      Utils.showSuccess(globalContext.tr.profileCreatedReady);
      return true;
    } catch (e) {
      Utils.showError(e.toString());
      return false;
    }
  }

  Future<bool> sendForgotEmailOrPhone(String value) async {
    try {
      final type = ValidatorUtils.checkIdentifier(value);

      if (type == IdentifierType.email) {
        return await sendForgotOtp(email: value);
      }

      if (type == IdentifierType.phone) {
        return await sendForgotOtp(phone: value);
      }

      Utils.showError("Enter valid email or phone");
      return false;
    } catch (e) {
      Utils.showError(e.toString());
      return false;
    }
  }

  // SEND FORGOT OTP
  Future<bool> sendForgotOtp({String? email, String? phone}) async {
    try {
      await repository.sendForgotOtp(email: email, phone: phone);

      emit(
        state.copyWith(
          email: email ?? state.email,
          phone: phone ?? state.phone,
        ),
      );

      return true;
    } catch (e) {
      Utils.showError(e.toString());
      return false;
    }
  }

  // VERIFY FORGOT OTP
  Future<bool> verifyForgotOtp({required String otp}) async {
    try {
      await repository.verifyForgotOtp(
        email: state.email,
        phone: state.phone,
        otp: otp,
      );

      Utils.showSuccess("OTP verified");

      return true;
    } catch (e) {
      Utils.showError(e.toString());
      return false;
    }
  }

  Future<bool> changePassword(String password) async {
    try {
      await repository.changePassword(
        email: state.email,
        phone: state.phone,
        password: password,
      );

      Utils.showSuccess("Password changed");

      return true;
    } catch (e) {
      Utils.showError(e.toString());
      return false;
    }
  }
}
