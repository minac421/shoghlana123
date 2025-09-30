import 'package:flutter/material.dart';
import '../../domain/models/review_model.dart';
import '../../../../core/theme/app_theme.dart';

class ReviewItemWidget extends StatelessWidget {
  final ReviewModel review;
  
  const ReviewItemWidget({
    Key? key,
    required this.review,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(theme),
            const SizedBox(height: 12),
            _buildRating(),
            const SizedBox(height: 8),
            _buildComment(theme),
            if (review.images.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildImagesPreview(context),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildHeader(ThemeData theme) {
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundImage: review.clientImageUrl != null 
              ? NetworkImage(review.clientImageUrl!) 
              : null,
          child: review.clientImageUrl == null 
              ? Text(review.clientName[0].toUpperCase())
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                review.clientName,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                review.timeAgo,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        if (review.serviceType != null)
          Chip(
            label: Text(
              review.serviceType!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onPrimary,
              ),
            ),
            backgroundColor: theme.colorScheme.primary.withOpacity(0.8),
            padding: EdgeInsets.zero,
          ),
      ],
    );
  }
  
  Widget _buildRating() {
    return Row(
      children: List.generate(5, (index) {
        final isFilledStar = index < review.rating.floor();
        final isHalfStar = !isFilledStar && (index < review.rating);
        
        return Icon(
          isFilledStar
              ? Icons.star
              : (isHalfStar ? Icons.star_half : Icons.star_border),
          color: Colors.amber,
          size: 20,
        );
      }),
    );
  }
  
  Widget _buildComment(ThemeData theme) {
    return Text(
      review.comment,
      style: theme.textTheme.bodyMedium,
    );
  }
  
  Widget _buildImagesPreview(BuildContext context) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: review.images.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: GestureDetector(
                onTap: () => _showImageFullScreen(context, review.images[index]),
                child: Image.network(
                  review.images[index],
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, error, _) => Container(
                    width: 100,
                    height: 100,
                    color: AppTheme.dividerColor,
                    child: const Icon(Icons.error, color: AppTheme.cardColor, size: 48),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
  
  void _showImageFullScreen(BuildContext context, String imageUrl) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: IconThemeData(color: AppTheme.cardColor),
          ),
          backgroundColor: Colors.black,
          body: Center(
            child: InteractiveViewer(
              panEnabled: true,
              boundaryMargin: const EdgeInsets.all(20),
              minScale: 0.5,
              maxScale: 4,
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (ctx, error, _) => const Center(
                  child: Icon(Icons.error, color: AppTheme.cardColor, size: 48),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
} 