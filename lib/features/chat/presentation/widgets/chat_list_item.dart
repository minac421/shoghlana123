import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/models/chat_model.dart';

class ChatListItem extends StatefulWidget {
  final ChatModel chat;
  final bool isSelected;
  final VoidCallback onTap;

  const ChatListItem({
    Key? key,
    required this.chat,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  State<ChatListItem> createState() => _ChatListItemState();
}

class _ChatListItemState extends State<ChatListItem> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => _onHoverChanged(true),
      onExit: (_) => _onHoverChanged(false),
      child: GestureDetector(
        onTapDown: (_) => _onTapDown(),
        onTapUp: (_) => _onTapUp(),
        onTapCancel: () => _onTapCancel(),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: widget.isSelected 
                      ? AppTheme.primaryColor.withOpacity(0.08) 
                      : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: _isPressed 
                          ? AppTheme.primaryColor.withOpacity(0.1)
                          : Colors.black.withOpacity(0.03),
                      blurRadius: _isPressed ? 5 : 8,
                      offset: _isPressed ? const Offset(0, 2) : const Offset(0, 3),
                      spreadRadius: _isPressed ? 0 : 1,
                    ),
                  ],
                  border: _isPressed || widget.isSelected
                      ? Border.all(color: AppTheme.primaryColor.withOpacity(0.2), width: 1.5)
                      : null,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onTap,
                    borderRadius: BorderRadius.circular(16),
                    splashColor: AppTheme.primaryColor.withOpacity(0.1),
                    highlightColor: AppTheme.primaryColor.withOpacity(0.05),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          // صورة المستخدم
                          _buildUserAvatar(),
                          const SizedBox(width: 12),
                          // معلومات المحادثة
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      widget.chat.otherUserName,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: AppTheme.textDark,
                                      ),
                                    ),
                                    _buildTimeLabel(),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Icon(
                                            _getMessageIcon(),
                                            size: 14,
                                            color: widget.chat.hasUnreadMessages 
                                                ? AppTheme.primaryColor 
                                                : AppTheme.textLight,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              widget.chat.lastMessage ?? 'بدء محادثة جديدة',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: widget.chat.hasUnreadMessages 
                                                    ? AppTheme.textDark 
                                                    : AppTheme.textMedium,
                                                fontSize: 14,
                                                fontWeight: widget.chat.hasUnreadMessages 
                                                    ? FontWeight.w500 
                                                    : FontWeight.normal,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (widget.chat.hasUnreadMessages)
                                      _buildUnreadBadge(),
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
              ),
            );
          },
        ),
      ),
    );
  }
  
  Widget _buildUserAvatar() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 3),
            spreadRadius: 1,
          ),
        ],
      ),
      child: CircleAvatar(
        radius: 24,
        backgroundColor: widget.chat.hasUnreadMessages
            ? AppTheme.primaryColor
            : AppTheme.primaryColor.withOpacity(0.1),
        child: Text(
          widget.chat.otherUserName.isNotEmpty ? widget.chat.otherUserName[0] : '?',
          style: TextStyle(
            color: widget.chat.hasUnreadMessages
                ? Colors.white
                : AppTheme.primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
  
  Widget _buildTimeLabel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: widget.chat.hasUnreadMessages
            ? AppTheme.primaryColor.withOpacity(0.1)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        DateFormat('HH:mm').format(widget.chat.lastMessageTime),
        style: TextStyle(
          color: widget.chat.hasUnreadMessages
              ? AppTheme.primaryColor
              : AppTheme.textLight,
          fontSize: 12,
          fontWeight: widget.chat.hasUnreadMessages
              ? FontWeight.bold
              : FontWeight.normal,
        ),
      ),
    );
  }
  
  Widget _buildUnreadBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor,
            AppTheme.deepBlue,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        widget.chat.unreadCount.toString(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
  
  IconData _getMessageIcon() {
    if (widget.chat.lastMessage == null) {
      return Icons.chat_bubble_outline;
    }
    
    // يمكن تحديد نوع الرسالة الأخيرة هنا (نص، صورة، موقع)
    // وإرجاع الأيقونة المناسبة
    return Icons.chat;
  }
  
  void _onHoverChanged(bool isHovered) {
    if (isHovered && !_isPressed) {
      _controller.forward();
    } else if (!_isPressed) {
      _controller.reverse();
    }
  }

  void _onTapDown() {
    setState(() {
      _isPressed = true;
    });
    _controller.forward();
  }

  void _onTapUp() {
    setState(() {
      _isPressed = false;
    });
    _controller.reverse();
  }

  void _onTapCancel() {
    setState(() {
      _isPressed = false;
    });
    _controller.reverse();
  }
} 