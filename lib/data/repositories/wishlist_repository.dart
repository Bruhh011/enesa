import '../models/wishlist_model.dart';
import '../services/firestore_service.dart';

class WishlistRepository {
  WishlistRepository(this._fs);
  final FirestoreService _fs;

  Stream<List<WishlistModel>> watchWishlist(String userId) {
    return _fs
        .watchWishlist(userId)
        .map((snap) => snap.docs.map(WishlistModel.fromDoc).toList());
  }

  Future<void> add(String userId, String eventId) =>
      _fs.addWishlistItem(userId, eventId);

  Future<void> remove(String userId, String eventId) =>
      _fs.removeWishlistItem(userId, eventId);
}
