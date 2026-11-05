import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'app_exception.dart';

class ErrorMapper {
  ErrorMapper._();

  static String message(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Format email tidak valid.';
        case 'user-disabled':
          return 'Akun ini telah dinonaktifkan.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Email atau password salah.';
        case 'email-already-in-use':
          return 'Email sudah digunakan oleh akun lain.';
        case 'weak-password':
          return 'Password terlalu lemah. Gunakan minimal 8 karakter.';
        case 'network-request-failed':
          return 'Koneksi internet bermasalah. Periksa jaringan Anda.';
        case 'too-many-requests':
          return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.';
        default:
          return 'Autentikasi gagal. Silakan coba lagi.';
      }
    }
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'Anda tidak memiliki izin untuk melakukan aksi ini.';
        case 'unavailable':
        case 'deadline-exceeded':
          return 'Koneksi ke server bermasalah. Coba lagi nanti.';
        case 'not-found':
          return 'Data tidak ditemukan.';
        case 'failed-precondition':
          return 'Query membutuhkan index Firestore. Periksa log konsol.';
        default:
          return 'Terjadi kesalahan pada server (${error.code}).';
      }
    }
    if (error is AppException) return error.message;
    if (error is TimeoutException) {
      return 'Permintaan terlalu lama. Periksa koneksi internet Anda.';
    }
    if (error is SocketException) {
      return 'Tidak ada koneksi internet.';
    }
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}
