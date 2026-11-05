import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import '../../core/utils/firestore_parsers.dart';

class WishlistModel extends Equatable {
  const WishlistModel({
    required this.eventId,
    required this.userId,
    required this.addedAt,
  });

  final String eventId;
  final String userId;
  final DateTime addedAt;

  factory WishlistModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return WishlistModel(
      eventId: doc.id,
      userId: d['userId'] as String? ?? '',
      addedAt: parseTimestamp(d['addedAt']) ?? DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [eventId, userId, addedAt];
}
