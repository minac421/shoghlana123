import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/worker_cubit.dart';
import '../cubit/worker_state.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../domain/models/worker_time_tracking_model.dart';
import 'dart:async';

class WorkerTimeTrackingPage extends StatefulWidget {
  final String orderId;
  final String workerId;

  const WorkerTimeTrackingPage({
    Key? key,
    required this.orderId,
    required this.workerId,
  }) : super(key: key);

  @override
  State<WorkerTimeTrackingPage> createState() => _WorkerTimeTrackingPageState();
}

class _WorkerTimeTrackingPageState extends State<WorkerTimeTrackingPage> {
  // متغيرات لتتبع الوقت
  Timer? _timer;
  Duration _elapsedTime = Duration.zero;
  bool _isTimerRunning = false;
  bool _isOnBreak = false;
  
  // التحكم في إدخال سبب الاستراحة
  final TextEditingController _breakReasonController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    // جلب سجلات الوقت للطلب عند بدء الصفحة
    context.read<WorkerCubit>().getOrderTimeTrackings(widget.orderId);
  }
  
  @override
  void dispose() {
    _stopTimer();
    _breakReasonController.dispose();
    _noteController.dispose();
    super.dispose();
  }
  
  // بدء المؤقت
  void _startTimer() {
    if (!_isTimerRunning) {
      setState(() {
        _isTimerRunning = true;
        _elapsedTime = Duration.zero;
      });
      
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _elapsedTime += const Duration(seconds: 1);
        });
      });
      
      // بدء تسجيل الوقت في Cubit
      context.read<WorkerCubit>().startTimeTracking(widget.orderId, widget.workerId);
    }
  }
  
  // إيقاف المؤقت
  void _stopTimer() {
    if (_timer != null && _timer!.isActive) {
      _timer!.cancel();
    }
    
    setState(() {
      _isTimerRunning = false;
      _isOnBreak = false;
    });
  }
  
  // إيقاف مؤقت (استراحة)
  void _pauseTimer() {
    if (_isTimerRunning && !_isOnBreak) {
      _showBreakReasonDialog();
    }
  }
  
  // استئناف بعد الاستراحة
  void _resumeTimer() {
    if (_isOnBreak) {
      setState(() {
        _isOnBreak = false;
      });
      
      // استئناف تسجيل الوقت في Cubit
      context.read<WorkerCubit>().resumeTimeTracking();
    }
  }
  
  // إظهار مربع إدخال سبب الاستراحة
  Future<void> _showBreakReasonDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('سبب الاستراحة'),
          content: TextField(
            controller: _breakReasonController,
            decoration: const InputDecoration(
              hintText: 'ادخل سبب الاستراحة (اختياري)',
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('إلغاء'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _breakReasonController.clear();
              },
            ),
            TextButton(
              child: const Text('بدء الاستراحة'),
              onPressed: () {
                setState(() {
                  _isOnBreak = true;
                });
                
                // إضافة استراحة في Cubit
                context.read<WorkerCubit>().pauseTimeTracking(
                  reason: _breakReasonController.text.isEmpty 
                    ? null 
                    : _breakReasonController.text,
                );
                
                Navigator.of(dialogContext).pop();
                _breakReasonController.clear();
              },
            ),
          ],
        );
      },
    );
  }
  
  // إظهار مربع إدخال ملاحظة عند الانتهاء
  Future<void> _showCompleteDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('إنهاء تسجيل الوقت'),
          content: TextField(
            controller: _noteController,
            decoration: const InputDecoration(
              hintText: 'ادخل ملاحظة (اختياري)',
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('إلغاء'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _noteController.clear();
              },
            ),
            TextButton(
              child: const Text('إنهاء العمل'),
              onPressed: () {
                _stopTimer();
                
                // إيقاف تسجيل الوقت في Cubit
                context.read<WorkerCubit>().stopTimeTracking(
                  note: _noteController.text.isEmpty ? null : _noteController.text,
                );
                
                Navigator.of(dialogContext).pop();
                _noteController.clear();
                
                // إعادة تحميل سجلات الوقت
                context.read<WorkerCubit>().getOrderTimeTrackings(widget.orderId);
              },
            ),
          ],
        );
      },
    );
  }
  
  // تنسيق الوقت المنقضي
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تسجيل ساعات العمل'),
        centerTitle: true,
      ),
      body: BlocConsumer<WorkerCubit, WorkerState>(
        listener: (context, state) {
          if (state.status == WorkerStateStatus.timeTrackingError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage ?? 'حدث خطأ')),
            );
          }
        },
        builder: (context, state) {
          if (state.status == WorkerStateStatus.timeTrackingLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // عرض الوقت الحالي
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Text(
                          'الوقت المنقضي',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          _formatDuration(_elapsedTime),
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // زر بدء/إيقاف
                            if (!_isTimerRunning)
                              CustomButton(
                                text: 'بدء العمل',
                                onPressed: _startTimer,
                                icon: Icons.play_arrow,
                                color: AppTheme.successColor,
                              ),
                            if (_isTimerRunning && !_isOnBreak)
                              CustomButton(
                                text: 'إنهاء العمل',
                                onPressed: _showCompleteDialog,
                                icon: Icons.stop,
                                color: AppTheme.errorColor,
                              ),
                            const SizedBox(width: 16),
                            // زر استراحة
                            if (_isTimerRunning && !_isOnBreak)
                              CustomButton(
                                text: 'استراحة',
                                onPressed: _pauseTimer,
                                icon: Icons.pause,
                                color: AppTheme.warningColor,
                              ),
                            if (_isOnBreak)
                              CustomButton(
                                text: 'استئناف',
                                onPressed: _resumeTimer,
                                icon: Icons.play_arrow,
                                color: AppTheme.successColor,
                              ),
                          ],
                        ),
                        if (_isOnBreak) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.warningColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'في استراحة',
                              style: TextStyle(
                                color: AppTheme.warningColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // عنوان السجلات
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'سجل ساعات العمل',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // قائمة السجلات
                Expanded(
                  child: state.orderTimeTrackings.isEmpty
                      ? const Center(child: Text('لا توجد سجلات سابقة'))
                      : ListView.builder(
                          itemCount: state.orderTimeTrackings.length,
                          itemBuilder: (context, index) {
                            final tracking = state.orderTimeTrackings[index];
                            return _buildTimeTrackingCard(tracking);
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildTimeTrackingCard(WorkerTimeTrackingModel tracking) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.access_time, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  tracking.formattedTotalTime,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: tracking.isActive
                        ? AppTheme.successColor.withOpacity(0.2)
                        : AppTheme.textLight.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    tracking.isActive ? 'نشط' : 'منتهي',
                    style: TextStyle(
                      color: tracking.isActive ? AppTheme.successColor : AppTheme.textDark,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16, color: AppTheme.textMedium),
                const SizedBox(width: 4),
                Text(
                  'بدأ: ${_formatDateTime(tracking.startTime)}',
                  style: const TextStyle(fontSize: 14, color: AppTheme.textMedium),
                ),
              ],
            ),
            if (tracking.endTime != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.event, size: 16, color: AppTheme.textMedium),
                  const SizedBox(width: 4),
                  Text(
                    'انتهى: ${_formatDateTime(tracking.endTime!)}',
                    style: const TextStyle(fontSize: 14, color: AppTheme.textMedium),
                  ),
                ],
              ),
            ],
            if (tracking.notes != null && tracking.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Divider(),
              Row(
                children: [
                  const Icon(Icons.notes, size: 16, color: AppTheme.textMedium),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      tracking.notes!,
                      style: const TextStyle(fontSize: 14, color: AppTheme.textMedium),
                    ),
                  ),
                ],
              ),
            ],
            if (tracking.breaks.isNotEmpty) ...[
              const SizedBox(height: 8),
              const Divider(),
              const Text(
                'الاستراحات:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              ...tracking.breaks.map((breakItem) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    const Icon(Icons.coffee, size: 16, color: AppTheme.warningColor),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${_formatTime(breakItem.startTime)} - ${breakItem.endTime != null ? _formatTime(breakItem.endTime!) : 'مستمر'}'
                        '${breakItem.reason != null ? ' (${breakItem.reason})' : ''}',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              )),
            ],
          ],
        ),
      ),
    );
  }
  
  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${_formatTime(dateTime)}';
  }
  
  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
} 