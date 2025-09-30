-- حل بسيط لمشكلة infinite recursion في RLS
-- إزالة جميع السياسات وإنشاء سياسات بسيطة

-- حذف جميع السياسات الموجودة
DROP POLICY IF EXISTS "Users can view own profile" ON users;
DROP POLICY IF EXISTS "Anyone can register" ON users;
DROP POLICY IF EXISTS "Users can update own profile" ON users;
DROP POLICY IF EXISTS "Admins can view all users" ON users;
DROP POLICY IF EXISTS "Users can view their own data" ON users;
DROP POLICY IF EXISTS "Users can update their own data" ON users;
DROP POLICY IF EXISTS "Users can insert their own data" ON users;
DROP POLICY IF EXISTS "users_select_own" ON users;
DROP POLICY IF EXISTS "users_insert_new" ON users;
DROP POLICY IF EXISTS "users_update_own" ON users;
DROP POLICY IF EXISTS "admins_select_all" ON users;

-- تعطيل RLS مؤقتاً للاختبار
ALTER TABLE users DISABLE ROW LEVEL SECURITY;

-- إنشاء سياسات بسيطة جداً
-- 1. السماح للجميع بقراءة البيانات (مؤقت للاختبار)
CREATE POLICY "allow_all_select" ON users FOR SELECT USING (true);

-- 2. السماح للجميع بإدراج البيانات (للتسجيل)
CREATE POLICY "allow_all_insert" ON users FOR INSERT WITH CHECK (true);

-- 3. السماح للجميع بتحديث البيانات (مؤقت للاختبار)
CREATE POLICY "allow_all_update" ON users FOR UPDATE USING (true);

-- إعادة تفعيل RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- تعليق
COMMENT ON TABLE users IS 'جدول المستخدمين مع RLS policies مبسطة للاختبار';