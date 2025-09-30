-- إصلاح مشكلة عدم ظهور الطلبات للعمال
-- Fix orders visibility issue for workers

-- 1. حذف السياسات الحالية للطلبات إذا كانت موجودة
-- Drop existing policies for orders table if they exist
DROP POLICY IF EXISTS "workers_can_view_pending_orders" ON orders;
DROP POLICY IF EXISTS "clients_can_view_own_orders" ON orders;
DROP POLICY IF EXISTS "workers_can_view_assigned_orders" ON orders;
DROP POLICY IF EXISTS "allow_all_orders_read" ON orders;

-- 2. إنشاء سياسة جديدة تسمح لجميع المستخدمين المصادق عليهم برؤية الطلبات
-- Create new policy allowing all authenticated users to view orders
CREATE POLICY "allow_authenticated_users_read_orders" ON orders
    FOR SELECT
    TO authenticated
    USING (true);

-- 3. سياسة للسماح للعمال برؤية الطلبات المعلقة (بدون عامل مخصص)
-- Policy to allow workers to see pending orders (without assigned worker)
CREATE POLICY "workers_can_view_available_orders" ON orders
    FOR SELECT
    TO authenticated
    USING (
        status = 'pending' AND 
        worker_id IS NULL
    );

-- 4. سياسة للسماح للعملاء برؤية طلباتهم الخاصة
-- Policy to allow clients to see their own orders
CREATE POLICY "clients_can_view_own_orders" ON orders
    FOR SELECT
    TO authenticated
    USING (client_id = auth.uid());

-- 5. سياسة للسماح للعمال برؤية الطلبات المخصصة لهم
-- Policy to allow workers to see their assigned orders
CREATE POLICY "workers_can_view_assigned_orders" ON orders
    FOR SELECT
    TO authenticated
    USING (worker_id = auth.uid());

-- 6. سياسة للسماح للعمال بتحديث الطلبات (قبول/رفض)
-- Policy to allow workers to update orders (accept/reject)
CREATE POLICY "workers_can_update_orders" ON orders
    FOR UPDATE
    TO authenticated
    USING (
        status = 'pending' AND 
        worker_id IS NULL
    )
    WITH CHECK (
        worker_id = auth.uid() OR
        (worker_id IS NULL AND status = 'pending')
    );

-- 7. التحقق من وجود بيانات في جدول الطلبات
-- Check if there's data in orders table
SELECT 
    COUNT(*) as total_orders,
    COUNT(CASE WHEN status = 'pending' AND worker_id IS NULL THEN 1 END) as available_orders,
    COUNT(CASE WHEN status = 'pending' THEN 1 END) as pending_orders
FROM orders;

-- 8. عرض عينة من الطلبات المتاحة
-- Show sample of available orders
SELECT 
    id,
    title,
    status,
    worker_id,
    client_id,
    created_at
FROM orders 
WHERE status = 'pending' AND worker_id IS NULL
LIMIT 5;

-- 9. إدراج طلب تجريبي إذا لم توجد طلبات
-- Insert test order if no orders exist
INSERT INTO orders (
    id,
    title,
    description,
    status,
    client_id,
    worker_id,
    price,
    location_lat,
    location_lng,
    location_address,
    category,
    created_at,
    updated_at
) 
SELECT 
    gen_random_uuid(),
    'طلب تجريبي - تنظيف منزل',
    'طلب تجريبي لتنظيف منزل من غرفتين',
    'pending',
    (SELECT id FROM users WHERE type = 'client' LIMIT 1),
    NULL,
    150.00,
    24.7136,
    46.6753,
    'الرياض، المملكة العربية السعودية',
    'cleaning',
    NOW(),
    NOW()
WHERE NOT EXISTS (SELECT 1 FROM orders WHERE status = 'pending' AND worker_id IS NULL);

-- 10. التحقق النهائي من الطلبات المتاحة
-- Final check of available orders
SELECT 
    'الطلبات المتاحة للعمال:' as message,
    COUNT(*) as count
FROM orders 
WHERE status = 'pending' AND worker_id IS NULL;

-- ملاحظات مهمة:
-- Important notes:
-- - تأكد من تشغيل هذه الأوامر في Supabase SQL Editor
-- - Make sure to run these commands in Supabase SQL Editor
-- - قد تحتاج إلى إعادة تشغيل التطبيق بعد تطبيق التغييرات
-- - You may need to restart the app after applying changes
-- - تحقق من أن المستخدمين لديهم الأدوار الصحيحة في جدول users
-- - Verify that users have correct roles in users table