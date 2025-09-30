import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/smart_ad_service.dart';
import '../../../../core/widgets/native_ad_widget.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_state.dart';
import '../widgets/chat_list_item.dart';
import 'chat_details_page.dart';

class ChatsPage extends StatefulWidget {
  const ChatsPage({Key? key}) : super(key: key);

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isFirstLoad = true;
  bool _showAd = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.forward();
    
    context.read<ChatCubit>().loadChats();
    
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _isFirstLoad = false;
        });
      }
    });

    // إظهار إعلان بعد 3 ثوان (ذكي وغير مزعج)
    _scheduleSmartAd();
  }

  void _scheduleSmartAd() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && SmartAdService.instance.shouldShowAd()) {
        setState(() {
          _showAd = true;
        });
      }
    });
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top),
          _buildPageHeader(),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: BlocConsumer<ChatCubit, ChatState>(
                listener: (context, state) {
                  if (state.errorMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(state.errorMessage!),
                        backgroundColor: Colors.red,
                      ),
                    );
                    context.read<ChatCubit>().clearError();
                  }
                },
                builder: (context, state) {
                  if (state.isChatsLoading && state.chats.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 50,
                            height: 50,
                            child: CircularProgressIndicator(
                              color: AppTheme.primaryColor,
                              strokeWidth: 3,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'جاري تحميل المحادثات...',
                            style: TextStyle(
                              color: AppTheme.textMedium,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  
                  if (state.chats.isEmpty) {
                    return _buildEmptyChatsView();
                  }
                  
                  return RefreshIndicator(
                    onRefresh: () async {
                      await context.read<ChatCubit>().loadChats();
                    },
                    color: AppTheme.primaryColor,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 70),
                      itemCount: _buildItemCount(state.chats.length),
                      itemBuilder: (context, index) {
                        return _buildListItem(context, state, index);
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // حساب عدد العناصر (الشاتات + الإعلانات)
  int _buildItemCount(int chatsLength) {
    if (chatsLength == 0) return 0;
    
    int count = chatsLength;
    // إضافة إعلان كل 4 شاتات
    count += (chatsLength / 4).floor();
    // إضافة إعلان في البداية إذا كان هناك أكثر من 2 شاتات
    if (chatsLength > 2) count += 1;
    
    return count;
  }

  // بناء عنصر القائمة (شات أو إعلان)
  Widget _buildListItem(BuildContext context, ChatState state, int index) {
    final actualChatsLength = state.chats.length;
    
    // إعلان في البداية (بعد أول شاتين)
    if (index == 2 && actualChatsLength > 2 && _showAd) {
      return _buildNativeAd('chat_top');
    }
    
    // حساب فهرس الشات الحقيقي
    int chatIndex = index;
    if (actualChatsLength > 2 && index > 2) {
      chatIndex = index - 1; // تعويض الإعلان في البداية
    }
    
    // إعلانات متوسطة كل 4 شاتات
    if (chatIndex > 0 && (chatIndex + 1) % 5 == 0 && _showAd) {
      return _buildNativeAd('chat_middle_$chatIndex');
    }
    
    // تعديل فهرس الشات إذا كان هناك إعلانات متوسطة
    int adjustedIndex = chatIndex;
    if (actualChatsLength > 2 && chatIndex > 2) {
      adjustedIndex -= ((chatIndex - 2) / 5).floor();
    }
    
    // التأكد من أن الفهرس صحيح
    if (adjustedIndex >= actualChatsLength) {
      return const SizedBox.shrink();
    }
    
    final chat = state.chats[adjustedIndex];
    
    return AnimatedOpacity(
      opacity: _isFirstLoad ? 0 : 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      child: AnimatedPadding(
        padding: EdgeInsets.only(top: _isFirstLoad ? 20 : 0),
        duration: Duration(milliseconds: 300 + (adjustedIndex * 50)),
        curve: Curves.easeOutQuart,
        child: ChatListItem(
          chat: chat,
          isSelected: chat.id == state.currentChatId,
          onTap: () {
            context.read<ChatCubit>().selectChat(chat);
            
            Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) => 
                  BlocProvider.value(
                    value: context.read<ChatCubit>(),
                    child: const ChatDetailsPage(),
                  ),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  const begin = Offset(1.0, 0.0);
                  const end = Offset.zero;
                  const curve = Curves.easeInOut;
                  var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
                  var offsetAnimation = animation.drive(tween);
                  return SlideTransition(
                    position: offsetAnimation,
                    child: FadeTransition(
                      opacity: animation,
                      child: child,
                    ),
                  );
                },
                transitionDuration: const Duration(milliseconds: 300),
              ),
            );
          },
        ),
      ),
    );
  }

  // بناء إعلان Native متكامل
  Widget _buildNativeAd(String id) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryColor.withOpacity(0.05),
                Colors.white,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // عنوان الإعلان
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'إعلان',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      setState(() {
                        _showAd = false;
                      });
                      SmartAdService.instance.recordAdDismissed();
                    },
                    icon: Icon(
                      Icons.close,
                      size: 16,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // محتوى الإعلان
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.local_offer,
                      color: AppTheme.primaryColor,
                      size: 24,
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'خدمات شغلانة المميزة',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'احصل على أفضل الصنايعية في منطقتك',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  ElevatedButton(
                    onPressed: () {
                      SmartAdService.instance.recordAdClicked();
                      // يمكن توجيه المستخدم لصفحة معينة
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    child: const Text(
                      'عرض',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildPageHeader() {
    return FadeTransition(
      opacity: _animationController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, -0.2),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _animationController,
          curve: Curves.easeOutCubic,
        )),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'المحادثات',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'تواصل مع الصنايعية',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textMedium,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildEmptyChatsView() {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: FadeTransition(
          opacity: _animationController,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.2),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _animationController,
              curve: Curves.easeOutCubic,
            )),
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
                  'لا توجد محادثات بعد',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'ستظهر محادثاتك مع الصنايعية هنا',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.textMedium,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                // إعلان في حالة الفراغ
                if (_showAd) ...[
                  const SizedBox(height: 32),
                  _buildEmptyStateAd(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // إعلان في حالة عدم وجود شاتات
  Widget _buildEmptyStateAd() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor.withOpacity(0.1),
            AppTheme.primaryColor.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.star,
                color: AppTheme.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'نصيحة من شغلانة',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Text(
            'ابدأ بطلب خدمة وستجد أفضل الصنايعية في منطقتك يتواصلون معك!',
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.textDark,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 16),
          
          ElevatedButton(
            onPressed: () {
              SmartAdService.instance.recordAdClicked();
              // توجيه لصفحة الخدمات
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'اطلب خدمة الآن',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
} 