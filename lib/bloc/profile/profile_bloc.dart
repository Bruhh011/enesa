import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/app_exception.dart';
import '../../core/utils/error_mapper.dart';
import '../../core/utils/poster_validator.dart';
import '../../data/repositories/auth_repository.dart';
import 'profile_event.dart';
import 'profile_state.dart';

/// Operasi akun yang butuh proses lama: ganti foto profil & ubah password.
/// `droppable`: permintaan baru diabaikan selama satu operasi masih berjalan.
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({required AuthRepository authRepository})
      : _repo = authRepository,
        super(const ProfileInitial()) {
    on<ProfilePhotoSelected>(_onPhoto, transformer: droppable());
    on<ProfilePasswordChangeRequested>(_onPassword, transformer: droppable());
  }

  final AuthRepository _repo;

  Future<void> _onPhoto(
      ProfilePhotoSelected e, Emitter<ProfileState> emit) async {
    emit(const ProfileBusy('Mengunggah foto profil...'));
    try {
      final problem = PosterValidator.validate(e.bytes);
      if (problem != null) throw AppException(problem);
      final url = await _repo.updateProfilePhoto(e.bytes);
      emit(ProfilePhotoSuccess(url));
    } catch (err, stack) {
      debugPrint('[Profile] gagal mengganti foto: $err\n$stack');
      emit(ProfileFailure(ErrorMapper.message(err)));
    }
  }

  Future<void> _onPassword(
      ProfilePasswordChangeRequested e, Emitter<ProfileState> emit) async {
    emit(const ProfileBusy('Mengubah password...'));
    try {
      await _repo.changePassword(
        currentPassword: e.currentPassword,
        newPassword: e.newPassword,
      );
      emit(const ProfilePasswordSuccess());
    } catch (err, stack) {
      debugPrint('[Profile] gagal mengubah password: $err\n$stack');
      emit(ProfileFailure(ErrorMapper.message(err)));
    }
  }
}
