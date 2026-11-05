import '../../core/constants/default_categories.dart';
import '../models/category_model.dart';
import '../services/firestore_service.dart';

class CategoryRepository {
  CategoryRepository(this._fs);
  final FirestoreService _fs;

  /// Mengambil kategori dari Firestore; bila kosong/gagal memakai daftar bawaan.
  Future<List<CategoryModel>> getCategories() async {
    try {
      final snap = await _fs.getCategories();
      final list = snap.docs.map(CategoryModel.fromDoc).toList();
      if (list.isEmpty) return defaultCategories;
      list.sort((a, b) {
        final ca = a.createdAt, cb = b.createdAt;
        if (ca != null && cb != null) return ca.compareTo(cb);
        return a.name.compareTo(b.name);
      });
      return list;
    } catch (_) {
      return defaultCategories;
    }
  }
}
