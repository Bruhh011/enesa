# Tahap 5 — Performa & Struktur Folder

## Struktur baru
lib/
├── main.dart, app.dart, injection_container.dart, firebase_options.dart
├── bloc/        auth/  event/  wishlist/        (event, state, bloc per domain)
├── page/        auth/  event/  home/  profile/  shell/  wishlist/
├── widgets/     auth/  common/  event/  home/  profile/  wishlist/
├── router/      app_router.dart  app_routes.dart  go_router_refresh_stream.dart
├── data/        models/  repositories/  services/   (lapisan data BLoC)
└── core/        constants/  theme/  utils/

Aturan: page = layar penuh; widgets = komponen yang dipakai page;
bloc = state management; data = repository & service (Firebase/Cloudinary).
Tahap berikutnya mengikuti pola ini (mis. lib/bloc/submission, lib/page/admin/...).

## Cara menerapkan di proyek yang sudah ada
HAPUS folder lib/ lama, lalu salin lib/ dari zip ini (jangan ditimpa saja,
agar file lama di lokasi lama tidak tertinggal). Simpan lib/firebase_options.dart
milikmu dulu, lalu kembalikan setelah menyalin.

## Perbaikan responsivitas
- Wishlist (hati): update optimistik; tanpa transaksi Firestore; detail event
  tidak lagi ditunggu sebelum ikon berubah; ada animasi kecil pada ikon.
- Ubah nama: tampil seketika; penulisan Firestore + Auth berjalan paralel
  di belakang layar dan dibatalkan (dengan pesan error) bila gagal.
- Login: klaim token dan dokumen profil diambil paralel; token tidak
  di-refresh paksa lagi saat login.
