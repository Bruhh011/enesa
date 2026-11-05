# Tahap 4 — Seed Event, Wishlist, Profil

## Seed event (jalankan setelah seed_accounts)
cd tools
npm run seed:events            # buat/perbarui 13 event
npm run seed:events -- --clean # hapus event seed

Isi: 10 approved (1 sudah lewat, 1 pendaftaran ditutup, 1 "Segera Ditutup"),
2 pending (submittedBy = mahasiswa), 1 rejected (dengan alasan penolakan).
Pending/rejected tidak tampil di halaman publik; dipakai untuk menguji
Status Pengajuan & Approval. Poster = picsum.photos (placeholder).
Index events (status ASC, eventDate ASC) harus sudah Enabled.

## Menguji Wishlist
- Ketuk hati di Beranda/Jelajahi/Detail -> muncul di tab Wishlist (realtime).
- Hapus lewat ikon tempat sampah -> snackbar "Urungkan".
- Tombol "Daftar" hanya muncul bila pendaftaran masih dibuka.

## Menguji Profil
- Ubah nama (validasi min. 3 karakter), keluar dengan dialog konfirmasi.
- Foto profil: upload menyusul bersama integrasi Cloudinary.
