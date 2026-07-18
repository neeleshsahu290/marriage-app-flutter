class ApiConstants {
  ApiConstants._();

  static const bool isProd = false;
  // static const String host = isProd
  //     ? "marriage-app-backend.onrender.com"
  //     : "192.168.29.39:4000";
  static const String host = isProd
      ? 'https://marriage-app-backend.onrender.com'
      : 'http://192.168.29.163:4000';

  static String get apiBase => "$host/api";

  static String get socketBase => host;

  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String userProfileEndpoint = '/user/profile';

  static const String sendEmailOtp = "/auth/send-email-otp";
  static const String verifyEmailOtp = "/auth/verify-email-otp";
  static const String createUser = "/auth/users";

  static const String sendPhoneOtp = "/auth/send-phone-otp";
  static const String verifyPhoneOtp = "/auth/verify-phone-otp";

  static const String sendForgotOtp = "/auth/send-forgot-otp";
  static const String verifyForgotOtp = "/auth/verify-forgot-otp";

  static const String changePassword = "/auth/change-password";

  static const String getAllMatches = "/matches/all";

  static String sendLoginOtp = "";

  static const String updateUserFeild = "/users/update-field";

  static const String updateUserFeilds = "/users/update-fields";

  static const String createMatches = "/matches/create-matches";

  static const String sendRequest = "/matches/send";
  static const String passRequest = "/matches/pass";
  static const String changeStatus = "/matches/status";
  static const String blockRequest = "/matches/block";

  static String saveProfile = "/users/profile";

  static String updatePreferences = "/users/preferences";

  static String createConversation = "/chats/create";
  static String getConversationsList = "/chats/list";

  static String getMessages = "/chats/messages";

  static const createSubscription = "/subscription/create-subscription";

  static const checkSubscription = "/subscription/check-subscription";

  static const cancelSubscription = "/subscription/cancel-subscription";

  // Razorpay
  static const createRazorpayOrder = "/subscription/razorpay/order";
  static const verifyRazorpayPayment = "/subscription/razorpay/verify";
  static const String getMe = "/auth/me";
}
