-- تعطيل تأكيد البريد الإلكتروني في Supabase للاختبار
-- تاريخ الإنشاء: 29 يناير 2025

-- هذا الملف يحتوي على الإعدادات المطلوبة لتعطيل تأكيد البريد الإلكتروني
-- يجب تطبيق هذه الإعدادات في Supabase Dashboard

/*
خطوات تعطيل تأكيد البريد الإلكتروني في Supabase Dashboard:

1. اذهب إلى Supabase Dashboard
2. اختر مشروعك
3. اذهب إلى Authentication > Settings
4. في قسم "User Signups":
   - تأكد من أن "Enable email confirmations" غير مفعل (OFF)
   - أو غير "Confirm email" إلى "Disabled"

5. في قسم "Email Auth":
   - تأكد من أن "Enable email confirmations" = false
   - أو غير "Confirm email" إلى "Disabled"

6. احفظ التغييرات

بدلاً من ذلك، يمكنك استخدام هذا الكود SQL في SQL Editor:
*/

-- تحديث إعدادات المصادقة لتعطيل تأكيد البريد الإلكتروني
-- ملاحظة: هذا قد لا يعمل في جميع إصدارات Supabase
-- الطريقة الأفضل هي تغيير الإعدادات من Dashboard

-- إذا كان لديك جدول auth.config (قد لا يكون متاحاً)
-- UPDATE auth.config SET value = 'false' WHERE parameter = 'MAILER_AUTOCONFIRM';

-- بديل: تأكيد جميع المستخدمين الموجودين يدوياً
-- تحديث جميع المستخدمين ليكونوا مؤكدين
UPDATE auth.users 
SET email_confirmed_at = now(), 
    confirmed_at = now()
WHERE email_confirmed_at IS NULL;

-- تعليق
COMMENT ON TABLE auth.users IS 'تم تأكيد جميع المستخدمين يدوياً لحل مشكلة Email not confirmed';

/*
ملاحظات مهمة:
1. هذا حل مؤقت للاختبار فقط
2. في الإنتاج، يجب تفعيل تأكيد البريد الإلكتروني للأمان
3. تأكد من تطبيق الإعدادات في Dashboard أولاً
4. إذا لم تعمل، استخدم SQL لتأكيد المستخدمين يدوياً
*/