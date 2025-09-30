import 'package:flutter/material.dart';
import 'dart:io';
import '../../../../core/theme/app_theme.dart';

class OrderImageViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const OrderImageViewer({
    Key? key,
    required this.images,
    this.initialIndex = 0,
  }) : super(key: key);

  @override
  State<OrderImageViewer> createState() => _OrderImageViewerState();
}

class _OrderImageViewerState extends State<OrderImageViewer> {
  late int _currentIndex;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.images.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final image = widget.images[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: InteractiveViewer(
                      minScale: 0.5,
                      maxScale: 3.0,
                      child: Center(
                        child: _buildImage(image),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (widget.images.length > 1) _buildIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${_currentIndex + 1}/${widget.images.length}',
            style: const TextStyle(color: AppTheme.cardColor, fontSize: 16),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: AppTheme.cardColor),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildImage(String image) {
    if (image.startsWith('http')) {
      return Image.network(
        image,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.broken_image,
                color: AppTheme.cardColor.withOpacity(0.6),
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                'تعذر تحميل الصورة',
                style: TextStyle(color: AppTheme.cardColor),
              ),
            ],
          );
        },
      );
    } else {
      return Image.file(
        File(image),
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.broken_image,
                color: AppTheme.cardColor.withOpacity(0.6),
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                'تعذر عرض الصورة',
                style: TextStyle(color: AppTheme.cardColor),
              ),
            ],
          );
        },
      );
    }
  }

  Widget _buildIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          widget.images.length,
          (index) => Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: index == _currentIndex
                  ? AppTheme.primaryColor
                  : AppTheme.cardColor.withOpacity(0.4),
            ),
          ),
        ),
      ),
    );
  }
} 