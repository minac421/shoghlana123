import 'package:flutter/material.dart';
import '../config/performance_config.dart';

/// ListView محسن للهواتف الضعيفة
class OptimizedListView extends StatelessWidget {
  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry? padding;
  final bool shrinkWrap;

  const OptimizedListView.builder({
    Key? key,
    required this.itemCount,
    required this.itemBuilder,
    this.physics,
    this.padding,
    this.shrinkWrap = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // للهواتف الضعيفة، نستخدم إعدادات محسنة
    if (PerformanceConfig.isLowEndDevice()) {
      return ListView.builder(
        itemCount: itemCount,
        itemBuilder: itemBuilder,
        physics: physics ?? const ClampingScrollPhysics(), // أخف من BouncingScrollPhysics
        padding: padding,
        shrinkWrap: shrinkWrap,
        cacheExtent: 100, // تقليل cache للذاكرة
        addAutomaticKeepAlives: false, // توفير ذاكرة
        addRepaintBoundaries: false, // تقليل repaint
      );
    }

    // للأجهزة القوية
    return ListView.builder(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      physics: physics ?? const BouncingScrollPhysics(),
      padding: padding,
      shrinkWrap: shrinkWrap,
    );
  }
}

/// Container محسن بظلال مبسطة
class OptimizedContainer extends StatelessWidget {
  final Widget? child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Decoration? decoration;
  final double? width;
  final double? height;
  final bool enableShadow;

  const OptimizedContainer({
    Key? key,
    this.child,
    this.padding,
    this.margin,
    this.color,
    this.decoration,
    this.width,
    this.height,
    this.enableShadow = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // للهواتف الضعيفة، نقلل الظلال والتأثيرات
    if (PerformanceConfig.isLowEndDevice()) {
      return Container(
        width: width,
        height: height,
        padding: padding,
        margin: margin,
        decoration: decoration ?? 
          (color != null ? BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            // ظل مبسط فقط
            boxShadow: enableShadow ? [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ] : null,
          ) : null),
        child: child,
      );
    }

    // للأجهزة القوية - ظلال كاملة
    return Container(
      width: width,
      height: height,
      padding: padding,
      margin: margin,
      decoration: decoration ?? 
        (color != null ? BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: enableShadow ? [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ] : null,
        ) : null),
      child: child,
    );
  }
}

/// AnimatedContainer محسن
class OptimizedAnimatedContainer extends StatelessWidget {
  final Widget? child;
  final Duration? duration;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final double? width;
  final double? height;
  final Curve curve;

  const OptimizedAnimatedContainer({
    Key? key,
    this.child,
    this.duration,
    this.padding,
    this.color,
    this.width,
    this.height,
    this.curve = Curves.easeInOut,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final animationDuration = duration ?? PerformanceConfig.getAnimationDuration();
    
    // للهواتف الضعيفة، نقلل مدة الأنيميشن
    return AnimatedContainer(
      duration: animationDuration,
      curve: curve,
      width: width,
      height: height,
      padding: padding,
      decoration: color != null ? BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ) : null,
      child: child,
    );
  }
}

/// CircularProgressIndicator محسن
class OptimizedProgressIndicator extends StatelessWidget {
  final Color? color;
  final double strokeWidth;
  final double? size;

  const OptimizedProgressIndicator({
    Key? key,
    this.color,
    this.strokeWidth = 2.0,
    this.size,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget indicator = CircularProgressIndicator(
      color: color,
      strokeWidth: strokeWidth,
    );

    if (size != null) {
      indicator = SizedBox(
        width: size,
        height: size,
        child: indicator,
      );
    }

    return indicator;
  }
}

/// Card محسن للهواتف الضعيفة
class OptimizedCard extends StatelessWidget {
  final Widget? child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final double elevation;

  const OptimizedCard({
    Key? key,
    this.child,
    this.margin,
    this.padding,
    this.color,
    this.elevation = 2.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // للهواتف الضعيفة، نقلل elevation
    final cardElevation = PerformanceConfig.isLowEndDevice() ? 
      (elevation / 2).clamp(0.0, 2.0) : elevation;

    return Card(
      margin: margin,
      color: color,
      elevation: cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          PerformanceConfig.isLowEndDevice() ? 8 : 12
        ),
      ),
      child: padding != null ? Padding(
        padding: padding!,
        child: child,
      ) : child,
    );
  }
}

/// Image محسن مع lazy loading
class OptimizedNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const OptimizedNetworkImage({
    Key? key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        
        return placeholder ?? Container(
          width: width,
          height: height,
          color: Colors.grey.shade200,
          child: const Center(
            child: OptimizedProgressIndicator(size: 20),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return errorWidget ?? Container(
          width: width,
          height: height,
          color: Colors.grey.shade100,
          child: Icon(
            Icons.image_not_supported_outlined,
            color: Colors.grey.shade400,
            size: (width ?? 50) * 0.3,
          ),
        );
      },
      // للهواتف الضعيفة، نقلل جودة الصور
      cacheWidth: PerformanceConfig.isLowEndDevice() ? 
        (width?.toInt() ?? 200) : null,
      cacheHeight: PerformanceConfig.isLowEndDevice() ? 
        (height?.toInt() ?? 200) : null,
    );
  }
} 