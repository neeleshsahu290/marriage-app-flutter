import '../model/subscription_plan_model.dart';

List<SubscriptionPlanModel> subscriptionPlans = [
  SubscriptionPlanModel(
    id: "monthly",
    title: "Monthly",
    price: "9.99",
    duration: "1 Month",
    best: false,
  ),

  SubscriptionPlanModel(
    id: "six_months",
    title: "6 Months",
    price: "40",
    duration: "6 Months",
    best: true,
  ),

  SubscriptionPlanModel(
    id: "yearly",
    title: "1 Year",
    price: "60",
    duration: "12 Months",
    best: false,
  ),
];
