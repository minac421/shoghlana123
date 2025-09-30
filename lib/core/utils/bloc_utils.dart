import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../errors/exceptions.dart';
import 'api_error_handler.dart';

/// وظائف مساعدة للتعامل مع أخطاء API في BLoC وCubit
abstract class BlocErrorHandler {
  /// عملية آمنة لتنفيذ وظيفة قد تُثير استثناءات (مع الاستمرار في العمل)
  static Future<T?> safeCall<T>({
    required Future<T> Function() call,
    required Function(dynamic error) onError,
    bool captureStackTrace = false,
  }) async {
    try {
      return await call();
    } catch (e, stackTrace) {
      if (captureStackTrace) {
        print('==== حدث خطأ ====');
        print(e);
        print('==== نهاية الخطأ ====');
        print(stackTrace);
      }
      
      onError(e);
      return null;
    }
  }
  
  /// عرض رسالة خطأ في Snackbar
  static void showError(BuildContext context, dynamic error) {
    ApiErrorHandler.showErrorSnackBar(context, error);
  }
}

/// امتداد لـ BuildContext للتعامل مع أخطاء الـ API
extension ApiErrorHandlingContext on BuildContext {
  /// عرض رسالة خطأ في Snackbar
  void showApiError(dynamic error) {
    ApiErrorHandler.showErrorSnackBar(this, error);
  }
  
  /// عرض رسالة خطأ في Dialog
  Future<void> showApiErrorDialog(dynamic error) async {
    return ApiErrorHandler.showErrorDialog(this, error);
  }
  
  /// معالجة خطأ في واجهة المستخدم
  void handleApiError(
    dynamic error, {
    bool useDialog = false,
    VoidCallback? onUnauthorized,
  }) {
    // التحقق من انتهاء الجلسة
    if (error is UnauthorizedException && onUnauthorized != null) {
      onUnauthorized();
    }
    
    // عرض رسالة الخطأ
    useDialog
        ? ApiErrorHandler.showErrorDialog(this, error)
        : ApiErrorHandler.showErrorSnackBar(this, error);
  }
}

/// امتداد للكيوبيت والبلوك للتعامل مع تنفيذ مهام قد تسبب أخطاء
extension SafeEmissionCubit<State> on Cubit<State> {
  /// تنفيذ وظيفة قد تُثير استثناءات بطريقة آمنة
  Future<T?> executeSafe<T>({
    required State loadingState,
    required Future<T> Function() task,
    required Function(T result) onSuccess,
    required Function(dynamic error) onError,
    bool emitLoading = true,
  }) async {
    try {
      if (emitLoading) {
        emit(loadingState);
      }
      
      final result = await task();
      onSuccess(result);
      return result;
    } catch (error) {
      onError(error);
      return null;
    }
  }
}

/// مستمع للبلوك مع معالجة الأخطاء
class ApiErrorBlocListener<B extends BlocBase<S>, S> extends BlocListener<B, S> {
  ApiErrorBlocListener({
    super.key,
    required BlocWidgetListener<S> listener,
    required S errorState,
    required BuildContext Function() contextProvider,
    BlocListenerCondition<S>? listenWhen,
    required Widget child,
    bool useDialog = false,
    VoidCallback? onUnauthorized,
  }) : super(
          listener: (context, state) {
            if (state == errorState) {
              contextProvider().handleApiError(
                errorState,
                useDialog: useDialog,
                onUnauthorized: onUnauthorized,
              );
            }
            
            listener(context, state);
          },
          listenWhen: listenWhen,
          child: child,
        );
} 