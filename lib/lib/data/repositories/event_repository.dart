import '../models/event_model.dart';
import '../services/firestore_service.dart';

class EventRepository {
  EventRepository(this._fs);
  final FirestoreService _fs;

  /// Realtime: hanya event berstatus approved.
  Stream<List<EventModel>> watchApprovedEvents() {
    return _fs
        .watchApprovedEvents()
        .map((snap) => snap.docs.map(EventModel.fromDoc).toList());
  }

  Future<EventModel?> getEventById(String eventId) async {
    final doc = await _fs.getEvent(eventId);
    if (!doc.exists) return null;
    return EventModel.fromDoc(doc);
  }

  /// Event yang tidak bisa dibaca / tidak ada akan dilewati.
  Future<List<EventModel>> getEventsByIds(List<String> ids) async {
    final results = await Future.wait(ids.map((id) async {
      try {
        return await getEventById(id);
      } catch (_) {
        return null;
      }
    }));
    return results
        .whereType<EventModel>()
        .where((e) => e.isApproved && !e.hasEnded)
        .toList();
  }
}
