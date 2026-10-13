class AppConstants {
  AppConstants._();

  static const String apiBaseUrl =  String.fromEnvironment('API_BASE_URL',defaultValue: 'http://127.0.0.1:8000/api');
  static const String wsBaseUrl = String.fromEnvironment('WS_BASE_URL',defaultValue: 'ws://127.0.0.1:8000/api');

  static const Duration connectTimeout =  Duration(seconds:15);
  static const Duration receiveTimeout =  Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  static const int defaultPageSize = 15;
  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUserUuid = 'user_uuid';
  static const String prefIsOnboarded = 'is_onboarded';
  static const String prefUserType = 'user_type';
  static const String prefThemeMode = 'theme_mode';
  static const String prefLastSearchLat = 'last_search_lat';
  static const String prefLastSearchLng = 'last_search_lng';
  static const String prefLastSearchCity = 'last_search_city';
  static const String prefNotificationsOn = 'notifications_on';


  static const String hiveBoxUser          = 'user_box';
  static const String hiveBoxBusinesses    = 'businesses_box';
  static const String hiveBoxServices      = 'services_box';
  static const String hiveBoxAppointments  = 'appointments_box';
  static const String hiveBoxChatQueue     = 'chat_queue_box';
  static const String hiveBoxCategories    = 'categories_box';
  static const String hiveBoxCart          = 'cart_box';

  static const double defaultLat  = -1.2921;
  static const double defaultLng  = 36.8219;
  static const double defaultSearchRadiusKm = 10.0;

  static const int minAdvanceBookingMinutes   = 120;
  static const int maxFutureBookingDays       = 90;
  static const int cancellationDeadlineHours  = 24;
  static const int noShowStrikesBeforeBan     = 3;
  static const int appointmentBufferMinutes   = 15;

  static const double monthlyPlanAmountKes = 479.00;
}