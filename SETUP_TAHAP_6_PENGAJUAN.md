# Tahap 6 — Pengajuan Event & Status Pengajuan (Cloudinary)

## 1. Siapkan Cloudinary (tanpa API Secret di aplikasi)
1. Buat akun di cloudinary.com, catat **Cloud name** (Dashboard).
2. Settings > Upload > Upload presets > Add upload preset:
   - Signing mode: **Unsigned**
   - Folder: enesa/posters (diatur di preset; app tidak mengirim parameter folder)
   - Allowed formats: jpg, jpeg, png, webp
   - (Disarankan) Incoming transformation: c_limit,w_1600
3. Catat **nama preset**.
Aplikasi juga memeriksa format & ukuran (maks. 5 MB) sebelum upload,
dan memperkecil gambar saat memilih (maks. lebar 1600 px, kualitas 85).

## 2. Isi konfigurasi (cloud name & nama preset BUKAN rahasia)
Pilih salah satu:
- flutter run --dart-define=CLOUDINARY_CLOUD_NAME=xxx --dart-define=CLOUDINARY_UPLOAD_PRESET=yyy
- atau ganti defaultValue di lib/core/constants/cloudinary_config.dart
Bila belum diisi, form menampilkan: "Cloudinary belum dikonfigurasi".

## 3. Android
Pastikan android/app/src/main/AndroidManifest.xml punya (wajib utk build release):
    <uses-permission android:name="android.permission.INTERNET"/>
(sebelum <application>; build debug sudah otomatis).

## 4. Index Firestore baru
events: submittedBy (ASC) + createdAt (DESC)  -> tunggu status Enabled.
Atau: firebase deploy --only firestore:indexes (firestore.indexes.json sudah diperbarui).

## 5. Menguji
- Login mahasiswa > Profil > "Ajukan Event Baru" (atau ikon lonceng di Beranda = Status).
- Isi form + pilih poster > Kirim. Event berstatus pending, TIDAK tampil di Beranda/Jelajahi.
- Status Pengajuan menampilkan 2 pending + 1 rejected dari seed (lengkap dengan alasan penolakan)
  ditambah pengajuan barumu. Chip filter menampilkan jumlah per status.
- Poster > 5 MB / format salah -> pesan error di bawah area poster.

## Catatan
- Poster lama TIDAK dihapus otomatis di Cloudinary (butuh signed request/secret,
  tidak boleh di aplikasi). Hapus lewat dashboard atau lingkungan tepercaya.
- Jika upload sukses tetapi penyimpanan Firestore gagal, gambar menjadi yatim di Cloudinary.
- Status awal 'pending' dipaksa di repository; penegakan di sisi server lewat
  Security Rules dikerjakan di tahap Rules.

## Troubleshooting upload poster
Pesan error kini menampilkan alasan asli dari Cloudinary. Artinya:
- "Cloudinary belum dikonfigurasi" -> cloud name/preset kosong. Setelah mengisi,
  HENTIKAN aplikasi lalu jalankan ulang penuh (hot reload/restart tidak membaca
  konstanta baru). Form juga menampilkan banner merah selama belum terisi.
- "Upload preset bermasalah / Unknown API key / preset not found" -> nama preset
  salah atau Signing mode bukan Unsigned.
- "Cloud name tidak valid" -> cloud name salah ketik (lihat Dashboard Cloudinary).
- "Format poster harus..." -> file bukan JPG/PNG/WebP asli (mis. HEIC). Validasi
  kini membaca isi file, bukan nama file.
- Penyebab lain: lihat Debug Console, baris yang diawali "[Submission]".
