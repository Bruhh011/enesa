# E-NESA — Tahap 1 (Fondasi + Home)

## 1. Buat proyek & tambahkan package
flutter create --org id.ac.unesa --platforms android e_nesa
cd e_nesa
flutter pub add flutter_bloc equatable bloc_concurrency get_it go_router \
  firebase_core firebase_auth cloud_firestore cached_network_image \
  intl url_launcher image_picker http
flutter pub add --dev bloc_test mocktail

Salin folder `lib/` dari paket ini ke proyek (timpa lib/ bawaan).
(`url_launcher`, `image_picker`, `http` dipakai pada tahap berikutnya.)

## 2. Konfigurasi Firebase (jangan diketik manual)
dart pub global activate flutterfire_cli
flutterfire configure   # pilih proyek Firebase, platform Android
=> otomatis menghasilkan lib/firebase_options.dart

Di Firebase Console aktifkan: Authentication (Email/Password) & Cloud Firestore.

## 3. Index Firestore (wajib untuk query event approved)
Collection `events`: status (Ascending) + eventDate (Ascending).
Deploy: `firebase deploy --only firestore:indexes` (file firestore.indexes.json
ada di paket ini), atau klik link otomatis di log error pertama.

## 4. Kategori
Bila collection `categories` kosong, aplikasi memakai 8 kategori bawaan
(id: akademik, seminar, workshop, lomba, webinar, organisasi, karier, volunteer).
Pastikan field `categoryId` pada dokumen event memakai id yang sama.

## 5. Catatan
- Login/Register, Explore, Wishlist, Profil, Detail, Admin masih placeholder.
- Admin: custom claim `admin: true` (atau role=admin di dokumen users) —
  provisioning lewat Firebase Admin SDK/CLI dibahas di tahap Rules.
