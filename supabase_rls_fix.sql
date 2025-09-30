-- إصلاح Row Level Security لجدول users في شغلانة
-- تاريخ الإنشاء: 29 يناير 2025

-- 1. السماح للجميع بقراءة ملفاتهم الشخصية
CREATE POLICY "Users can view own profile" ON users 
FOR SELECT USING (auth.uid() = id::uuid);

-- 2. السماح للجميع بإنشاء حساب جديد (التسجيل)
CREATE POLICY "Anyone can register" ON users 
FOR INSERT WITH CHECK (true);

-- 3. السماح للمستخدمين بتحديث ملفاتهم الشخصية فقط
CREATE POLICY "Users can update own profile" ON users 
FOR UPDATE USING (auth.uid() = id::uuid);

-- 4. السماح للأدمن بقراءة جميع المستخدمين (اختياري)
CREATE POLICY "Admins can view all users" ON users 
FOR SELECT USING (
  EXISTS (
    SELECT 1 FROM users 
    WHERE id::uuid = auth.uid() 
    AND type IN ('admin', 'super_admin')
  )
);

-- التأكد من تفعيل RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- إضافة تعليق للوضوح
COMMENT ON TABLE users IS 'جدول المستخدمين مع Row Level Security للأمان'; 