import 'package:flutter/material.dart';
import '../models/worker_boost_model.dart';
import '../services/worker_boost_service.dart';

class WorkerBoostCard extends StatefulWidget {
  final WorkerBoostModel boost;
  final String workerId;
  final VoidCallback? onBoostActivated;
  final bool isCompact;

  const WorkerBoostCard({
    Key? key,
    required this.boost,
    required this.workerId,
    this.onBoostActivated,
    this.isCompact = false,
  }) : super(key: key);

  @override
  State<WorkerBoostCard> createState() => _WorkerBoostCardState();
}

class _WorkerBoostCardState extends State<WorkerBoostCard> {
  bool _isWatchingAd = false;

  @override
  Widget build(BuildContext context) {
    if (widget.isCompact) {
      return _buildCompactCard();
    }
    return _buildFullCard();
  }

  Widget _buildCompactCard() {
    return Container(
      margin: const EdgeInsets.all(8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.boost.iconName,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.boost.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      widget.boost.isActive 
                          ? 'نشط الآن'
                          : '${widget.boost.adsWatched}/${widget.boost.requiredAds} إعلانات',
                      style: TextStyle(
                        fontSize: 12,
                        color: widget.boost.isActive 
                            ? Colors.green 
                            : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.boost.isActive)
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFullCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.boost.iconName,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.boost.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.boost.description,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  widget.boost.benefits,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (widget.boost.isActive)
                _buildActiveStatus()
              else
                _buildWatchAdButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveStatus() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.check_circle,
            color: Colors.green,
            size: 24,
          ),
          SizedBox(width: 12),
          Text(
            'التعزيز نشط الآن!',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWatchAdButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isWatchingAd ? null : _watchAd,
        icon: _isWatchingAd 
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.play_circle_filled),
        label: Text(
          _isWatchingAd
              ? 'جارٍ عرض الإعلان...'
              : 'شاهد إعلان (${widget.boost.requiredAds - widget.boost.adsWatched} متبقي)',
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Future<void> _watchAd() async {
    setState(() {
      _isWatchingAd = true;
    });

    await Future.delayed(const Duration(seconds: 3));
    
    try {
      final success = await WorkerBoostService.instance.watchAdForBoost(
        boostId: widget.boost.id,
        workerId: widget.workerId,
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تمت مشاهدة الإعلان بنجاح!'),
            backgroundColor: Colors.green,
          ),
        );
        widget.onBoostActivated?.call();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('فشل في عرض الإعلان'),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() {
      _isWatchingAd = false;
    });
  }
}
