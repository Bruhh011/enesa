import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../core/utils/app_exception.dart';

import '../../core/utils/app_exception.dart';

class FirebaseAuthService {
  FirebaseAuthService(this._auth);
  final FirebaseAuth _auth;

  User? get currentUser => _auth.currentUser;

  Future<User> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return cred.user!;
  }

  Future<User> register(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return cred.user!;
  }

  Future<void> updateDisplayName(String name) async {
    await _auth.currentUser?.updateDisplayName(name);
  }

  /// Membaca custom claim `admin` dari ID token (diset lewat lingkungan tepercaya).
  /// [forceRefresh] hanya perlu true saat claim mungkin berubah (cek sesi);
  /// setelah login token sudah baru sehingga tidak perlu round-trip tambahan.
  Future<bool> hasAdminClaim(User user, {bool forceRefresh = false}) async {
    final result = await user.getIdTokenResult(forceRefresh);
    return result.claims?['admin'] == true;
  }

  Future<void> updatePhotoUrl(String url) async {
    await _auth.currentUser?.updatePhotoURL(url);
  }

  /// Verifikasi ulang dengan password saat ini, lalu ganti password.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const AppException('Sesi tidak valid. Silakan login ulang.');
    }
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: currentPassword),
      );
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'wrong-password':
        case 'invalid-credential':
          throw const AppException('Password saat ini salah.');
        case 'weak-password':
          throw const AppException(
              'Password baru terlalu lemah. Gunakan minimal 8 karakter.');
        case 'requires-recent-login':
          throw const AppException(
              'Demi keamanan, silakan login ulang lalu coba lagi.');
        default:
          rethrow;
      }
    }
  }

<<<<<<< HEAD
=======
  /// Membuat akun Auth baru TANPA mengganti sesi admin yang sedang login:
  /// memakai instance Firebase kedua yang sementara, lalu dihapus.
  /// Mengembalikan UID akun baru.
  Future<String> createAccountSecondary({
    required String email,
    required String password,
    required String displayName,
  }) async {
    FirebaseApp? secondary;
    try {
      secondary = await Firebase.initializeApp(
        name: 'enesa_admin_create_${DateTime.now().millisecondsSinceEpoch}',
        options: Firebase.app().options,
      );
      final auth = FirebaseAuth.instanceFor(app: secondary);
      final cred = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(displayName);
      final uid = cred.user!.uid;
      await auth.signOut();
      return uid;
    } finally {
      await secondary?.delete();
    }
  }

>>>>>>> cf86dcf (tambah peran pengguna dan kelola pengajuan)
  Future<void> deleteCurrentUser() async {
    await _auth.currentUser?.delete();
  }

  Future<void> signOut() => _auth.signOut();
}
