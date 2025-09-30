-- حل شامل لمشكلة "Email not confirmed" في Supabase
-- تاريخ الإنشاء: 29 يناير 2025

-- الحل الأول: تأكيد جميع المستخدمين الموجودين
UPDATE auth.users 
SET 
    email_confirmed_at = COALESCE(email_confirmed_at, now()),
    confirmed_at = COALESCE(confirmed_at, now()),
    email_change_confirm_status = 1
WHERE email_confirmed_at IS NULL OR confirmed_at IS NULL;

-- الحل الثاني: إنشاء trigger لتأكيد المستخدمين الجدد تلقائياً
CREATE OR REPLACE FUNCTION auto_confirm_users()
RETURNS TRIGGER AS $$
BEGIN
    -- تأكيد المستخدم الجديد تلقائياً
    NEW.email_confirmed_at = COALESCE(NEW.email_confirmed_at, now());
    NEW.confirmed_at = COALESCE(NEW.confirmed_at, now());
    NEW.email_change_confirm_status = 1;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- إنشاء trigger للمستخدمين الجدد
DROP TRIGGER IF EXISTS auto_confirm_new_users ON auth.users;
CREATE TRIGGER auto_confirm_new_users
    BEFORE INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION auto_confirm_users();

-- الحل الثالث: إنشاء function لتأكيد مستخدم معين
CREATE OR REPLACE FUNCTION confirm_user_by_email(user_email TEXT)
RETURNS BOOLEAN AS $$
DECLARE
    user_count INTEGER;
BEGIN
    UPDATE auth.users 
    SET 
        email_confirmed_at = now(),
        confirmed_at = now(),
        email_change_confirm_status = 1
    WHERE email = user_email;
    
    GET DIAGNOSTICS user_count = ROW_COUNT;
    
    IF user_count > 0 THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- مثال على استخدام الfunction:
-- SELECT confirm_user_by_email('user@example.com');

-- الحل الرابع: إنشاء function لتأكيد مستخدم بواسطة ID
CREATE OR REPLACE FUNCTION confirm_user_by_id(user_id UUID)
RETURNS BOOLEAN AS $$
DECLARE
    user_count INTEGER;
BEGIN
    UPDATE auth.users 
    SET 
        email_confirmed_at = now(),
        confirmed_at = now(),
        email_change_confirm_status = 1
    WHERE id = user_id;
    
    GET DIAGNOSTICS user_count = ROW_COUNT;
    
    IF user_count > 0 THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- التحقق من حالة المستخدمين
SELECT 
    id,
    email,
    email_confirmed_at,
    confirmed_at,
    email_change_confirm_status,
    created_at
FROM auth.users 
WHERE email_confirmed_at IS NULL OR confirmed_at IS NULL
ORDER BY created_at DESC;

-- إضافة تعليق
COMMENT ON FUNCTION auto_confirm_users() IS 'تأكيد المستخدمين الجدد تلقائياً لحل مشكلة Email not confirmed';
COMMENT ON FUNCTION confirm_user_by_email(TEXT) IS 'تأكيد مستخدم معين بواسطة البريد الإلكتروني';
COMMENT ON FUNCTION confirm_user_by_id(UUID) IS 'تأكيد مستخدم معين بواسطة ID';

/*
تعليمات الاستخدام:

1. تطبيق هذا الملف في Supabase SQL Editor
2. سيتم تأكيد جميع المستخدمين الموجودين
3. سيتم تأكيد المستخدمين الجدد تلقائياً
4. يمكن تأكيد مستخدمين محددين باستخدام الfunctions

ملاحظة: هذا حل للتطوير والاختبار
في الإنتاج، يُفضل تفعيل تأكيد البريد الإلكتروني للأمان
*/