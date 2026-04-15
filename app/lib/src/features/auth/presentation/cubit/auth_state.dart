import 'package:equatable/equatable.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/shared/models/app_user.dart';

enum AuthStatus { initial, loading, unauthenticated, authenticated, failure }

class AuthState extends Equatable {
  const AuthState({
    required this.status,
    required this.previewAuthEnabled,
    this.user,
    this.message,
    this.viewStatus = ViewStatus.initial,
  });

  const AuthState.initial({required bool previewAuthEnabled})
    : this(status: AuthStatus.initial, previewAuthEnabled: previewAuthEnabled);

  final AuthStatus status;
  final ViewStatus viewStatus;
  final bool previewAuthEnabled;
  final AppUser? user;
  final String? message;

  bool get isBusy => status == AuthStatus.loading;

  AuthState copyWith({
    AuthStatus? status,
    ViewStatus? viewStatus,
    bool? previewAuthEnabled,
    AppUser? user,
    String? message,
    bool clearMessage = false,
    bool clearUser = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      viewStatus: viewStatus ?? this.viewStatus,
      previewAuthEnabled: previewAuthEnabled ?? this.previewAuthEnabled,
      user: clearUser ? null : user ?? this.user,
      message: clearMessage ? null : message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [
    status,
    viewStatus,
    previewAuthEnabled,
    user,
    message,
  ];
}
