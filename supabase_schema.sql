-- ==========================================
-- 🚀 Schema قاعدة البيانات لتطبيق شغلانة
-- ==========================================

-- إنشاء التوسعات المطلوبة
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ==========================================
-- 📊 إنشاء الجداول الأساسية
-- ==========================================

-- جدول المستخدمين الأساسي
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email TEXT UNIQUE,
    phone TEXT,
    name TEXT NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('client', 'worker', 'admin')),
    profile_image TEXT,
    is_verified BOOLEAN DEFAULT false,
    verification_code TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- جدول العمال والحرفيين
CREATE TABLE workers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    skills TEXT[] DEFAULT '{}',
    experience_years INTEGER DEFAULT 0,
    hourly_rate DECIMAL(10,2),
    availability_status TEXT DEFAULT 'available' CHECK (availability_status IN ('available', 'busy', 'offline')),
    location_lat DECIMAL(10,8),
    location_lng DECIMAL(11,8),
    rating DECIMAL(3,2) DEFAULT 0.0,
    total_jobs INTEGER DEFAULT 0,
    total_earnings DECIMAL(12,2) DEFAULT 0.0,
    bio TEXT,
    portfolio_images TEXT[] DEFAULT '{}',
    national_id TEXT,
    is_background_checked BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- جدول الطلبات والخدمات
CREATE TABLE orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id UUID REFERENCES users(id) ON DELETE CASCADE,
    worker_id UUID REFERENCES workers(id) ON DELETE SET NULL,
    title TEXT NOT NULL,
    service_name TEXT, -- إضافة العمود الناقص
    description TEXT,
    category TEXT NOT NULL,
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'in_progress', 'completed', 'cancelled')),
    price DECIMAL(10,2),
    estimated_duration INTEGER, -- in minutes
    location_lat DECIMAL(10,8),
    location_lng DECIMAL(11,8),
    location_address TEXT,
    location TEXT, -- إضافة العمود الناقص
    client_name TEXT, -- إضافة العمود الناقص
    worker_name TEXT, -- إضافة العمود الناقص
    images TEXT[] DEFAULT '{}',
    scheduled_at TIMESTAMP WITH TIME ZONE,
    started_at TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,
    payment_status TEXT DEFAULT 'pending' CHECK (payment_status IN ('pending', 'paid', 'refunded')),
    payment_method TEXT CHECK (payment_method IN ('cash', 'card', 'wallet')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- جدول المراجعات والتقييمات
CREATE TABLE reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
    reviewer_id UUID REFERENCES users(id) ON DELETE CASCADE,
    reviewed_id UUID REFERENCES users(id) ON DELETE CASCADE,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- جدول المحادثات
CREATE TABLE chats (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
    participant_1 UUID REFERENCES users(id) ON DELETE CASCADE,
    participant_2 UUID REFERENCES users(id) ON DELETE CASCADE,
    last_message TEXT,
    last_message_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- جدول الرسائل
CREATE TABLE messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    chat_id UUID REFERENCES chats(id) ON DELETE CASCADE,
    sender_id UUID REFERENCES users(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    message_type TEXT DEFAULT 'text' CHECK (message_type IN ('text', 'image', 'file', 'location')),
    file_url TEXT,
    is_read BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- جدول الإشعارات
CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('order', 'message', 'payment', 'system')),
    data JSONB,
    is_read BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- جدول المدفوعات
CREATE TABLE payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
    amount DECIMAL(10,2) NOT NULL,
    currency TEXT DEFAULT 'EGP',
    payment_method TEXT NOT NULL,
    payment_status TEXT DEFAULT 'pending' CHECK (payment_status IN ('pending', 'completed', 'failed', 'refunded')),
    transaction_id TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- ==========================================
-- 🔍 إنشاء الفهارس للأداء
-- ==========================================

-- فهارس جدول المستخدمين
CREATE INDEX idx_users_phone ON users(phone);
CREATE INDEX idx_users_type ON users(type);
CREATE INDEX idx_users_email ON users(email);

-- فهارس جدول العمال
CREATE INDEX idx_workers_user_id ON workers(user_id);
CREATE INDEX idx_workers_skills ON workers USING gin(skills);
CREATE INDEX idx_workers_location ON workers(location_lat, location_lng);
CREATE INDEX idx_workers_rating ON workers(rating DESC);
CREATE INDEX idx_workers_availability ON workers(availability_status);

-- فهارس جدول الطلبات
CREATE INDEX idx_orders_client_id ON orders(client_id);
CREATE INDEX idx_orders_worker_id ON orders(worker_id);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_category ON orders(category);
CREATE INDEX idx_orders_location ON orders(location_lat, location_lng);
CREATE INDEX idx_orders_created_at ON orders(created_at DESC);

-- فهارس جدول المراجعات
CREATE INDEX idx_reviews_order_id ON reviews(order_id);
CREATE INDEX idx_reviews_reviewed_id ON reviews(reviewed_id);
CREATE INDEX idx_reviews_rating ON reviews(rating);

-- فهارس جدول المحادثات
CREATE INDEX idx_chats_order_id ON chats(order_id);
CREATE INDEX idx_chats_participants ON chats(participant_1, participant_2);

-- فهارس جدول الرسائل
CREATE INDEX idx_messages_chat_id ON messages(chat_id);
CREATE INDEX idx_messages_sender_id ON messages(sender_id);
CREATE INDEX idx_messages_created_at ON messages(created_at DESC);

-- فهارس جدول الإشعارات
CREATE INDEX idx_notifications_user_id ON notifications(user_id);
CREATE INDEX idx_notifications_is_read ON notifications(is_read);
CREATE INDEX idx_notifications_type ON notifications(type);

-- ==========================================
-- 🔒 إعداد Row Level Security
-- ==========================================

-- تفعيل RLS على جميع الجداول
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE workers ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE chats ENABLE ROW LEVEL SECURITY;
ALTER TABLE messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;

-- ==========================================
-- 📋 سياسات الأمان (RLS Policies)
-- ==========================================

-- سياسات جدول المستخدمين
CREATE POLICY "Users can view their own data" ON users
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update their own data" ON users
    FOR UPDATE USING (auth.uid() = id);

-- سياسات جدول الطلبات
CREATE POLICY "Allow workers to see pending orders" ON orders
    FOR SELECT
    TO authenticated
    USING (get_my_claim('user_type') = 'worker' AND status = 'pending' AND worker_id IS NULL);

CREATE POLICY "Allow client to see their own orders" ON orders
    FOR SELECT
    TO authenticated
    USING (get_my_claim('user_type') = 'client' AND client_id = auth.uid());

CREATE POLICY "Allow worker to see their assigned orders" ON orders
    FOR SELECT
    TO authenticated
    USING (get_my_claim('user_type') = 'worker' AND worker_id = (SELECT id FROM workers WHERE user_id = auth.uid()));

CREATE POLICY "Users can insert their own data" ON users
    FOR INSERT WITH CHECK (auth.uid() = id);

-- سياسات جدول العمال
CREATE POLICY "Anyone can view worker profiles" ON workers
    FOR SELECT USING (true);

CREATE POLICY "Workers can update their own profiles" ON workers
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Workers can insert their own profiles" ON workers
    FOR INSERT WITH CHECK (auth.uid() = user_id);

-- سياسات جدول الطلبات
CREATE POLICY "Users can view their orders" ON orders
    FOR SELECT USING (
        auth.uid() = client_id OR 
        auth.uid() = (SELECT user_id FROM workers WHERE id = worker_id)
    );

CREATE POLICY "Clients can create orders" ON orders
    FOR INSERT WITH CHECK (auth.uid() = client_id);

CREATE POLICY "Clients and workers can update orders" ON orders
    FOR UPDATE USING (
        auth.uid() = client_id OR 
        auth.uid() = (SELECT user_id FROM workers WHERE id = worker_id)
    );

-- سياسات جدول المراجعات
CREATE POLICY "Anyone can view reviews" ON reviews
    FOR SELECT USING (true);

CREATE POLICY "Users can create reviews for their orders" ON reviews
    FOR INSERT WITH CHECK (
        auth.uid() = reviewer_id AND
        EXISTS (
            SELECT 1 FROM orders 
            WHERE id = order_id AND 
            (client_id = auth.uid() OR worker_id = (SELECT id FROM workers WHERE user_id = auth.uid()))
        )
    );

-- سياسات جدول المحادثات
CREATE POLICY "Participants can view their chats" ON chats
    FOR SELECT USING (
        auth.uid() = participant_1 OR auth.uid() = participant_2
    );

CREATE POLICY "Order participants can create chats" ON chats
    FOR INSERT WITH CHECK (
        auth.uid() = participant_1 OR auth.uid() = participant_2
    );

-- سياسات جدول الرسائل
CREATE POLICY "Chat participants can view messages" ON messages
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM chats 
            WHERE id = chat_id AND 
            (participant_1 = auth.uid() OR participant_2 = auth.uid())
        )
    );

CREATE POLICY "Chat participants can send messages" ON messages
    FOR INSERT WITH CHECK (
        auth.uid() = sender_id AND
        EXISTS (
            SELECT 1 FROM chats 
            WHERE id = chat_id AND 
            (participant_1 = auth.uid() OR participant_2 = auth.uid())
        )
    );

-- سياسات جدول الإشعارات
CREATE POLICY "Users can view their notifications" ON notifications
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can update their notifications" ON notifications
    FOR UPDATE USING (auth.uid() = user_id);

-- سياسات جدول المدفوعات
CREATE POLICY "Users can view their payments" ON payments
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM orders 
            WHERE id = order_id AND 
            (client_id = auth.uid() OR worker_id = (SELECT id FROM workers WHERE user_id = auth.uid()))
        )
    );

-- ==========================================
-- 📊 إنشاء Views للإحصائيات
-- ==========================================

-- View للعمال مع إحصائياتهم
CREATE VIEW worker_stats AS
SELECT 
    w.*,
    u.name,
    u.email,
    u.phone,
    u.profile_image,
    COALESCE(review_stats.avg_rating, 0) as avg_rating,
    COALESCE(review_stats.review_count, 0) as review_count,
    COALESCE(order_stats.completed_orders, 0) as completed_orders
FROM workers w
JOIN users u ON w.user_id = u.id
LEFT JOIN (
    SELECT 
        r.reviewed_id,
        AVG(r.rating) as avg_rating,
        COUNT(*) as review_count
    FROM reviews r
    JOIN users u ON r.reviewed_id = u.id
    WHERE u.type = 'worker'
    GROUP BY r.reviewed_id
) review_stats ON u.id = review_stats.reviewed_id
LEFT JOIN (
    SELECT 
        w.id,
        COUNT(*) as completed_orders
    FROM workers w
    JOIN orders o ON w.id = o.worker_id
    WHERE o.status = 'completed'
    GROUP BY w.id
) order_stats ON w.id = order_stats.id;

-- ==========================================
-- 🔄 Functions للعمليات المتقدمة
-- ==========================================

-- Function لتحديث تقييم العامل
CREATE OR REPLACE FUNCTION update_worker_rating(worker_user_id UUID)
RETURNS VOID AS $$
BEGIN
    UPDATE workers 
    SET rating = (
        SELECT AVG(rating) 
        FROM reviews 
        WHERE reviewed_id = worker_user_id
    )
    WHERE user_id = worker_user_id;
END;
$$ LANGUAGE plpgsql;

-- Function لإرسال إشعار
CREATE OR REPLACE FUNCTION send_notification(
    p_user_id UUID,
    p_title TEXT,
    p_body TEXT,
    p_type TEXT,
    p_data JSONB DEFAULT '{}'
)
RETURNS UUID AS $$
DECLARE
    notification_id UUID;
BEGIN
    INSERT INTO notifications (user_id, title, body, type, data)
    VALUES (p_user_id, p_title, p_body, p_type, p_data)
    RETURNING id INTO notification_id;
    
    RETURN notification_id;
END;
$$ LANGUAGE plpgsql;

-- ==========================================
-- 🎯 Triggers للعمليات التلقائية
-- ==========================================

-- Trigger لتحديث updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- تطبيق الـ trigger على الجداول
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_workers_updated_at BEFORE UPDATE ON workers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_orders_updated_at BEFORE UPDATE ON orders
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Trigger لتحديث تقييم العامل عند إضافة مراجعة
CREATE OR REPLACE FUNCTION trigger_update_worker_rating()
RETURNS TRIGGER AS $$
BEGIN
    PERFORM update_worker_rating(NEW.reviewed_id);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER after_review_insert
    AFTER INSERT ON reviews
    FOR EACH ROW
    EXECUTE FUNCTION trigger_update_worker_rating();

-- ==========================================
-- 📝 إدخال بيانات تجريبية (اختياري)
-- ==========================================

-- إدخال مستخدم admin تجريبي
INSERT INTO users (id, email, name, type, is_verified) VALUES 
    ('00000000-0000-0000-0000-000000000001', 'admin@shoglana.com', 'مدير النظام', 'admin', true);

-- إدخال فئات الخدمات
INSERT INTO users (email, name, type, is_verified) VALUES 
    ('plumber@test.com', 'سباك محترف', 'worker', true),
    ('electrician@test.com', 'كهربائي خبير', 'worker', true),
    ('client@test.com', 'عميل تجريبي', 'client', true);

-- ==========================================
-- ✅ تأكيد إنشاء Schema
-- ==========================================

-- اختبار البيانات
SELECT 'Schema created successfully! 🎉' as status;
SELECT 'Total tables: ' || count(*) as table_count FROM information_schema.tables WHERE table_schema = 'public';
SELECT 'Total indexes: ' || count(*) as index_count FROM pg_indexes WHERE schemaname = 'public';
