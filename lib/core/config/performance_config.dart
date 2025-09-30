class PerformanceConfig {
  // إعدادات محسنة للهواتف الضعيفة
  static const bool enableAnimations = true; // يمكن تعطيلها للهواتف الضعيفة جداً
  static const int animationDurationMs = 200; // مدة قصيرة
  static const int maxCacheSize = 50; // حد أقصى للتخزين المؤقت
  static const int imageQuality = 70; // جودة الصور المضغوطة
  static const int maxConcurrentRequests = 3; // حد أقصى للطلبات المتزامنة
  static const int listPageSize = 10; // عدد العناصر في كل صفحة
  
  // إعدادات الخرائط
  static const bool useOpenStreetMapOnly = true; // استخدام OSM فقط
  static const int mapTileCache = 20; // تخزين مؤقت محدود للخرائط
  
  // إعدادات الصور
  static const int maxImageWidth = 800;
  static const int maxImageHeight = 600;
  static const int thumbnailSize = 150;
  
  // كشف نوع الجهاز
  static bool isLowEndDevice() {
    // يمكن تحسين هذا بناءً على مواصفات الجهاز
    return true; // افتراضياً نعتبر جميع الأجهزة ضعيفة
  }
  
  // تحسين الأنيميشن حسب الجهاز
  static Duration getAnimationDuration() {
    return isLowEndDevice() 
        ? const Duration(milliseconds: 150)
        : const Duration(milliseconds: 300);
  }
  
  // تحسين جودة الصور حسب الجهاز
  static int getImageQuality() {
    return isLowEndDevice() ? 60 : 85;
  }
} 