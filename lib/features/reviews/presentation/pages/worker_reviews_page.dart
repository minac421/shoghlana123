import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/models/review_model.dart';
import '../cubit/review_cubit.dart';
import '../widgets/review_item_widget.dart';

class WorkerReviewsPage extends StatefulWidget {
  final String workerId;
  final String workerName;
  
  const WorkerReviewsPage({
    Key? key,
    required this.workerId,
    required this.workerName,
  }) : super(key: key);

  @override
  State<WorkerReviewsPage> createState() => _WorkerReviewsPageState();
}

class _WorkerReviewsPageState extends State<WorkerReviewsPage> {
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 0;
  final int _pageSize = 10;
  bool _hasMoreReviews = true;
  
  @override
  void initState() {
    super.initState();
    _loadInitialReviews();
    _setupScrollListener();
  }
  
  void _loadInitialReviews() {
    context.read<ReviewCubit>().getWorkerReviews(
      widget.workerId,
      limit: _pageSize,
      offset: 0,
    );
  }
  
  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent * 0.8 &&
          _hasMoreReviews) {
        _loadMoreReviews();
      }
    });
  }
  
  void _loadMoreReviews() {
    if (context.read<ReviewCubit>().state is! ReviewLoading) {
      _currentPage++;
      context.read<ReviewCubit>().getWorkerReviews(
        widget.workerId,
        limit: _pageSize,
        offset: _currentPage * _pageSize,
      );
    }
  }
  
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('تقييمات ${widget.workerName}'),
        centerTitle: true,
      ),
      body: BlocConsumer<ReviewCubit, ReviewState>(
        listener: (context, state) {
          if (state is ReviewsLoaded) {
            if (state.reviews.length < _pageSize) {
              _hasMoreReviews = false;
            }
          } else if (state is ReviewError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is ReviewInitial) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ReviewLoading && _currentPage == 0) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ReviewsLoaded) {
            if (state.reviews.isEmpty) {
              return _buildEmptyReviews(theme);
            }
            
            return _buildReviewsList(state.reviews);
          } else if (state is ReviewError && _currentPage == 0) {
            return Center(child: Text(state.message));
          }
          
          // حالات أخرى متعلقة بتحميل المزيد
          final previousState = context.read<ReviewCubit>().state;
          if (previousState is ReviewsLoaded) {
            return _buildReviewsList(previousState.reviews);
          }
          
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
  
  Widget _buildEmptyReviews(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.star_border_rounded,
            size: 80,
            color: theme.colorScheme.primary.withOpacity(0.6),
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد تقييمات بعد',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'سيظهر هنا تقييمات العملاء للصنايعي',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.textMedium,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildReviewsList(List<ReviewModel> reviews) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: reviews.length + (_hasMoreReviews ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == reviews.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(),
            ),
          );
        }
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: ReviewItemWidget(review: reviews[index]),
        );
      },
    );
  }
} 