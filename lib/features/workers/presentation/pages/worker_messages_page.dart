import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/animations/fade_slide_animation.dart';
import 'worker_chat_details_page.dart';

class WorkerMessagesPage extends StatefulWidget {
  const WorkerMessagesPage({super.key});

  @override
  State<WorkerMessagesPage> createState() => _WorkerMessagesPageState();
}

class _WorkerMessagesPageState extends State<WorkerMessagesPage> with SingleTickerProviderStateMixin {
  // حالة البحث عن محادثة
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  late AnimationController _animationController;
  bool _isFirstLoad = true;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.forward();
    
    // تعيين متغير التحميل الأول بعد تحميل البيانات
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _isFirstLoad = false;
        });
      }
    });
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cardColor,
      body: Column(
        children: [
          // إضافة مساحة افتراضية صغيرة جداً للأمان
          SizedBox(height: MediaQuery.of(context).padding.top),
          // عنوان الصفحة مع أنيميشن
          _buildPageHeader(),
          // شريط البحث إذا كان مفعلاً
          if (_isSearching) _buildSearchBar(),
          // محتوى الرسائل
          Expanded(
            child: _buildChatsList(),
          ),
        ],
      ),
    );
  }
  
  // بناء رأس الصفحة
  Widget _buildPageHeader() {
    return FadeSlideAnimation(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.chat_rounded,
                color: AppTheme.primaryColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'الرسائل',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'تواصل مع العملاء',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textMedium,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  _isSearching = !_isSearching;
                  if (!_isSearching) {
                    _searchController.clear();
                  }
                });
              },
              icon: Icon(
                _isSearching ? Icons.close : Icons.search,
                color: AppTheme.textDark,
              ),
            ),
          ],
        ),
      ),
      index: 0,
      isVertical: true,
    );
  }

  // بناء شريط البحث
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'البحث في الرسائل...',
          prefixIcon: Icon(Icons.search, color: AppTheme.textMedium),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppTheme.primaryColor.withOpacity(0.1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppTheme.primaryColor),
          ),
          filled: true,
          fillColor: AppTheme.primaryColor.withOpacity(0.05),
        ),
        onChanged: (query) {
          setState(() {});
        },
      ),
    );
  }

  Widget _buildChatsList() {
    // الحصول على بيانات الدردشات
    final chats = _getDummyChats();
    
    // تطبيق البحث إذا كان مفعلاً
    final filteredChats = _isSearching && _searchController.text.isNotEmpty
        ? chats.where((chat) => 
            chat['name'].toString().contains(_searchController.text) ||
            chat['lastMessage'].toString().contains(_searchController.text)
          ).toList()
        : chats;
    
    if (filteredChats.isEmpty) {
      return _buildEmptyChatsView();
    }
    
    return RefreshIndicator(
      onRefresh: () async {
        // محاكاة تحديث البيانات
        await Future.delayed(const Duration(seconds: 1));
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 70),
        itemCount: filteredChats.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final chat = filteredChats[index];
          return FadeSlideAnimation(
            child: _buildChatListItem(chat),
            index: index,
            isVertical: true,
          );
        },
      ),
    );
  }

  Widget _buildEmptyChatsView() {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: FadeSlideAnimation(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chat_bubble_outline,
                  size: 60,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _isSearching ? 'لا توجد نتائج للبحث' : 'لا توجد رسائل بعد',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              if (!_isSearching) ...[
                const SizedBox(height: 12),
                Text(
                  'ستظهر محادثاتك مع العملاء هنا',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textMedium,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
          index: 0,
          isVertical: true,
        ),
      ),
    );
  }
  
  Widget _buildChatListItem(Map<String, dynamic> chat) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => WorkerChatDetailsPage(
                  clientName: chat['name'],
                  serviceName: chat['serviceName'],
                  orderId: chat['orderId'],
                  clientId: chat['id'],
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          splashColor: AppTheme.primaryColor.withOpacity(0.1),
          highlightColor: AppTheme.primaryColor.withOpacity(0.05),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // صورة المستخدم أو الحرف الأول من اسمه
                Hero(
                  tag: 'messages_avatar_${chat['id']}',
                  child: Stack(
                    children: [
                      Container(
                         decoration: BoxDecoration(
                           shape: BoxShape.circle,
                           border: Border.all(
                             color: AppTheme.primaryColor.withOpacity(0.2),
                             width: 2,
                           ),
                         ),
                         child: CircleAvatar(
                           radius: 28,
                           backgroundColor: AppTheme.primaryColor.withOpacity(0.05),
                           child: Text(
                             chat['name'][0],
                             style: TextStyle(
                               fontSize: 18,
                               fontWeight: FontWeight.bold,
                               color: AppTheme.primaryColor,
                             ),
                           ),
                         ),
                       ),
                       // مؤشر الحالة الإلكترونية
                       if (chat['isOnline'] == true)
                         Positioned(
                           right: 2,
                           bottom: 2,
                           child: Container(
                             width: 16,
                             height: 16,
                             decoration: BoxDecoration(
                               color: Colors.green,
                               shape: BoxShape.circle,
                               border: Border.all(
                                 color: Colors.white,
                                 width: 2,
                               ),
                             ),
                           ),
                         ),
                      if (chat['unread'] > 0)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppTheme.errorColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2,
                              ),
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 20,
                              minHeight: 20,
                            ),
                            child: Text(
                              chat['unread'].toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              chat['name'],
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppTheme.textDark,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            chat['time'],
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textMedium,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (chat['lastMessageSent'] == true) ...[
                            Icon(
                              chat['read'] ? Icons.done_all : Icons.done,
                              size: 16,
                              color: chat['read'] ? AppTheme.primaryColor : AppTheme.textMedium,
                            ),
                            const SizedBox(width: 4),
                          ],
                          Expanded(
                            child: Text(
                              chat['lastMessage'],
                              style: TextStyle(
                                fontSize: 14,
                                color: chat['unread'] > 0 ? AppTheme.textDark : AppTheme.textMedium,
                                fontWeight: chat['unread'] > 0 ? FontWeight.w600 : FontWeight.normal,
                                overflow: TextOverflow.ellipsis,
                              ),
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  // بيانات وهمية للمحادثات
  List<Map<String, dynamic>> _getDummyChats() {
    return [
      {
        'id': '1',
        'name': 'أحمد محمد',
        'lastMessage': 'شكراً لك على الخدمة الممتازة',
        'time': '10:30 ص',
        'unread': 2,
        'read': true,
        'lastMessageSent': false,
        'avatar': null,
        'isOnline': true,
        'serviceName': 'إصلاح مكيف',
        'orderId': 'ORD-001',
      },
      {
        'id': '2',
        'name': 'فاطمة علي',
        'lastMessage': 'متى يمكنك القدوم؟',
        'time': '9:15 ص',
        'unread': 1,
        'read': false,
        'lastMessageSent': false,
        'avatar': null,
        'isOnline': false,
        'serviceName': 'صيانة سباكة',
        'orderId': 'ORD-002',
      },
      {
        'id': '3',
        'name': 'محمود حسن',
        'lastMessage': 'تم إنجاز العمل بنجاح',
        'time': 'أمس',
        'unread': 0,
        'read': true,
        'lastMessageSent': true,
        'avatar': null,
        'isOnline': true,
        'serviceName': 'إصلاح كهرباء',
        'orderId': 'ORD-003',
      },
      {
        'id': '4',
        'name': 'سارة أحمد',
        'lastMessage': 'هل يمكنك إصلاح المكيف؟',
        'time': 'أمس',
        'unread': 0,
        'read': true,
        'lastMessageSent': false,
        'avatar': null,
        'isOnline': false,
        'serviceName': 'تنظيف منزل',
        'orderId': 'ORD-004',
      },
      {
        'id': '5',
        'name': 'خالد عبدالله',
        'lastMessage': 'ممتاز، شكراً جزيلاً',
        'time': '2 أيام',
        'unread': 0,
        'read': true,
        'lastMessageSent': false,
        'avatar': null,
        'isOnline': true,
        'serviceName': 'دهان جدران',
        'orderId': 'ORD-005',
      },
      {
        'id': '6',
        'name': 'نورا سالم',
        'lastMessage': 'في انتظار ردك',
        'time': '3 أيام',
        'unread': 3,
        'read': false,
        'lastMessageSent': false,
        'avatar': null,
        'isOnline': false,
        'serviceName': 'خدمة تنظيف',
        'orderId': 'ORD-006',
      },
    ];
  }
}