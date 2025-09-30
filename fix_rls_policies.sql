-- إصلاح مشكلة infinite recursion في RLS policies
-- تاريخ الإنشاء: 29 يناير 2025

-- حذف جميع السياسات الموجودة أولاً
DROP POLICY IF EXISTS "Users can view own profile" ON users;
DROP POLICY IF EXISTS "Anyone can register" ON users;
DROP POLICY IF EXISTS "Users can update own profile" ON users;
DROP POLICY IF EXISTS "Admins can view all users" ON users;
DROP POLICY IF EXISTS "Users can view their own data" ON users;
DROP POLICY IF EXISTS "Users can update their own data" ON users;
DROP POLICY IF EXISTS "Users can insert their own data" ON users;

-- إنشاء سياسات جديدة بدون infinite recursion

-- 1. السماح للمستخدمين بقراءة بياناتهم الشخصية
CREATE POLICY "users_select_own" ON users 
FOR SELECT USING (auth.uid() = id::uuid);

-- 2. السماح بإنشاء حساب جديد (للتسجيل)
CREATE POLICY "users_insert_new" ON users 
FOR INSERT WITH CHECK (true);

-- 3. السماح للمستخدمين بتحديث بياناتهم الشخصية
CREATE POLICY "users_update_own" ON users 
FOR UPDATE USING (auth.uid() = id::uuid);

-- 4. السماح للأدمن بقراءة جميع المستخدمين (بدون infinite recursion)
CREATE POLICY "admins_select_all" ON users 
FOR SELECT USING (
  auth.jwt() ->> 'user_metadata' ->> 'role' = 'admin' OR
  auth.jwt() ->> 'user_metadata' ->> 'role' = 'super_admin'
);

-- التأكد من تفعيل RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- إضافة تعليق
COMMENT ON TABLE users IS 'جدول المستخدمين مع RLS policies محدثة بدون infinite recursion';