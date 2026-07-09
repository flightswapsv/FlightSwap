class ApiEndpoints {
  // Authentication
  static const registrationOptions = '/api/registration-options';
  static const register = '/api/register';
  static const login = '/api/login';
  static const verifyOtp = '/api/verify-otp';
  static const resendOtp = '/api/resend-otp';
  static const logout = '/api/logout';
  static const refreshToken = '/api/refresh-token';
  
  // Password Reset
  static const passwordForgot = '/api/password/forgot';
  static const passwordValidateToken = '/api/password/validate-token';
  static const passwordReset = '/api/password/reset';
  static const passwordChange = '/api/password/change';

  // Biometric
  static const biometricSetupCode = '/api/auth/setup-code';
  static const biometricLoginCode = '/api/auth/login-code';
  static const biometricSetupFaceId = '/api/auth/setup-faceid';
  static const biometricLoginFaceId = '/api/auth/login-faceid';
  static const biometricStatus = '/api/auth/biometric-status';
  static const biometricDisable = '/api/auth/disable-biometric';

  // User Settings
  static const userNotificationSettings = '/api/user/notification-settings';
  static const userPrivacySettings = '/api/user/privacy-settings';
  static const userTripPreferences = '/api/user/trip-preferences';

  // Subscriptions & Payments
  static const subscriptionPlans = '/api/subscription/plans';
  static const subscriptionSubscribe = '/api/subscription/subscribe';
  static const subscriptionStatus = '/api/subscription/status';
  static const subscriptionCancel = '/api/subscription/cancel';
  static const paymentHistory = '/api/payment/history';

  // Profile & Users
  static const userProfile = '/api/user';
  static String userDetails(int id) => '/api/users/$id';
  static const users = '/api/users';
  static const registerDeviceToken = '/api/user/device-token';
  static const updateProfile = '/api/update-profile';
  static const reportUser = '/api/report-user';
  static const myReports = '/api/my-reports';

  // Trips & Swaps
  static const myTrips = '/api/my-trips';
  static String tripDetails(int id) => '/api/trip-details/$id';
  static const browseTrips = '/api/browse-trips';
  static const publishTrip = '/api/publish-trip';
  static const requestSwap = '/api/request-swap';
  static String confirmSwap(int id) => '/api/confirm-swap/$id';
  static String rejectSwap(int id) => '/api/reject-swap/$id';
  static const swapHistory = '/api/swap-history';

  // Favorites
  static const favorites = '/api/favorites';
  static String favorite(int tripId) => '/api/favorites/$tripId';

  // Vacations
  static const vacationSwaps = '/api/vacation-swaps';
  static const vacationSwapRequest = '/api/vacation-swaps/request';
  static const vacationSwapFavorite = '/api/vacation-swaps/favorite';
  static const publishVacation = '/api/publish-vacation';
  static const myVacations = '/api/my-vacations';
  static const browseVacations = '/api/browse-vacations';

  // Chat
  static const conversations = '/api/conversations';
  static const chatConversations = '/api/chat/conversations';
  static String messages(int id) => '/api/messages/$id';
  static String chatMessages(int id) => '/api/chat/messages/$id';
  static const sendMessage = '/api/send-message';
  static const chatSend = '/api/chat/send';
  static const chatUnreadCount = '/api/chat/unread-count';
  static const chatMarkRead = '/api/chat/mark-read';
  static String markMessagesRead(int id) => '/api/messages/$id/read';

  // Notifications
  static const notifications = '/api/notifications';
  static const sendNotification = '/api/notifications/send';
  static String markNotificationRead(int id) => '/api/notifications/$id/read';
}
