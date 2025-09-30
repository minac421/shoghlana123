import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/models/chat_message_model.dart';
import 'chat_location_map_widget.dart';

class ChatMessageItem extends StatefulWidget {
  final ChatMessageModel message;
  final bool isCurrentUser;
  final VoidCallback? onLongPress;
  
  const ChatMessageItem({
    Key? key,
    required this.message,
    required this.isCurrentUser,
    this.onLongPress,
  }) : super(key: key);

  @override
  State<ChatMessageItem> createState() => _ChatMessageItemState();
}

class _ChatMessageItemState extends State<ChatMessageItem> with SingleTickerProviderStateMixin {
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
    return GestureDetector(
      onTapDown: (_) => _onTapDown(),
      onTapUp: (_) => _onTapUp(),
      onTapCancel: () => _onTapCancel(),
      onLongPress: widget.onLongPress,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Align(
              alignment: widget.isCurrentUser ? Alignment.centerLeft : Alignment.centerRight,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.75,
                ),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: widget.isCurrentUser
                        ? LinearGradient(
                            colors: [
                              AppTheme.primaryColor.withOpacity(0.1),
                              AppTheme.primaryColor.withOpacity(0.2),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : null,
                    color: widget.isCurrentUser 
                        ? null 
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: widget.isCurrentUser 
                          ? const Radius.circular(4) 
                          : const Radius.circular(16),
                      bottomRight: widget.isCurrentUser 
                          ? const Radius.circular(16) 
                          : const Radius.circular(4),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _isPressed 
                            ? AppTheme.primaryColor.withOpacity(0.1)
                            : Colors.black.withOpacity(0.03),
                        blurRadius: _isPressed ? 2 : 3,
                        offset: _isPressed ? const Offset(0, 1) : const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: widget.isCurrentUser 
                          ? const Radius.circular(4) 
                          : const Radius.circular(16),
                      bottomRight: widget.isCurrentUser 
                          ? const Radius.circular(16) 
                          : const Radius.circular(4),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onLongPress: widget.onLongPress,
                        splashColor: widget.isCurrentUser 
                            ? AppTheme.primaryColor.withOpacity(0.1) 
                            : Colors.grey.withOpacity(0.1),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // محتوى الرسالة
                              _buildMessageContent(),
                              
                              // وقت الرسالة
                              const SizedBox(height: 4),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    DateFormat('HH:mm').format(widget.message.timestamp),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: widget.isCurrentUser 
                                          ? AppTheme.textLight 
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  if (widget.isCurrentUser)
                                    Icon(
                                      widget.message.isRead 
                                          ? Icons.done_all 
                                          : Icons.done,
                                      size: 14,
                                      color: widget.message.isRead 
                                          ? AppTheme.primaryColor 
                                          : AppTheme.textLight,
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMessageContent() {
    if (widget.message.isTextMessage) {
      return Text(
        widget.message.content,
        style: TextStyle(
          color: widget.isCurrentUser
              ? AppTheme.textDark
              : Colors.black87,
          fontSize: 15,
        ),
      );
    } else if (widget.message.isImageMessage) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                Image.network(
                  widget.message.imageUrl!,
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: 200,
                      height: 200,
                      color: Colors.grey.shade200,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 200,
                      height: 200,
                      color: Colors.grey.shade200,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: AppTheme.errorColor,
                            size: 40,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'خطأ في تحميل الصورة',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.photo,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (widget.message.content.isNotEmpty && widget.message.content != widget.message.imageUrl)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                widget.message.content,
                style: TextStyle(
                  color: widget.isCurrentUser
                      ? AppTheme.textDark
                      : Colors.black87,
                  fontSize: 14,
                ),
              ),
            ),
        ],
      );
    } else if (widget.message.isLocationMessage) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                ChatLocationMapWidget(
                  latitude: widget.message.latitude!,
                  longitude: widget.message.longitude!,
                  width: 200,
                  height: 150,
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on,
                  color: AppTheme.primaryColor,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    widget.message.content.isNotEmpty
                        ? widget.message.content
                        : 'الموقع المشارك',
                    style: TextStyle(
                      color: widget.isCurrentUser
                          ? AppTheme.textDark
                          : Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }
    
    return const SizedBox.shrink();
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