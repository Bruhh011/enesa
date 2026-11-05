# Tahap 3 — Jelajahi & Detail Event

## Wajib: izin buka tautan di Android 11+
Edit android/app/src/main/AndroidManifest.xml, tambahkan SEBELUM <application>:

    <queries>
      <intent>
        <action android:name="android.intent.action.VIEW" />
        <data android:scheme="https" />
      </intent>
    </queries>

## Index Firestore
Pastikan index events (status ASC, eventDate ASC) berstatus Enabled.

## Menguji
- Jelajahi: ketik kata kunci, pilih chip kategori, ganti urutan (Terdekat/Terbaru).
- Dari Beranda: submit pencarian / tap kategori -> pindah ke Jelajahi dengan filter terisi.
- Tap kartu event -> Detail. Tombol hati = wishlist. "Daftar Sekarang" membuka tautan eksternal.
- Event yang batas pendaftarannya lewat: tombol nonaktif "Pendaftaran Ditutup".
- Belum ada event? Event dibuat lewat Pengajuan + Approval (tahap berikutnya), atau
  tambahkan dokumen manual di Console dengan status "approved".
