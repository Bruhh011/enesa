/**
 * Provisioning akun dummy E-NESA (jalankan LOKAL, lingkungan tepercaya).
 * - Membuat/menyegarkan akun mahasiswa & admin di Firebase Authentication
 * - Menyimpan profil ke Firestore (users/{uid})
 * - Memberi custom claim { admin: true } khusus akun admin
 * - Mengisi koleksi `categories` bila belum ada
 *
 * Butuh service account key (JANGAN di-commit, JANGAN masuk aplikasi Flutter):
 *   Firebase Console > Project settings > Service accounts > Generate new private key
 *   Simpan sebagai tools/serviceAccountKey.json
 */
const admin = require('firebase-admin');
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
const auth = admin.auth();
const db = admin.firestore();
const { FieldValue } = admin.firestore;

const ACCOUNTS = [
  { email: 'mahasiswa@enesa.test', password: 'Mahasiswa123', fullName: 'Rian Pratama', role: 'user' },
  { email: 'penyelenggara@enesa.test', password: 'Penyelenggara123', fullName: 'BEM Fakultas Teknik', role: 'organizer' },
  { email: 'admin@enesa.test', password: 'Admin12345', fullName: 'Admin Kemahasiswaan UNESA', role: 'admin' },
];

const CATEGORIES = [
  ['akademik', 'Akademik', 'school'],
  ['seminar', 'Seminar', 'mic'],
  ['workshop', 'Workshop', 'build'],
  ['lomba', 'Lomba', 'emoji_events'],
  ['webinar', 'Webinar', 'videocam'],
  ['karier', 'Karier', 'work'],
  ['volunteer', 'Volunteer', 'volunteer_activism'],
  // id tetap 'organisasi' agar event lama tidak perlu dimigrasi; tampil sebagai "Lainnya"
  ['organisasi', 'Lainnya', 'category'],
];

async function upsertAccount(acc) {
  let user;
  try {
    user = await auth.getUserByEmail(acc.email);
    await auth.updateUser(user.uid, { password: acc.password, displayName: acc.fullName });
  } catch (e) {
    if (e.code !== 'auth/user-not-found') throw e;
    user = await auth.createUser({
      email: acc.email,
      password: acc.password,
      displayName: acc.fullName,
      emailVerified: true,
    });
  }

  await auth.setCustomUserClaims(user.uid, acc.role === 'admin' ? { admin: true } : {});

  await db.collection('users').doc(user.uid).set(
    {
      uid: user.uid,
      fullName: acc.fullName,
      email: acc.email,
      role: acc.role,
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    },
    { merge: true }
  );
  console.log(`✔ ${acc.role.padEnd(5)} ${acc.email}  (uid: ${user.uid})`);
}

async function seedCategories() {
  for (const [id, name, icon] of CATEGORIES) {
    const ref = db.collection('categories').doc(id);
    if ((await ref.get()).exists) {
      // perbarui nama & ikon (mis. Organisasi -> Lainnya), createdAt dibiarkan
      await ref.set({ name, icon }, { merge: true });
      continue;
    }
    await ref.set({ categoryId: id, name, description: '', icon, createdAt: FieldValue.serverTimestamp() });
  }
  console.log('✔ categories siap');
}

(async () => {
  for (const acc of ACCOUNTS) await upsertAccount(acc);
  await seedCategories();
  console.log('\nSelesai. Hapus akun demo sebelum rilis.');
  process.exit(0);
})().catch((e) => {
  console.error('Gagal:', e.message);
  process.exit(1);
});
