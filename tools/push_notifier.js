/**
 * Pengirim push notification FCM otomatis berbasis polling.
 *
 * Dijalankan oleh GitHub Actions (gratis, tanpa Cloud Functions/Blaze):
 *   .github/workflows/push-notifier.yml (setiap 30 menit)
 *
 * Cara kerja:
 * - Cek event yang berubah 24 jam terakhir. Bila status berbeda dari penanda
 *   `pushStatus`, kirim push pending/approved/rejected ke pemilik event
 *   (`submittedBy`) memakai token `fcmTokens` di users/{uid}.
 * - Cek event approved yang baru berakhir (<= 24 jam) untuk push "ended".
 * - Run pertama hanya menandai kondisi awal (baseline) agar tidak spam.
 * - Token tidak valid otomatis dihapus dari users/{uid}.fcmTokens.
 *
 * Kredensial:
 * - GitHub Actions: secret FIREBASE_SERVICE_ACCOUNT (isi serviceAccountKey.json)
 * - Lokal: tools/serviceAccountKey.json (JANGAN di-commit ke repo)
 * Kunci ini TIDAK boleh ditaruh di aplikasi Flutter.
 *
 * Pemakaian:
 *   node push_notifier.js --poll          # sekali jalan (dipakai GitHub Actions)
 *   node push_notifier.js --dry-run       # simulasi, tanpa kirim/ubah data
 *   node push_notifier.js --test <uid>    # kirim notifikasi tes ke satu user
 */
const admin = require('firebase-admin');

const DRY_RUN = process.argv.includes('--dry-run');
const CHANNEL_ID = 'enesa_notifications';
const INVALID_TOKEN_CODES = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
  'messaging/invalid-argument',
]);
const RECENT_WINDOW_MS = 24 * 60 * 60 * 1000;
const ENDED_LOOKBACK_MS = 24 * 60 * 60 * 1000;
const ENDED_QUERY_WINDOW_MS = 7 * 24 * 60 * 60 * 1000;
const NOTIFIABLE_STATUSES = new Set(['pending', 'approved', 'rejected']);

function loadServiceAccount() {
  if (process.env.FIREBASE_SERVICE_ACCOUNT) {
    try {
      return JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT);
    } catch (error) {
      throw new Error(`FIREBASE_SERVICE_ACCOUNT bukan JSON valid: ${error.message}`);
    }
  }
  return require('./serviceAccountKey.json');
}

admin.initializeApp({ credential: admin.credential.cert(loadServiceAccount()) });
const db = admin.firestore();
const { FieldValue, Timestamp } = admin.firestore;
const automationStateRef = db.doc('pushAutomation/state');

function log(...args) {
  console.log(`[push ${new Date().toISOString()}]`, ...args);
}

function eventEndDate(eventDate, endTime) {
  if (!eventDate) return null;
  const date = typeof eventDate.toDate === 'function' ? eventDate.toDate() : new Date(eventDate);
  if (Number.isNaN(date.getTime())) return null;
  const match = /^(\d{1,2}):(\d{2})/.exec(String(endTime || '').trim());
  if (!match) return null;
  const parts = new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Asia/Jakarta',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).formatToParts(date);
  const read = (type) => Number(parts.find((p) => p.type === type)?.value || 0);
  return new Date(
    Date.UTC(read('year'), read('month') - 1, read('day'), Number(match[1]) - 7, Number(match[2])),
  );
}

async function sendPushToUser(uid, { title, body, type, eventId }) {
  if (!uid) return false;
  if (DRY_RUN) {
    log('[dry-run] kirim ke', uid, { title, body, type, eventId });
    return false;
  }
  const userRef = db.collection('users').doc(uid);
  const snapshot = await userRef.get();
  if (!snapshot.exists) return false;
  const user = snapshot.data() || {};
  if (user.role === 'admin') return false;
  const tokens = Array.isArray(user.fcmTokens)
    ? [...new Set(user.fcmTokens.filter((t) => typeof t === 'string' && t))]
    : [];
  if (tokens.length === 0) return false;

  const invalidTokens = [];
  for (let start = 0; start < tokens.length; start += 500) {
    const chunk = tokens.slice(start, start + 500);
    const response = await admin.messaging().sendEachForMulticast({
      tokens: chunk,
      notification: { title, body },
      data: { type: String(type), eventId: String(eventId) },
      android: {
        priority: 'high',
        notification: {
          channelId: CHANNEL_ID,
          icon: 'ic_notification',
          color: '#0A2A6B',
        },
      },
      apns: {
        payload: { aps: { sound: 'default', badge: 1 } },
      },
    });
    response.responses.forEach((result, index) => {
      if (!result.success && result.error) {
        if (INVALID_TOKEN_CODES.has(result.error.code)) invalidTokens.push(chunk[index]);
        else log('FCM gagal', { uid, code: result.error.code });
      }
    });
    log('FCM terkirim', {
      uid,
      type,
      eventId,
      sukses: response.successCount,
      gagal: response.failureCount,
    });
  }

  if (invalidTokens.length > 0) {
    await userRef.update({ fcmTokens: FieldValue.arrayRemove(...invalidTokens) });
  }
  return true;
}

function notificationForStatus(eventId, data) {
  const title = data.title || 'Event';
  switch (data.status) {
    case 'approved':
      return {
        title: 'Pengajuan Disetujui',
        body: `"${title}" telah disetujui dan dipublikasikan.`,
        type: 'approved',
        eventId,
      };
    case 'rejected': {
      const reason = String(data.rejectionReason || '').trim();
      return {
        title: 'Pengajuan Ditolak',
        body: reason ? `"${title}" ditolak: ${reason}` : `"${title}" ditolak oleh admin.`,
        type: 'rejected',
        eventId,
      };
    }
    case 'pending':
      return {
        title: 'Menunggu Pemeriksaan',
        body: `"${title}" sedang ditinjau oleh admin.`,
        type: 'pending',
        eventId,
      };
    default:
      return null;
  }
}

async function markStatus(docRef, status) {
  if (DRY_RUN) {
    log('[dry-run] tandai pushStatus', docRef.path, status);
    return;
  }
  await docRef.update({ pushStatus: status });
}

async function markEnded(docRef) {
  if (DRY_RUN) {
    log('[dry-run] tandai endedNotifiedAt', docRef.path);
    return;
  }
  await docRef.update({ endedNotifiedAt: FieldValue.serverTimestamp() });
}

async function notifyStatusChanges(baseline) {
  const now = new Date();
  const cut = Timestamp.fromDate(new Date(now.getTime() - RECENT_WINDOW_MS));
  const snapshot = await db
    .collection('events')
    .where('updatedAt', '>=', cut)
    .limit(500)
    .get();

  let sent = 0;
  for (const doc of snapshot.docs) {
    const data = doc.data();
    if (!data.submittedBy || !NOTIFIABLE_STATUSES.has(data.status)) continue;
    if (data.pushStatus === data.status) continue;

    try {
      if (baseline) {
        await markStatus(doc.ref, data.status);
        continue;
      }
      const notification = notificationForStatus(doc.id, data);
      if (!notification) continue;
      const didSend = await sendPushToUser(data.submittedBy, notification);
      await markStatus(doc.ref, data.status);
      if (didSend) sent += 1;
    } catch (error) {
      log('Gagal memproses perubahan status', { eventId: doc.id, error: error.message });
    }
  }
  return sent;
}

async function notifyEndedEvents(baseline) {
  const now = new Date();
  const lookback = new Date(now.getTime() - ENDED_LOOKBACK_MS);
  const queryStart = Timestamp.fromDate(new Date(now.getTime() - ENDED_QUERY_WINDOW_MS));
  const snapshot = await db
    .collection('events')
    .where('eventDate', '>=', queryStart)
    .limit(500)
    .get();

  let sent = 0;
  for (const doc of snapshot.docs) {
    const data = doc.data();
    if (data.status !== 'approved' || data.endedNotifiedAt || !data.submittedBy) continue;
    const endedAt = eventEndDate(data.eventDate, data.endTime);
    if (!endedAt || endedAt > now) continue;

    try {
      if (baseline || endedAt < lookback) {
        await markEnded(doc.ref);
        continue;
      }
      const didSend = await sendPushToUser(data.submittedBy, {
        title: 'Acara Telah Berakhir',
        body: `"${data.title || 'Event'}" telah selesai dan ditarik dari daftar publik.`,
        type: 'ended',
        eventId: doc.id,
      });
      await markEnded(doc.ref);
      if (didSend) sent += 1;
    } catch (error) {
      log('Gagal memproses event berakhir', { eventId: doc.id, error: error.message });
    }
  }
  return sent;
}

async function poll() {
  log(DRY_RUN ? 'Mulai (dry-run, tanpa kirim/ubah data).' : 'Mulai pemeriksaan.');
  const state = await automationStateRef.get();
  const baseline = !state.exists;

  const statusSent = await notifyStatusChanges(baseline);
  const endedSent = await notifyEndedEvents(baseline);

  if (baseline) {
    if (DRY_RUN) {
      log('[dry-run] baseline awal belum disimpan.');
    } else {
      await automationStateRef.set({
        baselinedAt: FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp(),
      });
      log('Baseline awal disimpan; perubahan berikutnya akan dikirim.');
    }
  }

  log(`Selesai. Status terkirim: ${statusSent}, berakhir terkirim: ${endedSent}.`);
}

async function sendTest(uid) {
  if (!uid) throw new Error('Sertakan uid setelah --test.');
  const sent = await sendPushToUser(uid, {
    title: 'Tes Notifikasi E-NESA',
    body: 'Push notification berhasil dikonfigurasi.',
    type: 'test',
    eventId: '',
  });
  log(sent ? 'Notifikasi tes dikirim.' : 'Tidak ada token/perangkat untuk uid tersebut.');
}

async function main() {
  const args = process.argv.slice(2);
  if (args.includes('--help')) {
    console.log(
      [
        'Pemakaian:',
        '  node push_notifier.js --poll          Sekali cek & kirim (GitHub Actions)',
        '  node push_notifier.js --dry-run       Simulasi tanpa kirim/ubah data',
        '  node push_notifier.js --test <uid>    Kirim notifikasi tes ke satu user',
      ].join('\n'),
    );
    return;
  }

  const testIndex = args.indexOf('--test');
  if (testIndex !== -1) {
    await sendTest(args[testIndex + 1]);
    return;
  }

  await poll();
}

main().catch((error) => {
  console.error('Gagal:', error.message);
  process.exit(1);
});
