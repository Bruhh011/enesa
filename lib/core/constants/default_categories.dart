import '../../data/models/category_model.dart';

/// Fallback bila collection `categories` di Firestore masih kosong.
/// Id sama dengan document ID yang sebaiknya di-seed admin ke Firestore.
const List<CategoryModel> defaultCategories = [
  CategoryModel(categoryId: 'akademik', name: 'Akademik', icon: 'school'),
  CategoryModel(categoryId: 'seminar', name: 'Seminar', icon: 'mic'),
  CategoryModel(categoryId: 'workshop', name: 'Workshop', icon: 'build'),
  CategoryModel(categoryId: 'lomba', name: 'Lomba', icon: 'emoji_events'),
  CategoryModel(categoryId: 'webinar', name: 'Webinar', icon: 'videocam'),
  CategoryModel(categoryId: 'organisasi', name: 'Organisasi', icon: 'groups'),
  CategoryModel(categoryId: 'karier', name: 'Karier', icon: 'work'),
  CategoryModel(
      categoryId: 'volunteer', name: 'Volunteer', icon: 'volunteer_activism'),
];
