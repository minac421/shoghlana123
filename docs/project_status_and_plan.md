## حالة المشروع الحالية ونواقصه وخطة الإنهاء

هذه الوثيقة تلخص: (1) ما هو موجود، (2) ما ينقص/يتعارض، (3) خطة إنهاء واضحة بأولويات تنفيذ، (4) قرارات يجب حسمها.

### 1) ما هو موجود
- بنية نظيفة: layers (core/data/domain/presentation)، إدارة حالة عبر Cubit/BLoC، DI عبر GetIt.
- ميزات: Auth (Supabase)، Orders، Workers، Reviews، Chat، Notifications (Supabase Realtime/DB)، OSM Search، Onboarding/Splash.
- ملفات SQL للـ schema وRLS ومحاولات إصلاح (add_accepted_date_column.sql وغيرها).
- إعداد منصات Android/iOS (الأذونات الأساسية موجودة).

### 2) مشاكل ونواقص حرجة
1) أمن المفاتيح
   - مفاتيح Supabase، خاصة serviceRoleKey، مضمنة داخل كود العميل (`lib/core/config/api_config.dart`).
   - هذا خطير ويجب إزالته تماماً من التطبيق.

2) عدم اتساق الكود مع قاعدة البيانات
   - Workers: الكود يستخدم `is_available`, `last_status_update`, counters، بينما الـ schema الحالي يعرّف `availability_status` فقط.
   - Orders: الحقل `worker_id` في الـ schema يشير إلى `workers.id`، والكود أحياناً يتعامل كأنه يشير إلى `users.id`. يجب الحسم.
   - Chat/Messages: الكود كان يعتمد على `receiver_id` داخل `messages` (غير موجود). تم إصلاح القراءة والإرسال لحساب المستلم من `chats.participant_1/2`، ويجب الإبقاء على هذا النهج.
   - جداول مستخدمة بالكود لكنها غير معرّفة في schema: `time_trackings`, `time_breaks`, `worker_locations`.
   - RLS Policies تستخدم دالة `get_my_claim('user_type')` غير معرّفة.

3) المستندات (DocumentRepository)
   - التنفيذ الحالي in-memory فقط. لا يوجد تخزين فعلي أو ربط بقاعدة البيانات/Storage.

4) الإشعارات
   - لا يوجد تكامل FCM فعلي لتلقي Push على الهاتف. يجري فقط إدراج في جدول `notifications`.
   - حفظ device token داخل جدول users غير مرن. الأفضل جدول `user_devices`.

5) الإعدادات والتجربة
   - Router مجلد فارغ (`lib/core/router`). حاليًا routes داخل `MaterialApp`.
   - بقايا REST (`ApiClient`, `ApiPaths`) تحتاج تنظيف/توضيح إن كان سيتم استخدامها مستقبلًا.
   - مفاتيح Google في AndroidManifest/Info.plist placeholders.

### 3) قرارات يجب حسمها
1) مرجعية `orders.worker_id`
   - خيار A: يشير إلى `workers.id` (يتطلب تحويل user→worker عند ترقية المستخدم، ومواءمة كل الاستعلامات على هذا الأساس).
   - خيار B: يشير إلى `users.id` (تبسيط، لكن يلزم تعديل FK في schema). 
   - التوصية: اختيار A للحفاظ على فصل الكيانين (user vs worker profile/metrics)، مع توفير طبقة service لإنشاء worker row عند ترقية المستخدم.

2) مواءمة حقول workers
   - خيار A: تعديل schema لإضافة الحقول التي يستخدمها الكود (`is_available`, `last_status_update`, counters...)
   - خيار B: تعديل الكود لاستخدام `availability_status` فقط وتبسيط counters.
   - التوصية: A لاستيفاء احتياجات الشاشة الحالية (حالة، عدادات، أرباح اليوم/الشهر...).

### 4) خطة الإنهاء (5 أيام عمل)

اليوم 1 — أمن وتهيئة بيئات
- إزالة `serviceRoleKey` من العميل، نقل المفاتيح للبيئة (`--dart-define` أو ملفات سرية محلية، وFlavors إن لزم).
- إضافة `lib/core/config/env.dart` وأساليب قراءة من `String.fromEnvironment`.
- تفعيل/مراجعة RLS، وإضافة Function بديلة لـ `get_my_claim` (أو تعديل السياسات لاستخدام شروط قابلة للتحقق من الجداول مباشرة).
- تنظيف مفاتيح Google placeholders واستبدالها بقيم صحيحة في Android/iOS، أو إزالة إن غير مستخدمة.

اليوم 2 — مواءمة Schema مع الكود
- حسم `orders.worker_id` (خيار A)، وإضافة migration لضبط FK/أية أعمدة لازمة.
- workers: إضافة أعمدة (`is_available` boolean, `last_status_update` timestamptz, `active_orders_count` int, `completed_orders_count` int, `total_earnings_today` numeric, `total_earnings_month` numeric).
- إضافة جداول التي يستدعيها الكود: `time_trackings`, `time_breaks`, `worker_locations` + مؤشرات RLS مناسبة.
- التأكد من عمود `accepted_date` (ملف `add_accepted_date_column.sql` موجود).

اليوم 3 — الدردشة
- تثبيت إصلاحات القراءة/الإرسال (تم تعديل المستودع لحساب المستلم وجلب `order_id`).
- إضافة Realtime channel للـ messages/chats في طبقة presentation (اشتراك Cubit لتحديث فوري).
- تحسين استعلامات الانضمام للشخص الآخر لتقليل النقل.

اليوم 4 — المستندات
- إنشاء جدول `documents` وRLS.
- ربط `DocumentRepository` بـ Supabase Storage: رفع إلى bucket `documents`, حفظ metadata في الجدول، CRUD كامل.
- UI مبسط لعرض المستندات وحالتها.

اليوم 5 — الإشعارات + جودة
- دمج `firebase_messaging` لتلقي Push + Edge Function/مخدم خفيف للإرسال (لا تستخدم service role في العميل).
- نقل device tokens إلى جدول `user_devices` وربطه بالمستخدم.
- تنظيف بقايا غير مستخدمة (REST إن لست بحاجة له الآن، أو وسمه كمستقبلية).
- CI: `flutter analyze` + `flutter test` حد أدنى.

### 5) مهام تفصيلية قابلة للتنفيذ
- أمن: 
  - إزالة `serviceRoleKey` من `SupabaseConfig` واستبدال القيم بقراءتها من env.
  - إضافة README صغير لكيفية تمرير `--dart-define SUPABASE_URL/ANON_KEY`.
- Schema:
  - Migration لإضافة/تعديل:
    - workers: الحقول المذكورة أعلاه.
    - time_trackings(time_breaks, worker_locations) + مؤشرات.
    - التأكد من `orders.accepted_date`.
  - تعديل RLS لإزالة الاعتماد على `get_my_claim` أو تعريفها.
- Chat:
  - Realtime اشتراكات الرسائل، وتحديث حالة `hasUnreadMessages` عبر تجميع بسيط.
- Documents:
  - تنفيذ حقيقي عبر Storage + جدول `documents`.
- Notifications:
  - FCM end-to-end، وجدولة retry بسيطة.
- تنظيف:
  - `lib/core/router` إما نحذفه أو نملؤه براوتر منظم،
  - Placeholder مفاتيح Google،
  - توحيد استخدام Supabase والابتعاد مؤقتًا عن REST، أو توضيح الغرض منه.

### 6) تقدم منجَز في هذا الفرع
- إصلاح تعارضات `ChatRepositorySupabase`:
  - جلب `order_id` من `chats`.
  - احتساب `receiverId` بدل الاعتماد على حقل غير موجود في `messages`.
  - إزالة imports غير مستخدمة وتحذيرات lints.

### 7) عناصر تحقق قبل الإطلاق
- [ ] لا توجد مفاتيح حساسة في العميل.
- [ ] RLS مفعلة ومُختبرة لكل الجداول.
- [ ] مسار ترقية المستخدم إلى عامل يُنشئ صفًا في `workers`.
- [ ] Chat يعمل مع Realtime وإرسال صور/موقع.
- [ ] Documents تعمل وتبقى بعد إعادة التشغيل.
- [ ] Push notifications تعمل على Android وiOS.
- [ ] `flutter analyze` و`flutter test` خضر.

### 8) ملاحظات تشغيل محلية
- تشغيل:
  - `flutter clean && flutter pub get`
  - `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
- Android/iOS: حدث القيم في `AndroidManifest.xml` و`Info.plist`.


