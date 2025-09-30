import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/animations/fade_slide_animation.dart';

class CustomTabBar extends StatefulWidget {
  final TabController controller;
  final List<String> tabs;
  final Function(int) onTabChange;

  const CustomTabBar({
    Key? key,
    required this.controller,
    required this.tabs,
    required this.onTabChange,
  }) : super(key: key);

  @override
  State<CustomTabBar> createState() => _CustomTabBarState();
}

class _CustomTabBarState extends State<CustomTabBar> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animationController.forward();
    
    _currentIndex = widget.controller.index;
    widget.controller.addListener(() {
      if (widget.controller.indexIsChanging) {
        setState(() {
          _currentIndex = widget.controller.index;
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
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TabBar(
            controller: widget.controller,
            onTap: (index) {
              widget.onTabChange(index);
              setState(() {
                _currentIndex = index;
              });
            },
            isScrollable: true,
            indicator: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryColor,
                  AppTheme.deepBlue,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            dividerHeight: 0,
            labelColor: Colors.white,
            unselectedLabelColor: AppTheme.textMedium,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
            unselectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
            tabs: List.generate(
              widget.tabs.length,
              (index) => _buildAnimatedTab(widget.tabs[index], index),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            splashBorderRadius: BorderRadius.circular(25),
          ),
        ),
      ),
    );
  }
  
  Widget _buildAnimatedTab(String tab, int index) {
    bool isSelected = _currentIndex == index;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      height: 35,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
      ),
      child: Tab(
        height: 35,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                _getTabIcon(tab),
                size: isSelected ? 16 : 14,
                color: isSelected ? Colors.white : null,
              ),
            ),
            const SizedBox(width: 6),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: isSelected ? 13 : 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? Colors.white : AppTheme.textMedium,
              ),
              child: Text(tab),
            ),
          ],
        ),
      ),
    );
  }
  
  IconData _getTabIcon(String tab) {
    switch (tab) {
      case 'الكل':
        return Icons.list_alt;
      case 'جاري':
        return Icons.engineering;
      case 'مكتمل':
        return Icons.check_circle_outline;
      default:
        return Icons.article;
    }
  }
} 