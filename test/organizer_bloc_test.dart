// ignore_for_file: avoid_relative_lib_imports
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../lib/bloc/organizer/organizer_bloc.dart';
import '../lib/bloc/organizer/organizer_event.dart';
import '../lib/bloc/organizer/organizer_state.dart';
import '../lib/data/models/user_model.dart';
import '../lib/data/repositories/organizer_repository.dart';

class MockOrganizerRepository extends Mock implements OrganizerRepository {}

const _bem = UserModel(
    uid: 'o1',
    fullName: 'BEM Fakultas Teknik',
    email: 'a@x.com',
    role: 'organizer');
const _ukm = UserModel(
    uid: 'o2', fullName: 'UKM Seni Rupa', email: 'b@x.com', role: 'organizer');

void main() {
  test('memuat daftar penyelenggara lalu menyaring dengan pencarian', () async {
    final repo = MockOrganizerRepository();
    final controller = StreamController<List<UserModel>>();
    when(() => repo.watchOrganizers()).thenAnswer((_) => controller.stream);

    final bloc = OrganizerBloc(organizerRepository: repo);
    addTearDown(() async {
      await bloc.close();
      await controller.close();
    });

    bloc.add(const OrganizersFetchRequested());
    await pumpEventQueue();
    controller.add([_bem, _ukm]);
    await pumpEventQueue();

    var s = bloc.state as OrganizerLoaded;
    expect(s.filtered.length, 2);

    bloc.add(const OrganizersSearchChanged('teknik'));
    await pumpEventQueue();
    s = bloc.state as OrganizerLoaded;
    expect(s.filtered.map((u) => u.uid), ['o1']);

    bloc.add(const OrganizersSearchChanged('tidak-ada'));
    await pumpEventQueue();
    s = bloc.state as OrganizerLoaded;
    expect(s.filtered, isEmpty);
    expect(s.organizers.length, 2); // data asli tidak hilang
  });
}
