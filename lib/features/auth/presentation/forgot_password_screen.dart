// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:swan_match/core/constants/asset_constants.dart';
import 'package:swan_match/core/router/route_names.dart';
import 'package:swan_match/core/theme/app_colors.dart';
import 'package:swan_match/core/utils/validator_utils.dart';
import 'package:swan_match/features/auth/cubit/auth_cubit.dart';
import 'package:swan_match/features/auth/cubit/ui_cubit.dart';
import 'package:swan_match/features/auth/cubit/ui_state.dart';
import 'package:swan_match/shared/widgets/buttons/primarybutton.dart';
import 'package:swan_match/shared/widgets/common/header_widget_with_icon.dart';
import 'package:swan_match/shared/widgets/inputs/primary_text_feild.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    HeaderWidgetWithIcon(
                      iconName: AssetConstants.mailIcon,
                      title: "Forgot Password",
                      descn:
                          "Enter your email or phone to receive OTP for password reset",
                    ),

                    Form(
                      key: _formKey,
                      child: PrimaryTextField(
                        controller: _controller,
                        label: "Email / Phone",
                        hintText: "Enter email or phone",

                        onChanged: (str) {
                          context.read<UiCubit>().setDisabled(
                            _formKey.currentState!.validate(),
                          );
                        },

                        prrefixIcon: AssetConstants.mailDarkIcon,

                        validator: (str) {
                          if (str == null || str.trim().isEmpty) {
                            return "Required";
                          }

                          if (!ValidatorUtils.isValidEmail(str.trim()) &&
                              !ValidatorUtils.isValidPhone(str.trim())) {
                            return "Invalid email or phone";
                          }

                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          /// BUTTON
          BlocBuilder<UiCubit, UiState>(
            builder: (context, state) {
              return PrimaryButton(
                isLoading: state.isLoading,
                isDisabled: !state.isDisabled,
                btnText: "Send OTP",
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    context.read<UiCubit>().setLoading(true);

                    bool success = await context
                        .read<AuthCubit>()
                        .sendForgotEmailOrPhone(_controller.text);

                    context.read<UiCubit>().setLoading(false);

                    if (success) {
                      context.push(RouteNames.forgotOtp);
                    }
                  }
                },
              );
            },
          ),

          SizedBox(height: 4.h),
        ],
      ),
    );
  }
}
