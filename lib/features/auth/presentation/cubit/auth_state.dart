import 'package:equatable/equatable.dart';

import '../../domain/entities/auth_user.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthState extends Equatable {
  final AuthStatus status;
  final AuthUser? user;
  final String? errorMessage;
  final bool isLoading;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
    this.isLoading = false,
  });

  const AuthState.initial()
      : status = AuthStatus.initial,
        user = null,
        errorMessage = null,
        isLoading = false;

  const AuthState.authenticated(AuthUser user)
      : status = AuthStatus.authenticated,
        user = user,
        errorMessage = null,
        isLoading = false;

  const AuthState.unauthenticated()
      : status = AuthStatus.unauthenticated,
        user = null,
        errorMessage = null,
        isLoading = false;

  AuthState.error(String message)
      : status = AuthStatus.error,
        user = null,
        errorMessage = message,
        isLoading = false;

  @override
  List<Object?> get props => [status, user, errorMessage, isLoading];

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isUnauthenticated => status == AuthStatus.unauthenticated;

  AuthState copyWith({
    AuthStatus? status,
    AuthUser? user,
    String? errorMessage,
    bool? isLoading,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// إضافة حالات مُختصرة لسهولة الاستخدام
class AuthError extends AuthState {
  final String message;

  AuthError(this.message)
      : super(
          status: AuthStatus.error,
          errorMessage: message,
        );

  @override
  List<Object?> get props => [status, message];
}

class Authenticated extends AuthState {
  Authenticated(AuthUser user)
      : super(
          status: AuthStatus.authenticated,
          user: user,
        );

  @override
  List<Object?> get props => [status, user];
}
