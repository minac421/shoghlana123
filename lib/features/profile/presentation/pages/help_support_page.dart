import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';

class HelpSupportPage extends StatelessWidget {
  const HelpSupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المساعدة والدعم'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // بطاقة الدعم الفني
            _buildSupportCard(
              context,
              title: 'تواصل مع الدعم الفني',
              description: 'هل لديك مشكلة أو استفسار؟ فريق الدعم الفني جاهز لمساعدتك على مدار الساعة',
              icon: Icons.support_agent,
              onTap: () {
                // فتح محادثة الدعم الفني
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('سيتم توفير هذه الخدمة قريبًا'),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 16),
            
            // بطاقة الأسئلة الشائعة
            _buildSupportCard(
              context,
              title: 'الأسئلة الشائعة',
              description: 'إجابات على الأسئلة المتكررة حول استخدام التطبيق والخدمات المقدمة',
              icon: Icons.question_answer,
              onTap: () {
                Navigator.push(
                  context, 
                  MaterialPageRoute(
                    builder: (context) => const FaqPage(),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 16),
            
            // بطاقة تقديم شكوى
            _buildSupportCard(
              context,
              title: 'تقديم شكوى',
              description: 'إذا واجهت مشكلة في إحدى الخدمات، يمكنك تقديم شكوى وسنعمل على حلها',
              icon: Icons.report_problem,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('سيتم توفير هذه الخدمة قريبًا'),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 16),
            
            // بطاقة الاقتراحات
            _buildSupportCard(
              context,
              title: 'اقتراحات التحسين',
              description: 'شاركنا أفكارك واقتراحاتك لتحسين خدماتنا وتجربة استخدام التطبيق',
              icon: Icons.lightbulb,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('سيتم توفير هذه الخدمة قريبًا'),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 32),
            
            // معلومات الاتصال
            const Text(
              'وسائل الاتصال',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // رقم الهاتف
            ListTile(
              leading: Icon(
                Icons.phone,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text('رقم الهاتف'),
              subtitle: const Text('02-xxxxx-xxxx'),
              onTap: () {
                // اتصال بالرقم
              },
            ),
            
            // البريد الإلكتروني
            ListTile(
              leading: Icon(
                Icons.email,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text('البريد الإلكتروني'),
              subtitle: const Text('support@shoglana.com'),
              onTap: () {
                // فتح تطبيق البريد
              },
            ),
            
            // الموقع الإلكتروني
            ListTile(
              leading: Icon(
                Icons.language,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: const Text('الموقع الإلكتروني'),
              subtitle: const Text('www.shoglana.com'),
              onTap: () {
                // فتح الموقع
              },
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSupportCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                child: Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الأسئلة الشائعة'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          ExpansionTile(
            title: const Text('كيف يمكنني طلب خدمة؟'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'يمكنك طلب خدمة من خلال اختيار الخدمة المناسبة من الصفحة الرئيسية، ثم اختيار العامل المناسب وملء التفاصيل المطلوبة ثم تأكيد الطلب.',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
            ],
          ),
          ExpansionTile(
            title: const Text('كيف يمكنني متابعة طلبي؟'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'يمكنك متابعة طلبك من خلال قسم "الطلبات" في القائمة السفلية، حيث ستجد جميع طلباتك الحالية والسابقة مع إمكانية متابعة حالة كل طلب.',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
            ],
          ),
          ExpansionTile(
            title: const Text('ما هي طرق الدفع المتاحة؟'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'حاليًا يمكنك الدفع عند استلام الخدمة (كاش)، وقريبًا سيتم إضافة خيارات الدفع الإلكتروني المختلفة.',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
            ],
          ),
          ExpansionTile(
            title: const Text('كيف يمكنني تقييم الخدمة؟'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'بعد اكتمال الخدمة، ستتلقى إشعارًا لتقييم الخدمة والعامل. يمكنك أيضًا الذهاب إلى تفاصيل الطلب في قسم "الطلبات" وتقييم الخدمة من هناك.',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
            ],
          ),
          ExpansionTile(
            title: const Text('كيف يمكنني تسجيل حساب جديد؟'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'يمكنك تسجيل حساب جديد من خلال الضغط على "إنشاء حساب" في صفحة تسجيل الدخول، ثم إدخال بياناتك الشخصية واختيار نوع الحساب (عميل أو مقدم خدمة).',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
            ],
          ),
          ExpansionTile(
            title: const Text('هل يمكنني إلغاء طلب بعد تأكيده؟'),
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'نعم، يمكنك إلغاء الطلب طالما لم يبدأ العمل فيه بعد. يمكنك الذهاب إلى تفاصيل الطلب والضغط على زر "إلغاء الطلب".',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
} 