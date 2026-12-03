// ignore_for_file: avoid_relative_lib_imports
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../lib/bloc/user_management/user_management_bloc.dart';
import '../lib/bloc/user_management/user_management_event.dart';
import '../lib/bloc/user_management/user_management_state.dart';
import '../lib/data/models/user_model.dart';
import '../lib/data/repositories/admin_repository.dart';

class MockAdminRepository extends Mock implements AdminRepository {}

const _admin = UserModel(
    uid: 'admin1', fullName: 'Admin', email: 'a@x.com', role: 'admin');
const _student = UserModel(
    uid: 'u1', fullName: 'Rian', email: 'r@x.com', role: 'user');

void main() {
  late MockAdminRepository repo;
  late StreamController<List<UserModel>> controller;
  late UserManagementBloc bloc;
  late List<UserManagementState> states;

  setUp(() async {
    repo = MockAdminRepository();
    controller = StreamController<List<UserModel>>();
    when(() => repo.watchUsers()).thenAnswer((_) => controller.stream);
    bloc = UserManagementBloc(adminRepository: repo);
    states = [];
    bloc.stream.listen(states.add);
    bloc.add(const UsersFetchRequested());
    await pumpEventQueue();
    controller.add([_admin, _student]);
    await pumpEventQueue();
  });

  tearDown(() async {
    await bloc.close();
    await controller.close();
  });

  test('admin tidak boleh mengubah peran akunnya sendiri', () async {
    bloc.add(const UserRoleChangeRequested(
        actorUid: 'admin1', uid: 'admin1', role: 'user'));
    await pumpEventQueue();

    expect(states.whereType<UserManagementError>(), isNotEmpty);
    expect(bloc.state, isA<UserManagementLoaded>());
    verifyNever(() => repo.setUserRole(any(), any()));
  });

  test('admin tidak boleh menonaktifkan akunnya sendiri', () async {
    bloc.add(const UserDisabledToggled(
        actorUid: 'admin1', user: _admin, disabled: true));
    await pumpEventQueue();

    expect(states.whereType<UserManagementError>(), isNotEmpty);
    verifyNever(() => repo.setUserDisabled(any(), any()));
  });

  test('ubah peran pengguna lain berhasil lalu daftar dipulihkan', () async {
    when(() => repo.setUserRole('u1', 'organizer')).thenAnswer((_) async {});

    bloc.add(const UserRoleChangeRequested(
        actorUid: 'admin1', uid: 'u1', role: 'organizer'));
    await pumpEventQueue();

    expect(states.whereType<UserManagementSuccess>(), isNotEmpty);
    final last = bloc.state;
    expect(last, isA<UserManagementLoaded>());
    expect((last as UserManagementLoaded).busy, isFalse);
    verify(() => repo.setUserRole('u1', 'organizer')).called(1);
  });

  test('nonaktifkan pengguna lain memanggil repository', () async {
    when(() => repo.setUserDisabled('u1', true)).thenAnswer((_) async {});

    bloc.add(const UserDisabledToggled(
        actorUid: 'admin1', user: _student, disabled: true));
    await pumpEventQueue();

    verify(() => repo.setUserDisabled('u1', true)).called(1);
    expect(states.whereType<UserManagementSuccess>(), isNotEmpty);
  });
}
