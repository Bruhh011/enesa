import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/error_mapper.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/services/push_notification_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required AuthRepository authRepository,
    PushNotificationService? pushNotifications,
  }) : _repo = authRepository,
       _pushNotifications = pushNotifications,
       super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheck);
    on<AuthLoginRequested>(_onLogin);
    on<AuthRegisterRequested>(_onRegister);
    on<AuthLogoutRequested>(_onLogout);
    on<AuthProfileUpdated>(_onProfileUpdated);
    on<AuthPhotoUpdated>(_onPhotoUpdated);
  }

  final AuthRepository _repo;
  final PushNotificationService? _pushNotifications;

  void _registerPush(UserModel user) {
    if (user.isAdmin) return;
    final push = _pushNotifications;
    if (push == null) return;
    unawaited(push.registerForUser(user.uid));
  }

  Future<void> _onCheck(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    // Durasi minimum splash agar tidak berkedip.
    final minSplash = Future<void>.delayed(const Duration(milliseconds: 1200));
    try {
      final user = await _repo.getCurrentUser();
      await minSplash;
      emit(
        user == null ? const AuthUnauthenticated() : AuthAuthenticated(user),
      );
      if (user != null) _registerPush(user);
    } catch (e) {
      await minSplash;
      emit(AuthError(ErrorMapper.message(e)));
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onLogin(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _repo.login(
        email: event.email,
        password: event.password,
      );
      emit(AuthAuthenticated(user));
      _registerPush(user);
    } catch (e) {
      emit(AuthError(ErrorMapper.message(e)));
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onRegister(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _repo.register(
        fullName: event.fullName,
        email: event.email,
        password: event.password,
      );
      emit(AuthAuthenticated(user));
      _registerPush(user);
    } catch (e) {
      emit(AuthError(ErrorMapper.message(e)));
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final current = state;
      if (current is AuthAuthenticated) {
        await _pushNotifications?.unregisterForUser(current.user.uid);
      }
      await _repo.logout();
      emit(const AuthUnauthenticated());
    } catch (e) {
      final current = state;
      emit(AuthError(ErrorMapper.message(e)));
      emit(current);
    }
  }

  void _onPhotoUpdated(AuthPhotoUpdated event, Emitter<AuthState> emit) {
    final current = state;
    if (current is! AuthAuthenticated) return;
    emit(AuthAuthenticated(current.user.copyWith(photoUrl: event.photoUrl)));
  }

  Future<void> _onProfileUpdated(
    AuthProfileUpdated event,
    Emitter<AuthState> emit,
  ) async {
    final current = state;
    if (current is! AuthAuthenticated) return;
    // Optimistik: tampilkan nama baru seketika, simpan di belakang layar.
    emit(
      AuthAuthenticated(
        current.user.copyWith(
          fullName: event.fullName.trim(),
          photoUrl: event.photoUrl,
        ),
      ),
    );
    try {
      await _repo.updateProfile(
        uid: current.user.uid,
        fullName: event.fullName,
        photoUrl: event.photoUrl,
      );
    } catch (e) {
      emit(AuthError(ErrorMapper.message(e)));
      emit(current);
    }
  }
}
