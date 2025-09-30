class ApiPaths {
  // المسار الأساسي للـ API
  static const String baseUrl = 'https://api.shoglana.com/v1';
  
  // مسارات المصادقة
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh-token';
  
  // مسارات المستخدمين والصنايعية
  static const String users = '/users';
  static const String userProfile = '/users/profile';
  static const String workers = '/workers';
  static const String workerProfile = '/workers/profile';
  static const String workersByService = '/workers/service';
  static const String workersByLocation = '/workers/location';
  static const String workersByRating = '/workers/rating';
  
  // مسارات الخدمات
  static const String services = '/services';
  static const String categories = '/categories';
  
  // مسارات الطلبات
  static const String orders = '/orders';
  static const String userOrders = '/orders/user';
  static const String workerOrders = '/orders/worker';
  static const String clientOrders = '/orders/client';
  static const String orderStatus = '/orders/status';
  static const String orderAccept = '/orders/accept';
  static const String orderReject = '/orders/reject';
  static const String orderComplete = '/orders/complete';
  static const String orderCancel = '/orders/cancel';
  static const String orderPhotos = '/orders/photos';
  static const String time_trackings = '/time-trackings';
  
  // مسارات الإشعارات
  static const String notifications = '/notifications';
  static const String notificationRead = '/notifications/read';
  static const String notificationSettings = '/notifications/settings';
  
  // مسارات المحادثات
  static const String chats = '/chats';
  static const String messages = '/messages';
  static const String readMessages = '/messages/read';
  
  // مسارات التقييم والمراجعات
  static const String reviews = '/reviews';
  static const String reviewsByWorker = '/reviews/worker';
  static const String reviewsByClient = '/reviews/client';
  
  // مسارات العناوين
  static const String addresses = '/addresses';
  static const String nearbyWorkers = '/nearby/workers';
  static const String locationSearch = '/location/search';
} 