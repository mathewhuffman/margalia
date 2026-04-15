import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:margalia_app/src/core/bloc/view_status.dart';
import 'package:margalia_app/src/features/auth/data/auth_failure.dart';
import 'package:margalia_app/src/features/auth/data/auth_repository.dart';
import 'package:margalia_app/src/features/auth/presentation/cubit/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required AuthRepository authRepository,
    required bool previewAuthEnabled,
  }) : _authRepository = authRepository,
       super(AuthState.initial(previewAuthEnabled: previewAuthEnabled));

  final AuthRepository _authRepository;

  Future<void> restoreSession() async {
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        viewStatus: ViewStatus.loading,
        clearMessage: true,
      ),
    );

    try {
      final user = await _authRepository.restoreSession();

      if (user == null) {
        emit(
          state.copyWith(
            status: AuthStatus.unauthenticated,
            viewStatus: ViewStatus.success,
            clearUser: true,
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          viewStatus: ViewStatus.success,
          user: user,
          clearMessage: true,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          viewStatus: ViewStatus.failure,
          message: 'We could not restore your session.',
          clearUser: true,
        ),
      );
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          viewStatus: ViewStatus.failure,
        ),
      );
    }
  }

  Future<void> continueWithPreview() async {
    await _authenticate(
      action: _authRepository.continueWithPreview,
      failureMessage: 'Preview mode is disabled for this build.',
    );
  }

  Future<void> signInWithGoogle() async {
    await _authenticate(
      action: _authRepository.signInWithGoogle,
      failureMessage: 'Google sign-in could not be completed.',
    );
  }

  Future<void> signInWithApple() async {
    await _authenticate(
      action: _authRepository.signInWithApple,
      failureMessage: 'Apple sign-in could not be completed.',
    );
  }

  Future<void> _authenticate({
    required Future<dynamic> Function() action,
    required String failureMessage,
  }) async {
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        viewStatus: ViewStatus.loading,
        clearMessage: true,
      ),
    );

    try {
      final user = await action();
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          viewStatus: ViewStatus.success,
          user: user,
        ),
      );
    } catch (error) {
      final message = error is AuthFailure ? error.message : failureMessage;

      emit(
        state.copyWith(
          status: AuthStatus.failure,
          viewStatus: ViewStatus.failure,
          message: message,
          clearUser: true,
        ),
      );
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          viewStatus: ViewStatus.failure,
        ),
      );
    }
  }

  Future<void> signOut() async {
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        viewStatus: ViewStatus.loading,
        clearMessage: true,
      ),
    );

    await _authRepository.signOut();

    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        viewStatus: ViewStatus.success,
        clearUser: true,
      ),
    );
  }
}
