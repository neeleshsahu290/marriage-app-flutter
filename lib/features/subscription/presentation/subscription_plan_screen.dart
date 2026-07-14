import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:swan_match/core/services/payment_service.dart';
import 'package:swan_match/core/services/stripe_payment_service.dart';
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
                    // final success = await StripeService.instance.makePayment(
                    //   amount: 5000,
                    //   currency: "inr",
                    // );
                    final plan = selectedPlan;

                    final subscriptionCubit = context.read<SubscriptionCubit>();
                    final paymentResult =
                        await PaymentService.startPaypalPayment(
                          context: context,
                          plan: plan.id,
                          price: plan.price,
                        );

                    if (paymentResult == null) return;

                    final data = paymentResult["data"];
                    final paymentId = data["id"];
                    
                    if (context.mounted) {
                      showCustomProgressDialog(context, message: "verifying...");

                      bool subscribe = await subscriptionCubit.subscribe(
                        plan: plan.id,
                        paymentId: paymentId,
                      );
                      
                      if (context.mounted) {
                        dismissCustomProgressDialog(context);
                        if (subscribe) {
                          context.pop();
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
