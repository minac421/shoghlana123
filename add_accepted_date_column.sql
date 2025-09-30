-- إضافة عمود accepted_date إلى جدول orders
-- Add accepted_date column to orders table

ALTER TABLE orders ADD COLUMN IF NOT EXISTS accepted_date TIMESTAMP WITH TIME ZONE;

-- إضافة فهرس للعمود الجديد
CREATE INDEX IF NOT EXISTS idx_orders_accepted_date ON orders(accepted_date);

-- تحديث الطلبات الموجودة التي لها حالة accepted ولكن لا تحتوي على accepted_date
UPDATE orders 
SET accepted_date = updated_at 
WHERE status = 'accepted' AND accepted_date IS NULL;

-- التحقق من النتائج
SELECT 
    COUNT(*) as total_orders,
    COUNT(CASE WHEN status = 'accepted' AND accepted_date IS NOT NULL THEN 1 END) as accepted_with_date,
    COUNT(CASE WHEN status = 'accepted' AND accepted_date IS NULL THEN 1 END) as accepted_without_date
FROM orders;