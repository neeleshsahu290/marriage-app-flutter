import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:swan_match/core/di/service_locator.dart';
import 'package:swan_match/features/auth/data/auth_repository.dart';
import 'package:swan_match/core/services/razorpay_payment_service.dart';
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

          /// FREE TRIAL
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(context.tr.freeTrialText),
          ),

          const SizedBox(height: 16),

          /// PLANS
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: subscriptionPlans.length,
              itemBuilder: (context, i) {
                final plan = subscriptionPlans[i];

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
                );
              },
            ),
          ),

          /// SUBSCRIBE BUTTON
          PrimaryButton(
            isDisabled: selectedIndex == -1,
            btnText: context.tr.subscribeButton,
            onPressed: selectedIndex == -1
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
