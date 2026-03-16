// ignore_for_file: dead_code

import 'package:swan_match/core/storage/app_prefs.dart';
import 'package:swan_match/core/storage/pref_names.dart';

class SubscriptionManager {
  SubscriptionManager._();

  static final SubscriptionManager _instance = SubscriptionManager._();

  factory SubscriptionManager() => _instance;

  static SubscriptionManager get I => _instance;

  bool _subscriptionActive = false;
  String? _subscriptionPlan;
  DateTime? _subscriptionExpire;
  int _sentRequests = 0;

  bool get subscriptionActive => _subscriptionActive;
  String? get subscriptionPlan => _subscriptionPlan;
  DateTime? get subscriptionExpire => _subscriptionExpire;
  int get sentRequests => _sentRequests;

  /// ---------------- LOAD ----------------

  Future<void> load() async {
    _subscriptionActive = AppPrefs.getBool(PrefNames.subscriptionActive);

    _subscriptionPlan = AppPrefs.getString(PrefNames.subscriptionPlan);

    _sentRequests = AppPrefs.getInt(PrefNames.sentRequests);

    final expire = AppPrefs.getString(PrefNames.subscriptionExpire);

    if (expire.isNotEmpty) {
      _subscriptionExpire = DateTime.tryParse(expire);
    }

    _validate();
  }

  /// ---------------- VALIDATE ----------------

  void _validate() {
    if (!_subscriptionActive) return;

    if (_subscriptionExpire == null) {
      _subscriptionActive = false;
      return;
    }

    if (_subscriptionExpire!.isBefore(DateTime.now())) {
      _subscriptionActive = false;
    }
  }

  /// ---------------- CHECK ----------------

  bool hasActiveSubscription() {
    _validate();
    return _subscriptionActive;
  }

  /// free users limit example
  bool canSendRequest({int freeLimit = 10}) {
    if (hasActiveSubscription()) return true;

    return _sentRequests < freeLimit;
  }

  /// ---------------- UPDATE ----------------

  Future<void> update({
    required bool active,
    String? plan,
    DateTime? expire,
    int? sentRequests,
  }) async {
    _subscriptionActive = active;
    _subscriptionPlan = plan;
    _subscriptionExpire = expire;

    if (sentRequests != null) {
      _sentRequests = sentRequests;
    }

    await AppPrefs.setBool(PrefNames.subscriptionActive, active);

    if (plan != null) {
      await AppPrefs.setString(PrefNames.subscriptionPlan, plan);
    }

    if (expire != null) {
      await AppPrefs.setString(
        PrefNames.subscriptionExpire,
        expire.toIso8601String(),
      );
    }

    if (sentRequests != null) {
      await AppPrefs.setInt(PrefNames.sentRequests, sentRequests);
    }
  }

  Future<void> incrementSentRequests() async {
    _sentRequests += 1;

    await AppPrefs.setInt(PrefNames.sentRequests, _sentRequests);
  }

  /// ---------------- CLEAR ----------------

  Future<void> clear() async {
    await AppPrefs.remove(PrefNames.subscriptionActive);
    await AppPrefs.remove(PrefNames.subscriptionPlan);
    await AppPrefs.remove(PrefNames.subscriptionExpire);
    await AppPrefs.remove(PrefNames.sentRequests);

    _subscriptionActive = false;
    _subscriptionPlan = null;
    _subscriptionExpire = null;
    _sentRequests = 0;
  }
}
