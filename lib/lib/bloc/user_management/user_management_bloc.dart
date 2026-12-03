import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/error_mapper.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/admin_repository.dart';
import 'user_management_event.dart';
import 'user_management_state.dart';

/// Kelola pengguna oleh admin: daftar realtime, buat akun, ubah peran,
/// nonaktifkan / aktifkan. Admin tidak boleh mengubah akunnya sendiri.
class UserManagementBloc
    extends Bloc<UserManagementEvent, UserManagementState> {
  UserManagementBloc({required AdminRepository adminRepository})
      : _repo = adminRepository,
        super(const UserManagementInitial()) {
    on<UsersFetchRequested>(_onFetch);
    on<UsersStreamUpdated>(_onUpdated);
    on<UsersStreamFailed>((e, emit) => emit(UserManagementError(e.message)));
    on<UsersSearchChanged>(_onSearch);
    on<UsersFilterChanged>(_onFilter);
    on<UserCreateRequested>(_onCreate);
    on<UserRoleChangeRequested>(_onRole);
    on<UserDisabledToggled>(_onToggle);
  }

  final AdminRepository _repo;
  StreamSubscription<List<UserModel>>? _subscription;

  Future<void> _onFetch(
      UsersFetchRequested e, Emitter<UserManagementState> emit) async {
    emit(const UserManagementLoading());
    await _subscription?.cancel();
    _subscription = _repo.watchUsers().listen(
          (users) => add(UsersStreamUpdated(users)),
          onError: (Object err) =>
              add(UsersStreamFailed(ErrorMapper.message(err))),
        );
  }

  void _onUpdated(UsersStreamUpdated e, Emitter<UserManagementState> emit) {
    final current = state;
    emit(current is UserManagementLoaded
        ? current.copyWith(users: e.users)
        : UserManagementLoaded(users: e.users));
  }

  void _onSearch(UsersSearchChanged e, Emitter<UserManagementState> emit) {
    final current = state;
    if (current is UserManagementLoaded) emit(current.copyWith(query: e.query));
  }

  void _onFilter(UsersFilterChanged e, Emitter<UserManagementState> emit) {
    final current = state;
    if (current is UserManagementLoaded) emit(current.copyWith(filter: e.filter));
  }

  Future<void> _onCreate(
      UserCreateRequested e, Emitter<UserManagementState> emit) async {
    _setBusy(true, emit);
    try {
      await _repo.createUser(
        fullName: e.fullName,
        email: e.email,
        password: e.password,
        role: e.role,
      );
      _setBusy(false, emit);
      _notify(
          UserManagementSuccess('Akun ${e.email.trim()} berhasil dibuat.'), emit);
    } catch (err, stack) {
      debugPrint('[Users] gagal membuat akun: $err\n$stack');
      _setBusy(false, emit);
      _notify(UserManagementError(ErrorMapper.message(err)), emit);
    }
  }

  Future<void> _onRole(
      UserRoleChangeRequested e, Emitter<UserManagementState> emit) async {
    if (e.uid == e.actorUid) {
      _notify(
          const UserManagementError(
              'Anda tidak dapat mengubah peran akun Anda sendiri.'),
          emit);
      return;
    }
    _setBusy(true, emit);
    try {
      await _repo.setUserRole(e.uid, e.role);
      _setBusy(false, emit);
      _notify(const UserManagementSuccess('Peran pengguna diperbarui.'), emit);
    } catch (err) {
      _setBusy(false, emit);
      _notify(UserManagementError(ErrorMapper.message(err)), emit);
    }
  }

  Future<void> _onToggle(
      UserDisabledToggled e, Emitter<UserManagementState> emit) async {
    if (e.user.uid == e.actorUid) {
      _notify(
          const UserManagementError(
              'Anda tidak dapat menonaktifkan akun Anda sendiri.'),
          emit);
      return;
    }
    _setBusy(true, emit);
    try {
      await _repo.setUserDisabled(e.user.uid, e.disabled);
      _setBusy(false, emit);
      _notify(
          UserManagementSuccess(e.disabled
              ? '${e.user.fullName} dinonaktifkan dan tidak bisa login lagi.'
              : '${e.user.fullName} diaktifkan kembali.'),
          emit);
    } catch (err) {
      _setBusy(false, emit);
      _notify(UserManagementError(ErrorMapper.message(err)), emit);
    }
  }

  void _setBusy(bool busy, Emitter<UserManagementState> emit) {
    final s = state;
    if (s is UserManagementLoaded) emit(s.copyWith(busy: busy));
  }

  /// Notifikasi sekali pakai lalu pulihkan daftar TERBARU (state dibaca saat
  /// ini, bukan sebelum `await`, agar update stream tidak tertimpa).
  void _notify(UserManagementState message, Emitter<UserManagementState> emit) {
    final loaded = state;
    emit(message);
    if (loaded is UserManagementLoaded) emit(loaded);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
