import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/smart_ad_service.dart';
import '../../../../core/widgets/native_ad_widget.dart';
import '../../domain/models/chat_message_model.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_state.dart';
import '../widgets/chat_message_item.dart';
import '../widgets/chat_input.dart';

class ChatDetailsPage extends StatefulWidget {
  const ChatDetailsPage({Key? key}) : super(key: key);

  @override
  State<ChatDetailsPage> createState() => _ChatDetailsPageState();
}

class _ChatDetailsPageState extends State<ChatDetailsPage> with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late AnimationController _animationController;
  bool _showAd = false;
  int _messageCount = 0;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.forward();
    
    // إظهار إعلان بعد فترة مناسبة وبعد عدد رسائل معين
    _scheduleSmartAd();
  }

  void _scheduleSmartAd() {
    // إظهار إعلان بعد 10 رسائل أو 2 دقيقة
    Future.delayed(const Duration(minutes: 2), () {
      if (mounted && SmartAdService.instance.shouldShowAd()) {
        setState(() {
          _showAd = true;
        });
      }
    });
  }
  
  @override
  void dispose() {
    _scrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }
  
  // التمرير إلى أسفل بعد إرسال رسالة جديدة
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }
  
  // رفع صورة من المعرض
  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      
      if (image != null) {
        // إرسال الصورة
        context.read<ChatCubit>().sendImageMessage(image.path);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في رفع الصورة: $e')),
      );
    }
  }
  
  // إرسال الموقع الحالي
  Future<void> _sendLocation() async {
    try {
      // إرسال الموقع
      context.read<ChatCubit>().sendLocationMessage();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في إرسال الموقع: $e')),
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChatCubit, ChatState>(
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
        
        // التمرير إلى أسفل بعد تحميل الرسائل أو إرسال رسالة جديدة
        if (state.messagesStatus == ChatStatus.loaded) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollToBottom();
          });
        }

        // تحديث عداد الرسائل لإظهار الإعلان
        if (state.messages.length > _messageCount) {
          _messageCount = state.messages.length;
          // إظهار إعلان كل 15 رسالة
          if (_messageCount > 0 && _messageCount % 15 == 0) {
            if (SmartAdService.instance.shouldShowAd()) {
              setState(() {
                _showAd = true;
              });
            }
          }
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: _buildAppBar(state),
          body: Column(
            children: [
              // عرض معلومات الطلب المرتبط (إن وجد)
              if (state.serviceName != null)
                _buildServiceInfoBanner(state),
                
              // قائمة الرسائل
              Expanded(
                child: state.isMessagesLoading && state.messages.isEmpty
                    ? _buildLoadingView()
                    : state.messages.isEmpty
                        ? _buildEmptyMessagesView()
                        : _buildMessagesList(state),
              ),
              
              // مربع إدخال الرسالة
              SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: _animationController,
                  curve: Curves.easeOutQuart,
                )),
                child: ChatInput(
                isLoading: state.isSending,
                onSendMessage: (text) {
                  context.read<ChatCubit>().sendTextMessage(text);
                  
                  // تمرير إلى أسفل بعد إرسال الرسالة
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _scrollToBottom();
                  });
                },
                onAttachImage: _pickImage,
                onAttachLocation: _sendLocation,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  
  // بناء شريط العنوان
  PreferredSizeWidget _buildAppBar(ChatState state) {
    return AppBar(
      backgroundColor: AppTheme.primaryColor,
      elevation: 0,
      title: Row(
        children: [
          Hero(
            tag: 'client_chat_details_avatar_${state.otherUserId ?? "chat"}',
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
              ),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: AppTheme.primaryColor.withOpacity(0.5),
                child: Text(
                  state.otherUserName != null && state.otherUserName!.isNotEmpty
                      ? state.otherUserName![0]
                      : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  state.otherUserName ?? 'محادثة',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'متصل الآن',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // زر مكالمة
        IconButton(
          icon: const Icon(Icons.call, color: Colors.white),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('سيتم تفعيل هذه الميزة قريباً')),
            );
          },
        ),
        // زر معلومات
        IconButton(
          icon: const Icon(Icons.info_outline, color: Colors.white),
          onPressed: () => _showUserInfoDialog(context, state),
        ),
      ],
    );
  }
  
  // بناء شريط معلومات الخدمة
  Widget _buildServiceInfoBanner(ChatState state) {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, -1),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutQuart,
      )),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.primaryColor.withOpacity(0.1),
              AppTheme.primaryColor.withOpacity(0.05),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          border: Border(
            bottom: BorderSide(
              color: AppTheme.primaryColor.withOpacity(0.1),
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.home_repair_service,
                color: AppTheme.primaryColor,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'طلب: ${state.serviceName}',
                    style: TextStyle(
                      color: AppTheme.textDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  if (state.orderId != null)
                    Text(
                      'رقم الطلب: ${state.orderId}',
                      style: TextStyle(
                        color: AppTheme.textMedium,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: AppTheme.primaryColor,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
  
  // عرض حالة التحميل
  Widget _buildLoadingView() {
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
            'جاري تحميل المحادثة...',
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
  
  // عرض حالة عدم وجود رسائل
  Widget _buildEmptyMessagesView() {
    return FadeTransition(
      opacity: _animationController,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _animationController,
          curve: Curves.easeOutCubic,
        )),
        child: Center(
          child: Column(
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
                'لا توجد رسائل بعد',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'ابدأ المحادثة بإرسال رسالة',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.textMedium,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // بناء قائمة الرسائل
  Widget _buildMessagesList(ChatState state) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(12),
      itemCount: _getItemCount(state.messages.length),
      itemBuilder: (context, index) {
        return _buildMessageItem(context, state, index);
      },
    );
  }

  // حساب عدد العناصر (رسائل + إعلانات)
  int _getItemCount(int messagesLength) {
    if (messagesLength == 0) return 0;
    
    int count = messagesLength;
    // إضافة إعلان كل 10 رسائل
    if (_showAd && messagesLength > 5) {
      count += (messagesLength / 10).floor();
    }
    
    return count;
  }

  // بناء عنصر الرسالة أو الإعلان
  Widget _buildMessageItem(BuildContext context, ChatState state, int index) {
    final messagesLength = state.messages.length;
    
    // إعلان كل 10 رسائل
    if (_showAd && index > 5 && (index + 1) % 11 == 0) {
      return _buildChatAd();
    }
    
    // حساب فهرس الرسالة الحقيقي
    int messageIndex = index;
    if (_showAd && index > 5) {
      messageIndex = index - ((index - 5) / 11).floor();
    }
    
    // التأكد من أن الفهرس صحيح
    if (messageIndex >= messagesLength) {
      return const SizedBox.shrink();
    }
    
    final message = state.messages[messageIndex];
    final isCurrentUser = message.senderId != state.otherUserId;
    
    // حساب تأخير الأنيميشن
    final delay = messageIndex / 20;
    
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: _animationController,
        curve: Interval(delay.clamp(0.0, 0.9), 1.0, curve: Curves.easeOut),
      ),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(isCurrentUser ? -0.5 : 0.5, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _animationController,
          curve: Interval(delay.clamp(0.0, 0.9), 1.0, curve: Curves.easeOutQuart),
        )),
        child: ChatMessageItem(
          message: message,
          isCurrentUser: isCurrentUser,
          onLongPress: () {
            if (isCurrentUser) {
              _showMessageOptions(context, message);
            }
          },
        ),
      ),
    );
  }

  // بناء إعلان متكامل في الشات
  Widget _buildChatAd() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryColor.withOpacity(0.1),
                Colors.white,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.primaryColor.withOpacity(0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // تسمية الإعلان
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'إعلان مفيد',
                      style: TextStyle(
                        fontSize: 9,
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _showAd = false;
                      });
                      SmartAdService.instance.recordAdDismissed();
                    },
                    child: Icon(
                      Icons.close,
                      size: 14,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // محتوى الإعلان
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.tips_and_updates,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                'نصيحة للحصول على أفضل خدمة',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 4),
              
              Text(
                'تواصل بوضوح مع الصنايعي واذكر كل التفاصيل',
                style: TextStyle(
                  fontSize: 10,
                  color: AppTheme.textMedium,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 12),
              
              GestureDetector(
                onTap: () {
                  SmartAdService.instance.recordAdClicked();
                  // يمكن إضافة إجراء معين هنا
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    'مفيد 👍',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // عرض خيارات الرسالة
  void _showMessageOptions(BuildContext context, ChatMessageModel message) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: Icon(Icons.copy, color: AppTheme.primaryColor),
              title: const Text('نسخ'),
              onTap: () {
                Clipboard.setData(ClipboardData(text: message.content));
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('تم نسخ الرسالة'),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: AppTheme.errorColor),
              title: const Text('حذف'),
              onTap: () {
                Navigator.pop(context);
                // تنفيذ حذف الرسالة
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('سيتم تفعيل هذه الميزة قريباً')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
  
  // عرض معلومات المستخدم أو الطلب
  void _showUserInfoDialog(BuildContext context, ChatState state) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(Icons.info_outline, color: AppTheme.primaryColor),
            const SizedBox(width: 8),
            const Text('معلومات'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              title: const Text('المستخدم'),
              subtitle: Text(state.otherUserName ?? 'غير معروف'),
              leading: CircleAvatar(
                backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                child: Icon(Icons.person, color: AppTheme.primaryColor),
              ),
            ),
            if (state.serviceName != null)
              ListTile(
                title: const Text('الخدمة'),
                subtitle: Text(state.serviceName!),
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                  child: Icon(Icons.home_repair_service, color: AppTheme.primaryColor),
                ),
              ),
            if (state.orderId != null)
              ListTile(
                title: const Text('رقم الطلب'),
                subtitle: Text(state.orderId!),
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                  child: Icon(Icons.confirmation_number, color: AppTheme.primaryColor),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'إغلاق',
              style: TextStyle(color: AppTheme.primaryColor),
            ),
          ),
        ],
      ),
    );
  }
}