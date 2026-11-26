// ignore_for_file: avoid_relative_lib_imports
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../lib/bloc/profile/profile_bloc.dart';
import '../lib/bloc/profile/profile_event.dart';
import '../lib/bloc/profile/profile_state.dart';
import '../lib/core/utils/app_exception.dart';
import '../lib/data/repositories/auth_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

/// Header JPEG minimal agar lolos validasi format.
final _jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0, 0, 0, 0]);

void main() {
  late MockAuthRepository repo;

  setUpAll(() => registerFallbackValue(Uint8List(0)));
  setUp(() => repo = MockAuthRepository());

  blocTest<ProfileBloc, ProfileState>(
    'ganti foto berhasil: Busy lalu PhotoSuccess',
    build: () {
      when(() => repo.updateProfilePhoto(any()))
          .thenAnswer((_) async => 'https://example.com/foto.jpg');
      return ProfileBloc(authRepository: repo);
    },
    act: (bloc) => bloc.add(ProfilePhotoSelected(_jpeg)),
    expect: () => [
      isA<ProfileBusy>(),
      const ProfilePhotoSuccess('https://example.com/foto.jpg'),
    ],
  );

  blocTest<ProfileBloc, ProfileState>(
    'file bukan gambar ditolak tanpa memanggil repository',
    build: () => ProfileBloc(authRepository: repo),
    act: (bloc) =>
        bloc.add(ProfilePhotoSelected(Uint8List.fromList([1, 2, 3, 4]))),
    expect: () => [isA<ProfileBusy>(), isA<ProfileFailure>()],
    verify: (_) => verifyNever(() => repo.updateProfilePhoto(any())),
  );

  blocTest<ProfileBloc, ProfileState>(
    'ubah password berhasil',
    build: () {
      when(() => repo.changePassword(
            currentPassword: any(named: 'currentPassword'),
            newPassword: any(named: 'newPassword'),
          )).thenAnswer((_) async {});
      return ProfileBloc(authRepository: repo);
    },
    act: (bloc) => bloc.add(const ProfilePasswordChangeRequested(
        currentPassword: 'lama12345', newPassword: 'baru12345')),
    expect: () => [isA<ProfileBusy>(), const ProfilePasswordSuccess()],
  );

  blocTest<ProfileBloc, ProfileState>(
    'ubah password gagal bila password lama salah',
    build: () {
      when(() => repo.changePassword(
            currentPassword: any(named: 'currentPassword'),
            newPassword: any(named: 'newPassword'),
          )).thenThrow(const AppException('Password saat ini salah.'));
      return ProfileBloc(authRepository: repo);
    },
    act: (bloc) => bloc.add(const ProfilePasswordChangeRequested(
        currentPassword: 'salah', newPassword: 'baru12345')),
    expect: () => [
      isA<ProfileBusy>(),
      const ProfileFailure('Password saat ini salah.'),
    ],
  );
}
