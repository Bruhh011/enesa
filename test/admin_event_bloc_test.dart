// ignore_for_file: avoid_relative_lib_imports
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../lib/bloc/admin_event/admin_event_bloc.dart';
import '../lib/bloc/admin_event/admin_event_event.dart';
import '../lib/bloc/admin_event/admin_event_state.dart';
import '../lib/data/models/event_model.dart';
import '../lib/data/repositories/admin_repository.dart';
import '../lib/data/repositories/category_repository.dart';

class MockAdminRepository extends Mock implements AdminRepository {}

class MockCategoryRepository extends Mock implements CategoryRepository {}

EventModel _event(String id) {
  final d = DateTime(2030, 1, 10);
  return EventModel(
    eventId: id,
    title: 'Acara $id',
    description: 'Deskripsi',
    categoryId: 'seminar',
    organizer: 'BEM',
    eventDate: d,
    startTime: '09:00',
    endTime: '12:00',
    location: 'Aula',
    posterUrl: 'https://example.com/p.jpg',
    quota: 10,
    registrationDeadline: d,
    registrationUrl: 'https://example.com',
    status: 'approved',
    submittedBy: 'u',
    createdAt: d,
  );
}

void main() {
  // Regresi: setelah hapus, acara sempat muncul lagi karena handler
  // memulihkan state LAMA (dibaca sebelum await) setelah stream memperbarui daftar.
  test('hapus acara: daftar tidak kembali ke data lama setelah stream update',
      () async {
    final repo = MockAdminRepository();
    final categories = MockCategoryRepository();
    final controller = StreamController<List<EventModel>>();
    final deleteDone = Completer<void>();
    final a = _event('a');
    final b = _event('b');

    when(() => repo.watchAllEvents()).thenAnswer((_) => controller.stream);
    when(() => categories.getCategories()).thenAnswer((_) async => []);
    when(() => repo.deleteEvent('a')).thenAnswer((_) => deleteDone.future);

    final bloc =
        AdminEventBloc(adminRepository: repo, categoryRepository: categories);
    addTearDown(() async {
      await bloc.close();
      await controller.close();
    });

    bloc.add(const AdminEventFetchRequested());
    await pumpEventQueue();
    controller.add([a, b]);
    await pumpEventQueue();

    bloc.add(AdminEventDeleteRequested(a));
    await pumpEventQueue();
    controller.add([b]); // snapshot lokal: acara sudah hilang
    await pumpEventQueue();
    deleteDone.complete(); // konfirmasi server datang belakangan
    await pumpEventQueue();

    final s = bloc.state;
    expect(s, isA<AdminEventLoaded>());
    expect((s as AdminEventLoaded).events.map((e) => e.eventId), ['b']);
  });
}
