class SubscriptionPlanModel {
  final String id;
  final String title;
  final String price;
  final String duration;
  final bool best;

  const SubscriptionPlanModel({
    required this.id,
    required this.title,
    required this.price,
    required this.duration,
    required this.best,
  });
}
