class ApiEndpoints {

  static const registrationOptions = '/api/registration-options';
  static const register = '/api/register';
  static const simpleRegister = '/api/simple-register';
  static const login = '/api/login';
  static const simpleLogin = '/api/simple-login';
  static const verifyOtp = '/api/verify-otp';
  static const resendOtp = '/api/resend-otp';
  static const logout = '/api/logout';
  static const refreshToken = '/api/refresh-token';

  
  static const passwordForgot = '/api/password/forgot';
  static const passwordValidateToken = '/api/password/validate-token';
  static const passwordReset = '/api/password/reset';
  static const passwordChange = '/api/password/change';

  
  static const biometricSetupCode = '/api/auth/setup-code';
  static const biometricLoginCode = '/api/auth/login-code';
  static const biometricSetupFaceId = '/api/auth/setup-faceid';
  static const biometricLoginFaceId = '/api/auth/login-faceid';
  static const biometricStatus = '/api/auth/biometric-status';
  static const biometricDisable = '/api/auth/disable-biometric';

  
  static const userNotificationSettings = '/api/user/notification-settings';
  static const userPrivacySettings = '/api/user/privacy-settings';
  static const userTripPreferences = '/api/user/trip-preferences';

  
  static const subscriptionPlans = '/api/subscription/plans';
  static const subscriptionSubscribe = '/api/subscription/subscribe';
  static const subscriptionStatus = '/api/subscription/status';
  static const subscriptionCancel = '/api/subscription/cancel';
  static const paymentHistory = '/api/payment/history';

  
  static const userProfile = '/api/user';
  static String userDetails(int id) => '/api/users/$id';
  static const users = '/api/users';
  static const registerDeviceToken = '/api/user/device-token';
  static const updateProfile = '/api/update-profile';
  static const reportUser = '/api/report-user';
  static const myReports = '/api/my-reports';

  
  static const myTrips = '/api/my-trips';
  static String tripDetails(int id) => '/api/trip-details/$id';
  static const browseTrips = '/api/browse-trips';
  static const publishTrip = '/api/publish-trip';
  static String publishTripById(int id) => '/api/publish-trip/$id';
  static const requestSwap = '/api/request-swap';
  static String confirmSwap(int id) => '/api/confirm-swap/$id';
  static String rejectSwap(int id) => '/api/reject-swap/$id';
  static const swapHistory = '/api/swap-history';
  static String tripMatchingResults(int tripId) =>
      '/api/trips/$tripId/matching-results';
  static const searchTrips = '/api/trips/search';

  static const roster = '/api/roster';
  static const rosterUpload = '/api/roster/upload';
  static String rosterDay(int year, int month, int day) =>
      '/api/roster/$year-$month-$day';
  static const rosterAlerts = '/api/roster/alerts';
  static const matchingNotificationSettings =
      '/api/user/matching-notification-settings';

  
  static const favorites = '/api/favorites';
  static String favorite(int tripId) => '/api/favorites/$tripId';

  
  static const vacationSwaps = '/api/vacation-swaps';
  static const vacationSwapRequest = '/api/vacation-swaps/request';
  static const vacationSwapFavorite = '/api/vacation-swaps/favorite';
  static const publishVacation = '/api/publish-vacation';
  static const myVacations = '/api/my-vacations';
  static const browseVacations = '/api/browse-vacations';

  
  static const conversations = '/api/conversations';
  static const chatConversations = '/api/chat/conversations';
  static String messages(int id) => '/api/messages/$id';
  static String chatMessages(int id) => '/api/chat/messages/$id';
  static const sendMessage = '/api/send-message';
  static const chatSend = '/api/chat/send';
  static const chatUnreadCount = '/api/chat/unread-count';
  static const chatMarkRead = '/api/chat/mark-read';
  static String markMessagesRead(int id) => '/api/messages/$id/read';

  
  static const notifications = '/api/notifications';
  static const sendNotification = '/api/notifications/send';
  static String markNotificationRead(int id) => '/api/notifications/$id/read';

  
  static const supportConversation = '/api/support/conversation';
  static const supportSendMessage = '/api/support/send-message';
  static String supportMessages(int id) => '/api/support/messages/$id';

  
  static const dashboardAnalytics = '/api/dashboard/analytics';
  static const languages = '/api/languages';
}
