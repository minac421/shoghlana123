# 🚀 دليل إعداد Supabase لتطبيق شغلانة

## 📋 المتطلبات الأساسية
- حساب GitHub (للربط مع Supabase)
- حساب Google Developer (للـ OAuth)
- حساب Facebook Developer (للـ OAuth)
- معرف تطبيق Android (Package Name)

---

## 🔥 الخطوة 1: إنشاء مشروع Supabase

### 1.1 إنشاء الحساب
1. اذهب إلى [supabase.com](https://supabase.com)
2. اضغط على "Start your project"
3. سجل الدخول باستخدام GitHub
4. وافق على الأذونات المطلوبة

### 1.2 إنشاء مشروع جديد
1. اضغط على "New Project"
2. اختر Organization (أو أنشئ واحدة جديدة)
3. **اسم المشروع**: `shoglana-app`
4. **كلمة مرور قاعدة البيانات**: اختر كلمة مرور قوية واحفظها
5. **المنطقة**: اختر أقرب منطقة لك (مثل Frankfurt أو Singapore)
6. **الخطة**: Free tier (مجاني للبداية)
7. اضغط "Create new project"

### 1.3 انتظار الإعداد
- انتظر 2-3 دقائق حتى يكتمل إعداد المشروع
- ستظهر رسالة "Setting up project..." ثم "Project is ready!"

---

## 🔧 الخطوة 2: الحصول على المفاتيح

### 2.1 نسخ المفاتيح المطلوبة
1. في dashboard المشروع، اذهب إلى **Settings** > **API**
2. انسخ المعلومات التالية:

```
Project URL: https://[your-project-id].supabase.co
API Key (anon public): eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
API Key (service_role): eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### 2.2 تحديث ملف التكوين
افتح ملف `lib/core/config/api_config.dart` وضع القيم الحقيقية:

```dart
class SupabaseConfig {
  static const String url = 'https://[your-project-id].supabase.co';
  static const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';
  static const String serviceRoleKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';
  
  // باقي الثوابت كما هي...
}
```

---

## 🗄️ الخطوة 3: إنشاء الجداول

### 3.1 جدول المستخدمين (users)
اذهب إلى **Table Editor** > **Create a new table**:

```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email TEXT UNIQUE,
    phone TEXT,
    name TEXT NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('client', 'worker', 'admin')),
    profile_image TEXT,
    is_verified BOOLEAN DEFAULT false,
    verification_code TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- إضافة فهرس للبحث السريع
CREATE INDEX idx_users_phone ON users(phone);
CREATE INDEX idx_users_type ON users(type);
```

### 3.2 جدول العمال (workers)
```sql
CREATE TABLE workers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    skills TEXT[] DEFAULT '{}',
    experience_years INTEGER DEFAULT 0,
    hourly_rate DECIMAL(10,2),
    availability_status TEXT DEFAULT 'available' CHECK (availability_status IN ('available', 'busy', 'offline')),
    location_lat DECIMAL(10,8),
    location_lng DECIMAL(11,8),
    rating DECIMAL(3,2) DEFAULT 0.0,
    total_jobs INTEGER DEFAULT 0,
    bio TEXT,
    portfolio_images TEXT[] DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- إضافة فهارس للبحث السريع
CREATE INDEX idx_workers_user_id ON workers(user_id);
CREATE INDEX idx_workers_skills ON workers USING gin(skills);
CREATE INDEX idx_workers_location ON workers(location_lat, location_lng);
```

### 3.3 جدول الطلبات (orders)
```sql
CREATE TABLE orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id UUID REFERENCES users(id) ON DELETE CASCADE,
    worker_id UUID REFERENCES workers(id) ON DELETE SET NULL,
    title TEXT NOT NULL,
    description TEXT,
    category TEXT NOT NULL,
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'in_progress', 'completed', 'cancelled')),
    price DECIMAL(10,2),
    estimated_duration INTEGER, -- in minutes
    location_lat DECIMAL(10,8),
    location_lng DECIMAL(11,8),
    location_address TEXT,
    images TEXT[] DEFAULT '{}',
    scheduled_at TIMESTAMP WITH TIME ZONE,
    started_at TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- إضافة فهارس للبحث السريع
CREATE INDEX idx_orders_client_id ON orders(client_id);
CREATE INDEX idx_orders_worker_id ON orders(worker_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_category ON orders(category);
```

### 3.4 جدول المراجعات (reviews)
```sql
CREATE TABLE reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
    reviewer_id UUID REFERENCES users(id) ON DELETE CASCADE,
    reviewed_id UUID REFERENCES users(id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- إضافة فهارس للبحث السريع
CREATE INDEX idx_reviews_order_id ON reviews(order_id);
CREATE INDEX idx_reviews_reviewed_id ON reviews(reviewed_id);
```

### 3.5 جدول المحادثات (chats)
```sql
CREATE TABLE chats (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
    participant_1 UUID REFERENCES users(id) ON DELETE CASCADE,
    participant_2 UUID REFERENCES users(id) ON DELETE CASCADE,
    last_message TEXT,
    last_message_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE TABLE messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    chat_id UUID REFERENCES chats(id) ON DELETE CASCADE,
    sender_id UUID REFERENCES users(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    message_type TEXT DEFAULT 'text' CHECK (message_type IN ('text', 'image', 'file')),
    file_url TEXT,
    is_read BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- إضافة فهارس للبحث السريع
CREATE INDEX idx_chats_order_id ON chats(order_id);
CREATE INDEX idx_messages_chat_id ON messages(chat_id);
```

---

## 🔐 الخطوة 4: إعداد المصادقة

### 4.1 تفعيل Email Authentication
1. اذهب إلى **Authentication** > **Settings**
2. تأكد من تفعيل "Enable email confirmations"
3. في قسم "Email Templates"، خصص رسائل التأكيد باللغة العربية

### 4.2 إعداد Google OAuth
1. اذهب إلى [Google Cloud Console](https://console.cloud.google.com/)
2. أنشئ مشروع جديد أو استخدم موجود
3. فعل Google+ API
4. في "Credentials"، أنشئ OAuth 2.0 Client ID
5. أضف Authorized redirect URIs:
   ```
   https://[your-project-id].supabase.co/auth/v1/callback
   ```
6. انسخ Client ID و Client Secret

### 4.3 إعداد Facebook OAuth
1. اذهب إلى [Facebook Developers](https://developers.facebook.com/)
2. أنشئ تطبيق جديد
3. أضف Facebook Login product
4. في Settings > Basic، انسخ App ID و App Secret
5. في Facebook Login > Settings، أضف Valid OAuth Redirect URIs:
   ```
   https://[your-project-id].supabase.co/auth/v1/callback
   ```

### 4.4 إضافة OAuth في Supabase
1. في Supabase Dashboard، اذهب إلى **Authentication** > **Providers**
2. فعل Google وأضف Client ID و Client Secret
3. فعل Facebook وأضف App ID و App Secret

---

## 🔒 الخطوة 5: إعداد الأمان (RLS)

### 5.1 تفعيل Row Level Security
```sql
-- تفعيل RLS على جميع الجداول
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE workers ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE chats ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
```

### 5.2 إضافة سياسات الأمان
```sql
-- سياسة المستخدمين: يمكن للمستخدم رؤية وتعديل بياناته فقط
CREATE POLICY "Users can view their own data" ON users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update their own data" ON users
    FOR UPDATE USING (auth.uid() = id);

-- سياسة العمال: يمكن للجميع رؤية بيانات العمال العامة
CREATE POLICY "Anyone can view worker profiles" ON workers
    FOR SELECT USING (true);

CREATE POLICY "Workers can update their own profiles" ON workers
    FOR UPDATE USING (auth.uid() = user_id);

-- سياسة الطلبات: يمكن للعملاء والعمال رؤية طلباتهم
CREATE POLICY "Users can view their orders" ON orders
    FOR SELECT USING (
        auth.uid() = client_id OR 
        auth.uid() = (SELECT user_id FROM workers WHERE id = worker_id)
    );

CREATE POLICY "Clients can create orders" ON orders
    FOR INSERT WITH CHECK (auth.uid() = client_id);
```

---

## 📁 الخطوة 6: إعداد Storage

### 6.1 إنشاء Buckets
1. اذهب إلى **Storage** > **Buckets**
2. أنشئ bucket جديد باسم `profiles` (للصور الشخصية)
3. أنشئ bucket جديد باسم `orders` (لصور الطلبات)
4. أنشئ bucket جديد باسم `documents` (للمستندات)

### 6.2 إعداد سياسات Storage
```sql
-- سياسة رفع الصور الشخصية
CREATE POLICY "Users can upload their profile images" ON storage.objects
    FOR INSERT WITH CHECK (
        bucket_id = 'profiles' AND 
        auth.uid()::text = (storage.foldername(name))[1]
    );

-- سياسة رؤية الصور الشخصية
CREATE POLICY "Anyone can view profile images" ON storage.objects
    FOR SELECT USING (bucket_id = 'profiles');
```

---

## 🧪 الخطوة 7: اختبار الاتصال

### 7.1 اختبار من التطبيق
1. شغل التطبيق: `flutter run`
2. جرب التسجيل بإيميل جديد
3. تحقق من إنشاء السجل في جدول users
4. جرب تسجيل الدخول بGoogle/Facebook

### 7.2 اختبار من SQL Editor
```sql
-- اختبار إدخال بيانات تجريبية
INSERT INTO users (email, name, type) VALUES 
    ('test@example.com', 'مستخدم تجريبي', 'client');

-- اختبار استعلام البيانات
SELECT * FROM users LIMIT 5;
```

---

## 🎯 الخطوة 8: التحسينات والمراقبة

### 8.1 إعداد المراقبة
1. اذهب إلى **Reports** لمراقبة الأداء
2. راقب API Usage في **Settings** > **Usage**
3. اعرف حدود الخطة المجانية

### 8.2 النسخ الاحتياطي
1. في **Settings** > **Database**، فعل "Point in Time Recovery"
2. اعمل نسخة احتياطية منتظمة للبيانات

### 8.3 تحسين الأداء
```sql
-- إضافة فهارس للاستعلامات السريعة
CREATE INDEX CONCURRENTLY idx_orders_location ON orders(location_lat, location_lng);
CREATE INDEX CONCURRENTLY idx_workers_rating ON workers(rating DESC);
```

---

## ⚠️ ملاحظات مهمة

1. **احفظ كلمة مرور قاعدة البيانات** في مكان آمن
2. **لا تشارك service_role key** مع أي شخص
3. **استخدم HTTPS فقط** في الإنتاج
4. **اعمل backup منتظم** للبيانات المهمة
5. **راقب الاستهلاك** لتجنب تجاوز الحدود المجانية

---

## 📞 الدعم والمساعدة

- **Supabase Documentation**: https://supabase.com/docs
- **Discord Community**: https://discord.supabase.com
- **GitHub Issues**: https://github.com/supabase/supabase/issues

---

## ✅ Checklist للمراجعة

- [ ] تم إنشاء المشروع بنجاح
- [ ] تم نسخ المفاتيح وتحديث api_config.dart
- [ ] تم إنشاء جميع الجداول المطلوبة
- [ ] تم إعداد OAuth للGoogle و Facebook
- [ ] تم تفعيل RLS وإضافة السياسات
- [ ] تم إنشاء Storage buckets
- [ ] تم اختبار الاتصال من التطبيق
- [ ] تم إعداد المراقبة والنسخ الاحتياطي

---

🎉 **مبروك!** تطبيق شغلانة الآن متصل بـ Supabase ويعمل بكامل قوته! 