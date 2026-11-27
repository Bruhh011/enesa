import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/app_exception.dart';
import '../models/user_model.dart';
import '../services/cloudinary_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';

class AuthRepository {
  AuthRepository({
    required FirebaseAuthService authService,
    required FirestoreService firestoreService,
    required CloudinaryService cloudinaryService,
  })  : _auth = authService,
        _fs = firestoreService,
        _cloudinary = cloudinaryService;

  final FirebaseAuthService _auth;
  final FirestoreService _fs;
  final CloudinaryService _cloudinary;

  Future<UserModel?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _loadProfile(user, forceRefresh: true);
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final user = await _auth.signIn(email, password);
    return _loadProfile(user);
  }

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final user = await _auth.register(email, password);
    try {
      await _auth.updateDisplayName(fullName.trim());
      // Role selalu 'user'. Rules menolak jika client mencoba role lain.
      await _fs.setUser(user.uid, {
        'uid': user.uid,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'role': UserRole.user,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Hindari akun Auth tanpa profil Firestore.
      await _auth.deleteCurrentUser();
      rethrow;
    }
    return _loadProfile(user);
  }

  /// Dua penulisan dijalankan paralel dan tanpa membaca ulang profil
  /// (UI sudah diperbarui secara optimistik oleh AuthBloc).
  Future<void> updateProfile({
    required String uid,
    required String fullName,
    String? photoUrl,
  }) async {
    await Future.wait([
      _fs.updateUser(uid, {
        'fullName': fullName.trim(),
        if (photoUrl != null) 'photoUrl': photoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      }),
      _auth.updateDisplayName(fullName.trim()),
    ]);
  }

  /// Unggah foto ke Cloudinary lalu simpan URL-nya di Firestore & Firebase Auth.
  /// Foto lama di Cloudinary tidak dihapus (butuh secret; lewat dashboard).
  Future<String> updateProfilePhoto(Uint8List bytes) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppException('Sesi tidak valid. Silakan login ulang.');
    }
    final upload = await _cloudinary.uploadImage(bytes);
    await Future.wait([
      _fs.updateUser(user.uid, {
        'photoUrl': upload.url,
        'updatedAt': FieldValue.serverTimestamp(),
      }),
      _auth.updatePhotoUrl(upload.url),
    ]);
    return upload.url;
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (newPassword.length < 8) {
      throw const AppException('Password baru minimal 8 karakter.');
    }
    await _auth.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  Future<void> logout() => _auth.signOut();

  Future<UserModel> _loadProfile(User user,
      {bool forceRefresh = false}) async {
    // Klaim token dan dokumen profil diambil paralel.
    final claimFuture =
        _auth.hasAdminClaim(user, forceRefresh: forceRefresh);
    final docFuture = _fs.getUser(user.uid);
    final hasAdminClaim = await claimFuture;
    var doc = await docFuture;

    if (!doc.exists) {
      // Self-healing: profil belum ada (mis. registrasi terputus).
      final email = user.email ?? '';
      await _fs.setUser(user.uid, {
        'uid': user.uid,
        'fullName': user.displayName ?? email.split('@').first,
        'email': email,
        'role': UserRole.user,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      doc = await _fs.getUser(user.uid);
    }

    final profile = UserModel.fromDoc(doc);
    if (profile.disabled) {
      await _auth.signOut();
      throw const AppException(
          'Akun Anda telah dinonaktifkan oleh admin. Hubungi admin untuk bantuan.');
    }
    return hasAdminClaim && !profile.isAdmin
        ? profile.copyWith(role: UserRole.admin)
        : profile;
  }
}
