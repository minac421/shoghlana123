import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class ChatInput extends StatefulWidget {
  final Function(String) onSendMessage;
  final VoidCallback? onAttachImage;
  final VoidCallback? onAttachLocation;
  final bool isLoading;

  const ChatInput({
    Key? key,
    required this.onSendMessage,
    this.onAttachImage,
    this.onAttachLocation,
    this.isLoading = false,
  }) : super(key: key);

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isAttachmentMenuOpen = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _toggleAttachmentMenu() {
    setState(() {
      _isAttachmentMenuOpen = !_isAttachmentMenuOpen;
      if (_isAttachmentMenuOpen) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isNotEmpty) {
      widget.onSendMessage(text);
      _controller.clear();
      // إغلاق قائمة المرفقات إذا كانت مفتوحة
      if (_isAttachmentMenuOpen) {
        _toggleAttachmentMenu();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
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
              SizeTransition(
                sizeFactor: _scaleAnimation,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(
                        color: Colors.grey.shade200,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildAttachmentButton(
                        icon: Icons.photo,
                        label: 'صورة',
                        color: AppTheme.primaryColor,
                        onTap: widget.onAttachImage,
                      ),
                      _buildAttachmentButton(
                        icon: Icons.location_on,
                        label: 'موقع',
                        color: AppTheme.successColor,
                        onTap: widget.onAttachLocation,
                      ),
                      _buildAttachmentButton(
                        icon: Icons.camera_alt,
                        label: 'كاميرا',
                        color: AppTheme.accentColor,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('سيتم تفعيل هذه الميزة قريباً')),
                          );
                        },
                      ),
                      _buildAttachmentButton(
                        icon: Icons.mic,
                        label: 'صوت',
                        color: AppTheme.warningColor,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('سيتم تفعيل هذه الميزة قريباً')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
            ),
              
            // مربع الإدخال
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  // زر المرفقات
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: _isAttachmentMenuOpen 
                          ? AppTheme.primaryColor.withOpacity(0.1)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(
                        _isAttachmentMenuOpen ? Icons.close : Icons.add,
                        color: _isAttachmentMenuOpen 
                            ? AppTheme.primaryColor
                            : AppTheme.textMedium,
                      ),
                      onPressed: _toggleAttachmentMenu,
                      splashRadius: 24,
                    ),
                  ),
                  
                  // حقل النص
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundColor,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
            Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _controller,
                                focusNode: _focusNode,
                decoration: const InputDecoration(
                  hintText: 'اكتب رسالة...',
                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                                ),
                                textInputAction: TextInputAction.send,
                                onSubmitted: (_) => _sendMessage(),
                                maxLines: 4,
                                minLines: 1,
                              ),
                            ),
                          ),
                          // زر الإيموجي
                          IconButton(
                            icon: Icon(
                              Icons.emoji_emotions_outlined,
                              color: AppTheme.textMedium,
                            ),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('سيتم تفعيل هذه الميزة قريباً')),
                              );
                            },
                            splashRadius: 20,
              ),
                        ],
            ),
                    ),
                  ),
                  
            // زر الإرسال
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: _controller.text.trim().isNotEmpty
                          ? AppTheme.primaryColor
                          : AppTheme.primaryColor.withOpacity(0.6),
                      shape: BoxShape.circle,
                      boxShadow: _controller.text.trim().isNotEmpty
                          ? [
                              BoxShadow(
                                color: AppTheme.primaryColor.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: IconButton(
              icon: widget.isLoading
                  ? const SizedBox(
                              width: 20,
                              height: 20,
                      child: CircularProgressIndicator(
                                color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                          : const Icon(
                              Icons.send,
                              color: Colors.white,
                            ),
                      onPressed: widget.isLoading ? null : _sendMessage,
                      splashRadius: 24,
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
  
  Widget _buildAttachmentButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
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
                fontSize: 12,
                color: AppTheme.textMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
} 