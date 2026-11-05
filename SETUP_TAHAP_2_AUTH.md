# Tahap 2 — Auth + Akun Dummy

## Akun dummy
| Peran     | Email                  | Password      |
|-----------|------------------------|---------------|
| Mahasiswa | mahasiswa@enesa.test   | Mahasiswa123  |
| Admin     | admin@enesa.test       | Admin12345    |

## Cara membuat akun (pilih A, disarankan)

### A. Skrip provisioning (membuat akun + claim admin + kategori)
1. Firebase Console > Project settings > Service accounts > Generate new private key
2. Simpan sebagai `tools/serviceAccountKey.json` (sudah di .gitignore)
3. cd tools && npm install && npm run seed

### B. Manual lewat Console (tanpa Node)
1. Authentication > Users > Add user (dua akun di atas)
2. Firestore > koleksi `users` > dokumen ber-ID = UID masing-masing:
   uid, fullName, email, role ("user" / "admin"), createdAt, updatedAt
Catatan: cara B hanya menandai admin lewat field `role`. Custom claim
`admin` (dipakai Security Rules nanti) hanya bisa diset lewat Admin SDK (cara A).

## Menguji
- Login mahasiswa -> Beranda; login admin -> Dashboard Admin (placeholder).
- Di mode debug, halaman Login punya chip "Mahasiswa"/"Admin" untuk mengisi form.
- Registrasi akun baru -> otomatis role "user".
