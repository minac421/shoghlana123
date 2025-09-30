class ApiConstants {
  static const String baseUrl = 'https://api.shoglana.com/api/v1'; // هذا عنوان وهمي
  
  // رؤوس الطلبات HTTP
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  // إضافة رؤوس التوثيق
  static Map<String, String> getAuthHeaders(String token) {
    return {
      ...headers,
      'Authorization': 'Bearer $token',
    };
  }
} 