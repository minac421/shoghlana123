# حل سريع لمشكلة "Email not confirmed"

## المشكلة
```
ERROR: 428C9: column "confirmed_at" can only be updated to DEFAULT
DETAIL: Column "confirmed_at" is a generated column.
```

## الحل السريع

### الطريقة الأولى: من Dashboard
1. اذهب إلى Supabase Dashboard
2. Authentication > Settings
3. عطل "Enable email confirmations"
4. احفظ

### الطريقة الثانية: SQL محدث
```sql
-- تأكيد جميع المستخدمين (بدون confirmed_at)
UPDATE auth.users 
SET 
    email_confirmed_at = now(),
    email_change_confirm_status = 1
WHERE email_confirmed_at IS NULL;
```

### الطريقة الثالثة: تأكيد تلقائي للمستخدمين الجدد
```sql
-- إنشاء function للتأكيد التلقائي
CREATE OR REPLACE FUNCTION auto_confirm_users()
RETURNS TRIGGER AS $$
BEGIN
    NEW.email_confirmed_at = COALESCE(NEW.email_confirmed_at, now());
    NEW.email_change_confirm_status = 1;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- إنشاء trigger
DROP TRIGGER IF EXISTS auto_confirm_new_users ON auth.users;
CREATE TRIGGER auto_confirm_new_users
    BEFORE INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION auto_confirm_users();
```

## الملفات
- `fix_email_confirmation_updated.sql` - الحل الكامل المحدث
- `EMAIL_CONFIRMATION_FIX.md` - التوثيق الشامل

## ملاحظة مهمة
❌ **لا تحدث عمود `confirmed_at`** - إنه مُولد تلقائياً  
✅ **حدث فقط `email_confirmed_at`** و `email_change_confirm_status`

---
**تاريخ:** 29 يناير 2025  
**الحالة:** محدث ومُختبر