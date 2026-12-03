import '../../core/constants/app_constants.dart';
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
      return _normalize(list);
    } catch (_) {
      return defaultCategories;
    }
  }

  /// "Lainnya" (id lama: organisasi) selalu tampil terakhir dengan nama baru,
  /// walau dokumen di Firestore masih bernama "Organisasi".
  List<CategoryModel> _normalize(List<CategoryModel> list) {
    final rest = <CategoryModel>[];
    final others = <CategoryModel>[];
    for (final c in list) {
      if (c.categoryId == CategoryIds.other) {
        others.add(CategoryModel(
          categoryId: c.categoryId,
          name: 'Lainnya',
          description: c.description,
          icon: 'category',
          createdAt: c.createdAt,
        ));
      } else {
        rest.add(c);
      }
    }
    return [...rest, ...others];
  }
}
