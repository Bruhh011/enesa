// ignore_for_file: avoid_relative_lib_imports
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../lib/bloc/organizer_profile/organizer_profile_bloc.dart';
import '../lib/bloc/organizer_profile/organizer_profile_event.dart';
import '../lib/bloc/organizer_profile/organizer_profile_state.dart';
import '../lib/data/models/event_model.dart';
import '../lib/data/models/user_model.dart';
import '../lib/data/repositories/organizer_repository.dart';

class MockOrganizerRepository extends Mock implements OrganizerRepository {}

const _organizer = UserModel(
    uid: 'o1',
    fullName: 'BEM Fakultas Teknik',
    email: 'a@x.com',
    role: 'organizer');

EventModel _event(String id, DateTime date) => EventModel(
      eventId: id,
      title: 'Acara $id',
      description: 'Deskripsi',
      categoryId: 'workshop',
      organizer: 'BEM Fakultas Teknik',
      eventDate: date,
      startTime: '09:00',
      endTime: '12:00',
      location: 'Aula',
      posterUrl: 'https://example.com/p.jpg',
      quota: 10,
      registrationDeadline: date,
      registrationUrl: 'https://example.com',
      status: 'approved',
      submittedBy: 'o1',
      createdAt: date,
    );

void main() {
  late MockOrganizerRepository repo;

  setUp(() => repo = MockOrganizerRepository());

  test('memisahkan acara mendatang dan acara sebelumnya', () async {
    final controller = StreamController<List<EventModel>>();
    when(() => repo.getOrganizer('o1')).thenAnswer((_) async => _organizer);
    when(() => repo.watchApprovedEventsBy('o1'))
        .thenAnswer((_) => controller.stream);

    final bloc = OrganizerProfileBloc(organizerRepository: repo);
    addTearDown(() async {
      await bloc.close();
      await controller.close();
    });

    bloc.add(const OrganizerProfileRequested('o1'));
    await pumpEventQueue();
    final now = DateTime.now();
    controller.add([
      _event('lama', now.subtract(const Duration(days: 10))),
      _event('baru', now.add(const Duration(days: 10))),
    ]);
    await pumpEventQueue();

    final s = bloc.state as OrganizerProfileLoaded;
    expect(s.organizer.uid, 'o1');
    expect(s.upcoming.map((e) => e.eventId), ['baru']);
    expect(s.past.map((e) => e.eventId), ['lama']);
    expect(s.events.length, 2);
  });

  test('penyelenggara tidak ditemukan menghasilkan Error', () async {
    when(() => repo.getOrganizer('x')).thenAnswer((_) async => null);

    final bloc = OrganizerProfileBloc(organizerRepository: repo);
    addTearDown(bloc.close);

    bloc.add(const OrganizerProfileRequested('x'));
    await pumpEventQueue();

    expect(bloc.state, isA<OrganizerProfileError>());
    verifyNever(() => repo.watchApprovedEventsBy(any()));
  });
}
