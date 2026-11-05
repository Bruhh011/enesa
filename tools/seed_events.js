/**
 * Seed event dummy E-NESA (jalankan LOKAL setelah seed_accounts.js).
 *   npm run seed:events           -> buat/perbarui event (idempoten, tanggal relatif hari ini)
 *   npm run seed:events -- --clean -> hapus semua event seed
 *
 * Isi: 10 event approved (termasuk 1 event yang sudah lewat, 1 pendaftaran
 * sudah ditutup, 1 "segera ditutup"), 2 event pending, 1 event rejected.
 * Poster memakai picsum.photos (placeholder) — ganti dengan Cloudinary nanti.
 */
const admin = require('firebase-admin');
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
const db = admin.firestore();
const auth = admin.auth();
const { Timestamp, FieldValue } = admin.firestore;

const at = (offsetDays, hour = 0, minute = 0) => {
  const d = new Date();
  d.setDate(d.getDate() + offsetDays);
  d.setHours(hour, minute, 0, 0);
  return Timestamp.fromDate(d);
};
const poster = (seed) => `https://picsum.photos/seed/${seed}/800/600`;

// status: approved | pending | rejected ; by: 'admin' | 'user'
const EVENTS = [
  {
    id: 'seed-festival-inovasi', status: 'approved', by: 'admin', created: -1,
    title: 'Festival Inovasi Mahasiswa 2026',
    description: 'Pameran dan kompetisi karya inovasi mahasiswa UNESA lintas fakultas. Tersedia sesi pitching, demo produk, dan sertifikat kehadiran untuk seluruh peserta.',
    categoryId: 'akademik', organizer: 'BEM UNESA', day: 14, start: '09:00', end: '16:00',
    location: 'Graha Sawunggaling, Kampus Lidah Wetan', quota: 500, deadline: 10,
  },
  {
    id: 'seed-lokakarya-uiux', status: 'approved', by: 'admin', created: -2,
    title: 'Lokakarya UI/UX: Merancang Produk Digital Kampus',
    description: 'Workshop intensif perancangan antarmuka dan pengalaman pengguna. Peserta belajar design thinking, wireframing, hingga prototyping menggunakan Figma. Wajib membawa laptop.',
    categoryId: 'workshop', organizer: 'BEM Fakultas Teknik', day: 7, start: '08:30', end: '15:30',
    location: 'Gedung K10 FT, Kampus Lidah Wetan', quota: 90, deadline: 2, // segera ditutup
  },
  {
    id: 'seed-seminar-karier-ai', status: 'approved', by: 'admin', created: -3,
    title: 'Seminar Karier di Era Kecerdasan Buatan',
    description: 'Seminar karier bersama praktisi industri tentang adaptasi karier, otomatisasi, dan peluang kerja di era AI. Dilengkapi sertifikat e-sertifikat dan resume review gratis.',
    categoryId: 'karier', organizer: 'Pusat Karir & Alumni UNESA', day: 10, start: '09:00', end: '12:00',
    location: 'Auditorium Lantai 9, Gedung Rektorat UNESA', quota: 300, deadline: 8,
  },
  {
    id: 'seed-hackathon-aplikasi', status: 'approved', by: 'admin', created: -4,
    title: 'Kompetisi Aplikasi untuk Generasi Muda (Hackathon)',
    description: 'Hackathon 12 jam untuk membangun aplikasi bertema pendidikan dan lingkungan. Tim 3-4 orang, hadiah total jutaan rupiah dan kesempatan magang.',
    categoryId: 'lomba', organizer: 'HIMA Teknik Informatika', day: 21, start: '08:00', end: '20:00',
    location: 'Laboratorium Komputer, Fakultas Teknik', quota: 120, deadline: 14,
  },
  {
    id: 'seed-webinar-keamanan-data', status: 'approved', by: 'admin', created: -5,
    title: 'Webinar Keamanan Data Pribadi di Era Cloud',
    description: 'Membahas praktik terbaik melindungi data pribadi, regulasi pelindungan data, dan keamanan layanan cloud bagi mahasiswa dan pengembang.',
    categoryId: 'webinar', organizer: 'HIMA Sistem Informasi', day: 5, start: '19:00', end: '21:00',
    location: 'Online (Zoom Meeting)', quota: 400, deadline: 4,
  },
  {
    id: 'seed-aksi-relawan-hijau', status: 'approved', by: 'admin', created: -6,
    title: 'Aksi Relawan untuk Lingkungan Kampus Hijau',
    description: 'Kegiatan penanaman pohon, pemilahan sampah, dan edukasi lingkungan di area kampus. Peserta mendapat kaos relawan dan sertifikat kegiatan.',
    categoryId: 'volunteer', organizer: 'UKM Peduli Lingkungan', day: 12, start: '07:00', end: '11:00',
    location: 'Taman Rektorat, Kampus Lidah Wetan', quota: 150, deadline: 9,
  },
  {
    id: 'seed-open-recruitment-bem', status: 'approved', by: 'admin', created: -7,
    title: 'Open Recruitment Pengurus BEM UNESA',
    description: 'Pendaftaran terbuka untuk mahasiswa yang ingin berkontribusi sebagai pengurus. Tersedia sesi pengenalan departemen dan wawancara awal.',
    categoryId: 'organisasi', organizer: 'BEM UNESA', day: 4, start: '10:00', end: '14:00',
    location: 'Gedung Student Center UNESA', quota: 200, deadline: 3,
  },
  {
    id: 'seed-seminar-pendidikan-karakter', status: 'approved', by: 'admin', created: -8,
    title: 'Seminar Nasional Pendidikan Karakter',
    description: 'Seminar nasional dengan pembicara akademisi dan praktisi pendidikan mengenai penguatan karakter peserta didik di era digital.',
    categoryId: 'seminar', organizer: 'BEM Fakultas Ilmu Pendidikan', day: 30, start: '08:00', end: '13:00',
    location: 'Auditorium UNESA', quota: 350, deadline: 25,
  },
  {
    id: 'seed-poster-sdgs-ditutup', status: 'approved', by: 'admin', created: -9,
    title: 'Lomba Desain Poster SDGs Kampus',
    description: 'Lomba desain poster bertema Tujuan Pembangunan Berkelanjutan. (Seed uji: pendaftaran sudah ditutup.)',
    categoryId: 'lomba', organizer: 'UKM Seni Rupa', day: 6, start: '09:00', end: '15:00',
    location: 'Galeri Seni, Kampus Lidah Wetan', quota: 80, deadline: -1, // pendaftaran ditutup
  },
  {
    id: 'seed-workshop-karya-ilmiah-lewat', status: 'approved', by: 'admin', created: -20,
    title: 'Workshop Penulisan Karya Ilmiah',
    description: 'Pelatihan menulis artikel ilmiah dan publikasi jurnal. (Seed uji: acara sudah lewat, tidak tampil di "Acara Mendatang".)',
    categoryId: 'workshop', organizer: 'BEM Universitas', day: -6, start: '09:00', end: '15:00',
    location: 'Ruang Seminar Perpustakaan', quota: 60, deadline: -9,
  },
  {
    id: 'seed-pending-bazaar', status: 'pending', by: 'user', created: -1,
    title: 'Bazaar Luar Kampus Fakultas Ekonomi',
    description: 'Bazaar produk UMKM mahasiswa. (Seed uji: menunggu persetujuan admin.)',
    categoryId: 'organisasi', organizer: 'HIMA Manajemen', day: 18, start: '09:00', end: '17:00',
    location: 'Halaman Gedung FEB', quota: 250, deadline: 15,
  },
  {
    id: 'seed-pending-pameran-seni', status: 'pending', by: 'user', created: 0,
    title: 'Pameran Seni Digital Mahasiswa',
    description: 'Pameran karya seni digital dan ilustrasi mahasiswa. (Seed uji: menunggu persetujuan admin.)',
    categoryId: 'akademik', organizer: 'UKM Seni Rupa', day: 25, start: '10:00', end: '18:00',
    location: 'Galeri Seni, Kampus Lidah Wetan', quota: 100, deadline: 20,
  },
  {
    id: 'seed-rejected-konser', status: 'rejected', by: 'user', created: -3,
    title: 'Konser Amal Akbar Mahasiswa',
    description: 'Konser amal dengan pengisi acara mahasiswa. (Seed uji: ditolak admin.)',
    categoryId: 'organisasi', organizer: 'UKM Musik', day: 20, start: '16:00', end: '22:00',
    location: 'Lapangan Utama Kampus', quota: 800, deadline: 15,
    rejection: 'Kelengkapan berkas izin keramaian belum dilampirkan.',
  },
];

async function uidOf(email) {
  try {
    return (await auth.getUserByEmail(email)).uid;
  } catch (e) {
    throw new Error(`Akun ${email} belum ada. Jalankan "npm run seed" (seed_accounts.js) dulu.`);
  }
}

async function clean() {
  for (const ev of EVENTS) await db.collection('events').doc(ev.id).delete();
  console.log(`✔ ${EVENTS.length} event seed dihapus`);
}

async function seed() {
  const adminUid = await uidOf('admin@enesa.test');
  const userUid = await uidOf('mahasiswa@enesa.test');

  for (const ev of EVENTS) {
    const doc = {
      eventId: ev.id,
      title: ev.title,
      description: ev.description,
      categoryId: ev.categoryId,
      organizer: ev.organizer,
      eventDate: at(ev.day, 0, 0),
      startTime: ev.start,
      endTime: ev.end,
      location: ev.location,
      posterUrl: poster(ev.id),
      posterPublicId: '',
      quota: ev.quota,
      registrationDeadline: at(ev.deadline, 23, 59),
      registrationUrl: `https://example.com/daftar/${ev.id}`,
      status: ev.status,
      submittedBy: ev.by === 'admin' ? adminUid : userUid,
      createdAt: at(ev.created, 10, 0),
      updatedAt: FieldValue.serverTimestamp(),
    };
    if (ev.status !== 'pending') {
      doc.reviewedBy = adminUid;
      doc.reviewedAt = at(ev.created, 12, 0);
    }
    if (ev.status === 'rejected') doc.rejectionReason = ev.rejection;

    await db.collection('events').doc(ev.id).set(doc);
    console.log(`✔ ${ev.status.padEnd(8)} ${ev.title}`);
  }
}

(async () => {
  if (process.argv.includes('--clean')) await clean();
  else await seed();
  process.exit(0);
})().catch((e) => {
  console.error('Gagal:', e.message);
  process.exit(1);
});
