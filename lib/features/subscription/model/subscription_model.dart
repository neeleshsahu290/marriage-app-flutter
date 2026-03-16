class SubscriptionModel {
  final bool active;
  final String? plan;
  final DateTime? expire;

  SubscriptionModel({required this.active, this.plan, this.expire});

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      active: json["active"] ?? false,
      plan: json["plan"],
      expire: json["expire"] != null ? DateTime.parse(json["expire"]) : null,
    );
  }
}
