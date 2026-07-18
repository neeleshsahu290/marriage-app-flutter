import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:swan_match/core/di/service_locator.dart';
import 'package:swan_match/features/auth/data/auth_repository.dart';
import 'package:swan_match/core/services/razorpay_payment_service.dart';
import 'package:swan_match/core/services/subscription_manager.dart';
import 'package:swan_match/core/storage/app_prefs.dart';
import 'package:swan_match/core/storage/pref_names.dart';

import 'package:swan_match/core/theme/app_colors.dart';
import 'package:swan_match/core/utils/extensions.dart';
import 'package:swan_match/features/subscription/cubit/subscription_cubit.dart';

import 'package:swan_match/features/subscription/data/subscription_plans.dart';
import 'package:swan_match/features/subscription/model/subscription_plan_model.dart';
import 'package:swan_match/features/subscription/presentation/widgets/plan_card.dart';

import 'package:swan_match/shared/widgets/buttons/primarybutton.dart';
import 'package:swan_match/shared/widgets/common/custom_app_bar.dart';
import 'package:swan_match/shared/widgets/loaders/app_loader.dart';
import 'package:fluttertoast/fluttertoast.dart';

class SubscriptionPlanScreen extends StatefulWidget {
  const SubscriptionPlanScreen({super.key});

  @override
  State<SubscriptionPlanScreen> createState() => _SubscriptionPlanScreenState();
}

class _SubscriptionPlanScreenState extends State<SubscriptionPlanScreen> {
  int selectedIndex = -1;

  SubscriptionPlanModel get selectedPlan => subscriptionPlans[selectedIndex];

  int _getPlanRank(String? planId) {
    switch (planId) {
      case 'monthly':
        return 1;
      case 'six_months':
        return 2;
      case 'yearly':
        return 3;
      default:
        return 0;
    }
  }

  bool get _isSubscribeDisabled {
    if (selectedIndex == -1) return true;
    if (!SubscriptionManager.I.hasActiveSubscription()) return false;

    final currentPlan = SubscriptionManager.I.subscriptionPlan;
    final currentRank = _getPlanRank(currentPlan);
    final selectedRank = _getPlanRank(selectedPlan.id);

    return selectedRank <= currentRank;
  }

  String get _buttonText {
    if (SubscriptionManager.I.hasActiveSubscription() && selectedIndex != -1) {
      final currentPlan = SubscriptionManager.I.subscriptionPlan;
      final currentRank = _getPlanRank(currentPlan);
      final selectedRank = _getPlanRank(selectedPlan.id);

      if (selectedRank > currentRank) {
        return "Upgrade Current Plan";
      }
    }
    return context.tr.subscribeButton;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: CustomAppBar(
        title: context.tr.subscriptionTitle,
        onBackPressed: () => context.pop(),
      ),

      body: Column(
        children: [
          const SizedBox(height: 12),

          /// TOP STATUS BANNER
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: SubscriptionManager.I.hasActiveSubscription()
                  ? Colors.amber.shade700
                  : AppColors.secondary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (SubscriptionManager.I.hasActiveSubscription()) ...[
                  const Icon(Icons.workspace_premium, color: Colors.white, size: 16),
                  const SizedBox(width: 4),
                ],
                Text(
                  SubscriptionManager.I.hasActiveSubscription()
                      ? "Upgrade your plan to enjoy more services"
                      : context.tr.freeTrialText,
                  style: TextStyle(
                    color: SubscriptionManager.I.hasActiveSubscription()
                        ? Colors.white
                        : Colors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          /// PLANS
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: subscriptionPlans.length,
              itemBuilder: (context, i) {
                final plan = subscriptionPlans[i];

                String? badgeText;
                Color? badgeColor;

                if (SubscriptionManager.I.hasActiveSubscription()) {
                  final currentPlan = SubscriptionManager.I.subscriptionPlan;
                  final currentRank = _getPlanRank(currentPlan);
                  final planRank = _getPlanRank(plan.id);

                  if (planRank == currentRank) {
                    badgeText = "Current";
                    badgeColor = Colors.green;
                  } else if (planRank < currentRank) {
                    badgeText = "Lesser Plan";
                    badgeColor = Colors.orange;
                  } else {
                    badgeText = "Upgrade";
                    badgeColor = AppColors.primary;
                  }
                }

                final bool isActivePlan = SubscriptionManager.I.hasActiveSubscription() &&
                    SubscriptionManager.I.subscriptionPlan == plan.id;

                return PlanCard(
                  selected: selectedIndex == i,
                  onTap: () {
                    setState(() {
                      selectedIndex = i;
                    });
                  },
                  title: plan.title,
                  price: "\$${plan.price}",
                  duration: plan.duration,
                  best: plan.best,
                  badgeText: badgeText,
                  badgeColor: badgeColor,
                  isActive: isActivePlan,
                );
              },
            ),
          ),

          if (SubscriptionManager.I.hasActiveSubscription() && selectedIndex != -1) ...[
            if (_getPlanRank(selectedPlan.id) < _getPlanRank(SubscriptionManager.I.subscriptionPlan)) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.amber.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: Colors.amber.shade800, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Warning: The selected plan is a lesser plan than your current active plan.",
                          style: TextStyle(
                            color: Colors.amber.shade900,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],

          /// SUBSCRIBE BUTTON
          PrimaryButton(
            isDisabled: _isSubscribeDisabled,
            btnText: _buttonText,
            onPressed: _isSubscribeDisabled
                ? null
                : () async {
                    final plan = selectedPlan;
                    final subscriptionCubit = context.read<SubscriptionCubit>();

                    showCustomProgressDialog(context, message: "Creating order...");

                    // 1. Create order on the backend
                    final orderData = await subscriptionCubit.createRazorpayOrder(plan: plan.id);
                    
                    if (context.mounted) {
                      dismissCustomProgressDialog(context);
                    }

                    if (orderData == null) {
                      Fluttertoast.showToast(msg: "Failed to create payment order. Try again.");
                      return;
                    }

                    final orderId = orderData["id"];
                    final amount = orderData["amount"];
                    final currency = orderData["currency"];
                    final key = orderData["key"];
                    final email = AppPrefs.getString(PrefNames.email);
                    final phone = AppPrefs.getString(PrefNames.phone);

                    // 2. Open Razorpay Checkout SDK
                    final paymentResult = await RazorpayPaymentService.startPayment(
                      orderId: orderId,
                      amount: amount,
                      key: key,
                      planName: plan.title,
                      email: email,
                      phone: phone,
                    );

                    if (paymentResult == null) {
                      Fluttertoast.showToast(msg: "Payment cancelled or failed.");
                      return;
                    }

                    // 3. Verify Payment and Activate Subscription
                    if (context.mounted) {
                      showCustomProgressDialog(context, message: "Verifying payment...");

                      bool verified = await subscriptionCubit.verifyRazorpayPayment(
                        plan: plan.id,
                        orderId: paymentResult["razorpay_order_id"],
                        paymentId: paymentResult["razorpay_payment_id"],
                        signature: paymentResult["razorpay_signature"],
                      );
                      
                      if (context.mounted) {
                        dismissCustomProgressDialog(context);
                        if (verified) {
                          try {
                            await getIt<AuthRepository>().fetchAndStoreCurrentUserDetails();
                          } catch (e) {
                            debugPrint("Failed to refresh user details: $e");
                          }
                          Fluttertoast.showToast(msg: "Subscription activated successfully!");
                          context.pop();
                        } else {
                          Fluttertoast.showToast(msg: "Payment verification failed.");
                        }
                      }
                    }
                  },
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
