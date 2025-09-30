import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/animations/fade_slide_animation.dart';

class WorkerChatDetailsPage extends StatefulWidget {
  final String clientName;
  final String? serviceName;
  final String? orderId;
  final String? clientId;

  const WorkerChatDetailsPage({
    Key? key,
    required this.clientName,
    this.serviceName,
    this.orderId,
    this.clientId,
  }) : super(key: key);

  @override
  State<WorkerChatDetailsPage> createState() => _WorkerChatDetailsPageState();
}

class _WorkerChatDetailsPageState extends State<WorkerChatDetailsPage>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late AnimationController _animationController;
  bool _isAttachmentMenuOpen = false;
  bool _isLoading = false;
  
  // قائمة الرسائل التجريبية
  List<Map<String, dynamic>> _messages = [];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.forward();
    _loadDummyMessages();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _messageController.dispose();
    _focusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _loadDummyMessages() {
    _messages = [
      {
        'id': '1',
        'content': 'مرحباً، أحتاج إلى إصلاح المكيف',
        'isFromWorker': false,
        'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
        'type': 'text',
      },
      {
        'id': '2',
        'content': 'أهلاً وسهلاً، سأكون عندك خلال ساعة',
        'isFromWorker': true,
        'timestamp': DateTime.now().subtract(const Duration(hours: 1, minutes: 45)),
        'type': 'text',
      },
      {
        'id': '3',
        'content': 'ممتاز، في انتظارك',
        'isFromWorker': false,
        'timestamp': DateTime.now().subtract(const Duration(hours: 1, minutes: 30)),
        'type': 'text',
      },
      {
        'id': '4',
        'content': 'وصلت إلى المبنى، أين الشقة؟',
        'isFromWorker': true,
        'timestamp': DateTime.now().subtract(const Duration(minutes: 30)),
        'type': 'text',
      },
    ];
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      
      if (image != null) {
        _sendMessage('تم إرسال صورة', type: 'image');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في رفع الصورة: $e')),
      );
    }
  }

  Future<void> _sendLocation() async {
    try {
      _sendMessage('تم إرسال الموقع الحالي', type: 'location');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في إرسال الموقع: $e')),
      );
    }
  }

  void _sendMessage(String content, {String type = 'text'}) {
    if (content.trim().isEmpty) return;

    setState(() {
      _messages.add({
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'content': content.trim(),
        'isFromWorker': true,
        'timestamp': DateTime.now(),
        'type': type,
      });
    });

    _messageController.clear();
    
    // إغلاق قائمة المرفقات إذا كانت مفتوحة
    if (_isAttachmentMenuOpen) {
      _toggleAttachmentMenu();
    }

    // التمرير إلى أسفل
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  void _toggleAttachmentMenu() {
    setState(() {
      _isAttachmentMenuOpen = !_isAttachmentMenuOpen;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // عرض معلومات الطلب المرتبط (إن وجد)
          if (widget.serviceName != null) _buildServiceInfoBanner(),
          
          // قائمة الرسائل
          Expanded(
            child: _messages.isEmpty
                ? _buildEmptyMessagesView()
                : _buildMessagesList(),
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
            child: _buildChatInput(),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppTheme.primaryColor,
      elevation: 0,
      title: Row(
        children: [
          Hero(
            tag: 'chat_details_avatar_${widget.clientId ?? "client"}',
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.cardColor,
                  width: 2,
                ),
              ),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: AppTheme.primaryColor.withOpacity(0.05),
                child: Text(
                  widget.clientName.isNotEmpty ? widget.clientName[0] : '؟',
                  style: TextStyle(
                    color: AppTheme.cardColor,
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
                  widget.clientName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppTheme.cardColor,
                  ),
                ),
                Text(
                  'العميل',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMedium,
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
          icon: Icon(Icons.call, color: AppTheme.cardColor),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('سيتم تفعيل هذه الميزة قريباً')),
            );
          },
        ),
        // زر معلومات
        IconButton(
          icon: Icon(Icons.info_outline, color: AppTheme.cardColor),
          onPressed: () => _showClientInfoDialog(),
        ),
      ],
    );
  }

  Widget _buildServiceInfoBanner() {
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
                    'طلب: ${widget.serviceName}',
                    style: TextStyle(
                      color: AppTheme.textDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  if (widget.orderId != null)
                    Text(
                      'رقم الطلب: ${widget.orderId}',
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
                'ابدأ المحادثة مع العميل',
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

  Widget _buildMessagesList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(12),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        final isFromWorker = message['isFromWorker'] as bool;
        
        return FadeSlideAnimation(
          index: index,
          child: _buildMessageItem(message, isFromWorker),
        );
      },
    );
  }

  Widget _buildMessageItem(Map<String, dynamic> message, bool isFromWorker) {
    final content = message['content'] as String;
    final timestamp = message['timestamp'] as DateTime;
    final type = message['type'] as String;
    
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment:
            isFromWorker ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isFromWorker) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.primaryColor.withOpacity(0.05),
              child: Text(
                widget.clientName[0],
                style: TextStyle(
                  color: AppTheme.primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: GestureDetector(
              onLongPress: () {
                if (isFromWorker) {
                  _showMessageOptions(message);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isFromWorker
                      ? AppTheme.primaryColor
                      : AppTheme.dividerColor,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(isFromWorker ? 16 : 4),
                    bottomRight: Radius.circular(isFromWorker ? 4 : 16),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (type == 'image')
                      Row(
                        children: [
                          Icon(
                            Icons.image,
                            color: isFromWorker ? AppTheme.cardColor : AppTheme.textMedium,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            content,
                            style: TextStyle(
                              color: isFromWorker ? AppTheme.cardColor : AppTheme.textDark,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      )
                    else if (type == 'location')
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: isFromWorker ? AppTheme.cardColor : AppTheme.textMedium,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            content,
                            style: TextStyle(
                              color: isFromWorker ? AppTheme.cardColor : AppTheme.textDark,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      )
                    else
                      Text(
                        content,
                        style: TextStyle(
                          color: isFromWorker ? AppTheme.cardColor : AppTheme.textDark,
                          fontSize: 14,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      _formatTime(timestamp),
                      style: TextStyle(
                        color: isFromWorker
                            ? AppTheme.cardColor.withOpacity(0.7)
                            : AppTheme.textMedium,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isFromWorker) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: AppTheme.primaryColor,
              child: const Icon(
                Icons.person,
                color: AppTheme.cardColor,
                size: 16,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChatInput() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            // قائمة المرفقات
            if (_isAttachmentMenuOpen)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  border: Border(
                    top: BorderSide(
                      color: AppTheme.dividerColor,
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildAttachmentOption(
                      icon: Icons.photo_camera,
                      label: 'صورة',
                      color: AppTheme.primaryColor,
                      onTap: _pickImage,
                    ),
                    _buildAttachmentOption(
                      icon: Icons.location_on,
                      label: 'موقع',
                      color: AppTheme.successColor,
                      onTap: _sendLocation,
                    ),
                  ],
                ),
              ),
            
            // مربع الإدخال
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  // زر المرفقات
                  GestureDetector(
                    onTap: _toggleAttachmentMenu,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _isAttachmentMenuOpen
                            ? AppTheme.primaryColor
                            : AppTheme.dividerColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.add,
                        color: _isAttachmentMenuOpen
                            ? AppTheme.cardColor
                            : AppTheme.textMedium,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  
                  // مربع النص
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.dividerColor,
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: _messageController,
                        focusNode: _focusNode,
                        maxLines: null,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (value) => _sendMessage(value),
                        decoration: InputDecoration(
                          hintText: 'اكتب رسالة...',
                          hintStyle: TextStyle(
                            color: AppTheme.textMedium,
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  
                  // زر الإرسال
                  GestureDetector(
                    onTap: () => _sendMessage(_messageController.text),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: _isLoading
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                color: AppTheme.cardColor,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.send,
                              color: AppTheme.cardColor,
                              size: 16,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: AppTheme.textMedium,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inMinutes < 1) {
      return 'الآن';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} د';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} س';
    } else {
      return '${timestamp.day}/${timestamp.month}';
    }
  }

  void _showMessageOptions(Map<String, dynamic> message) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: AppTheme.cardColor,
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
                color: AppTheme.textMedium,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: Icon(Icons.copy, color: AppTheme.primaryColor),
              title: const Text('نسخ'),
              onTap: () {
                Clipboard.setData(ClipboardData(text: message['content']));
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

  void _showClientInfoDialog() {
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
            const Text('معلومات العميل'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              title: const Text('اسم العميل'),
              subtitle: Text(widget.clientName),
              leading: CircleAvatar(
                backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                child: Icon(Icons.person, color: AppTheme.primaryColor),
              ),
            ),
            if (widget.serviceName != null)
              ListTile(
                title: const Text('الخدمة المطلوبة'),
                subtitle: Text(widget.serviceName!),
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                  child: Icon(Icons.home_repair_service, color: AppTheme.primaryColor),
                ),
              ),
            if (widget.orderId != null)
              ListTile(
                title: const Text('رقم الطلب'),
                subtitle: Text(widget.orderId!),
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