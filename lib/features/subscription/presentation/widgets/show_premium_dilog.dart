import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:swan_match/core/router/route_names.dart';
import 'package:swan_match/core/theme/app_colors.dart';
import 'package:swan_match/shared/widgets/my_text.dart';

Future<bool?> showPremiumPaymentDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),

        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withOpacity(0.8),
                      Color(0xFFFF5C7D).withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                ),

                child: Column(
                  children: [
                    /// ICON CIRCLE
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        // ignore: deprecated_member_use
                        color: Colors.white.withOpacity(.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.workspace_premium,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),

                    const SizedBox(height: 10),

                    MyText(
                      text: "Go Premium",
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ],
                ),
              ),

              /// BODY
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    MyText(
                      text: "Unlock premium features to continue",
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      textAlignment: TextAlign.center,
                      color: AppColors.textPrimary,
                    ),

                    const SizedBox(height: 14),

                    /// FEATURES BOX
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          _feature("Unlimited chat"),
                          _feature("See who liked you"),
                          _feature("More matches"),
                          _feature("Priority profile"),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              /// BUTTONS
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          side: const BorderSide(color: AppColors.border),
                        ),
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          }
                        },
                        child: MyText(
                          text: "Later",
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          }
                          context.push(RouteNames.subscriptionPlan);
                        },
                        child: MyText(
                          text: "Continue",
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _feature(String text) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        const Icon(Icons.check_circle, size: 16, color: AppColors.primary),
        const SizedBox(width: 6),
        Expanded(
          child: MyText(text: text, color: AppColors.textPrimary),
        ),
      ],
    ),
  );
}
