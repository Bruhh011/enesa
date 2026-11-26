import '../../data/models/category_model.dart';
import 'app_constants.dart';

/// Fallback bila collection `categories` di Firestore masih kosong.
/// "Lainnya" selalu di urutan terakhir.
const List<CategoryModel> defaultCategories = [
  CategoryModel(categoryId: 'akademik', name: 'Akademik', icon: 'school'),
  CategoryModel(categoryId: 'seminar', name: 'Seminar', icon: 'mic'),
  CategoryModel(categoryId: 'workshop', name: 'Workshop', icon: 'build'),
  CategoryModel(categoryId: 'lomba', name: 'Lomba', icon: 'emoji_events'),
  CategoryModel(categoryId: 'webinar', name: 'Webinar', icon: 'videocam'),
  CategoryModel(categoryId: 'karier', name: 'Karier', icon: 'work'),
  CategoryModel(
      categoryId: 'volunteer', name: 'Volunteer', icon: 'volunteer_activism'),
  CategoryModel(categoryId: CategoryIds.other, name: 'Lainnya', icon: 'category'),
];
