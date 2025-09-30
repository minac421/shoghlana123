-- إصلاح بسيط لمشكلة عدم ظهور الطلبات
-- Simple fix for orders visibility issue

-- 1. حذف جميع السياسات الحالية للطلبات
-- Drop all existing policies for orders table
DROP POLICY IF EXISTS "workers_can_view_pending_orders" ON orders;
DROP POLICY IF EXISTS "clients_can_view_own_orders" ON orders;
DROP POLICY IF EXISTS "workers_can_view_assigned_orders" ON orders;
DROP POLICY IF EXISTS "allow_all_orders_read" ON orders;
DROP POLICY IF EXISTS "Allow workers to see pending orders" ON orders;
DROP POLICY IF EXISTS "Allow client to see their own orders" ON orders;
DROP POLICY IF EXISTS "Allow worker to see their assigned orders" ON orders;
DROP POLICY IF EXISTS "Users can view their orders" ON orders;
DROP POLICY IF EXISTS "Clients can create orders" ON orders;
DROP POLICY IF EXISTS "Clients and workers can update orders" ON orders;

-- 2. إنشاء سياسة مؤقتة تسمح لجميع المستخدمين المصادق عليهم برؤية جميع الطلبات
-- Create temporary policy allowing all authenticated users to see all orders
CREATE POLICY "temp_allow_all_authenticated_read_orders" ON orders
    FOR SELECT
    TO authenticated
    USING (true);

-- 3. سياسة للسماح بتحديث الطلبات
-- Policy to allow updating orders
CREATE POLICY "temp_allow_authenticated_update_orders" ON orders
    FOR UPDATE
    TO authenticated
    USING (true)
    WITH CHECK (true);

-- 4. سياسة للسماح بإدراج الطلبات
-- Policy to allow inserting orders
CREATE POLICY "temp_allow_authenticated_insert_orders" ON orders
    FOR INSERT
    TO authenticated
    WITH CHECK (true);

-- 5. التحقق من وجود طلبات في قاعدة البيانات
-- Check if there are orders in the database
SELECT 
    COUNT(*) as total_orders,
    COUNT(CASE WHEN status = 'pending' AND worker_id IS NULL THEN 1 END) as available_orders
FROM orders;

-- 6. عرض الطلبات المتاحة
-- Show available orders
SELECT 
    id,
    title,
    status,
    worker_id,
    client_id,
    created_at
FROM orders 
WHERE status = 'pending' AND worker_id IS NULL
LIMIT 10;

-- ملاحظة: هذه سياسات مؤقتة للاختبار فقط
-- Note: These are temporary policies for testing only
-- يجب استبدالها بسياسات أكثر أماناً في الإنتاج
-- Should be replaced with more secure policies in production