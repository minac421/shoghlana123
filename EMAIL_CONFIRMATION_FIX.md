# حل مشكلة "Email not confirmed" في Supabase

## المشكلة
عند محاولة تسجيل الدخول بالبريد الإلكتروني وكلمة المرور، يظهر خطأ:
```
Exception: فشل تسجيل الدخول - Email not confirmed
```

## السبب
Supabase يتطلب تأكيد البريد الإلكتروني قبل السماح بتسجيل الدخول، وهذا الإعداد مفعل افتراضياً.

## الحلول

### الحل الأول: تعطيل تأكيد البريد الإلكتروني (للتطوير والاختبار)

#### الطريقة الأولى: من Supabase Dashboard
1. اذهب إلى [Supabase Dashboard](https://supabase.com/dashboard)
2. اختر مشروعك
3. اذهب إلى **Authentication** > **Settings**
4. في قسم **"User Signups"**:
   - ابحث عن **"Enable email confirmations"**
   - قم بإلغاء تفعيله (OFF)
5. احفظ التغييرات

#### الطريقة الثانية: استخدام SQL (محدث)
1. اذهب إلى **SQL Editor** في Supabase Dashboard
2. نفذ الملف `fix_email_confirmation_updated.sql`:
```sql
-- تأكيد جميع المستخدمين الموجودين (بدون تحديث confirmed_at)
UPDATE auth.users 
SET 
    email_confirmed_at = COALESCE(email_confirmed_at, now()),
    email_change_confirm_status = 1
WHERE email_confirmed_at IS NULL;
```

**ملاحظة مهمة:** تم إزالة تحديث عمود `confirmed_at` لأنه عمود مُولد تلقائياً ولا يمكن تحديثه يدوياً.

### الحل الثاني: تأكيد مستخدم معين

#### تأكيد بواسطة البريد الإلكتروني:
```sql
SELECT confirm_user_by_email('user@example.com');
```

#### تأكيد بواسطة ID:
```sql
SELECT confirm_user_by_id('user-uuid-here');
```

### الحل الثالث: إعداد تأكيد تلقائي للمستخدمين الجدد
نفذ الملف `fix_email_confirmation_issue.sql` كاملاً لإنشاء trigger يؤكد المستخدمين الجدد تلقائياً.

## التحقق من حالة المستخدمين
```sql
SELECT 
    id,
    email,
    email_confirmed_at,
    confirmed_at,
    email_change_confirm_status,
    created_at
FROM auth.users 
ORDER BY created_at DESC;
```

## الملفات المطلوبة
1. `disable_email_confirmation.sql` - تعليمات تعطيل تأكيد البريد الإلكتروني
2. `fix_email_confirmation_issue.sql` - حل شامل للمشكلة (الإصدار الأول)
3. `fix_email_confirmation_updated.sql` - حل محدث يتجنب مشكلة عمود confirmed_at
4. تحديثات في `auth_repository_supabase.dart` - معالجة أفضل للأخطاء

## ملاحظات مهمة

### للتطوير والاختبار:
- ✅ يمكن تعطيل تأكيد البريد الإلكتروني
- ✅ يمكن تأكيد المستخدمين يدوياً
- ✅ يمكن إعداد تأكيد تلقائي

### للإنتاج:
- ⚠️ يُنصح بتفعيل تأكيد البريد الإلكتروني للأمان
- ⚠️ إعداد SMTP صحيح لإرسال رسائل التأكيد
- ⚠️ تخصيص رسائل التأكيد باللغة العربية

## خطوات التطبيق السريع

1. **افتح Supabase Dashboard**
2. **اذهب إلى Authentication > Settings**
3. **عطل "Enable email confirmations"**
4. **أو نفذ SQL المحدث:**
   ```sql
   UPDATE auth.users 
   SET email_confirmed_at = now(), email_change_confirm_status = 1
   WHERE email_confirmed_at IS NULL;
   ```
5. **اختبر تسجيل الدخول مرة أخرى**

## رسائل الخطأ المحدثة
تم تحديث التطبيق ليعرض رسائل خطأ أوضح:
- "يرجى تأكيد البريد الإلكتروني أولاً. تحقق من صندوق الوارد أو تطبيق إعدادات Supabase لتعطيل تأكيد البريد الإلكتروني."

---

**تاريخ الإنشاء:** 29 يناير 2025  
**الحالة:** جاهز للتطبيق  
**الأولوية:** عالية - يؤثر على تسجيل الدخول