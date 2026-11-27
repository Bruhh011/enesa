import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/firestore_parsers.dart';

class UserModel extends Equatable {
  const UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    this.role = UserRole.user,
    this.photoUrl,
    this.disabled = false,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final String role;
  final String? photoUrl;

  /// true = akun dinonaktifkan admin (tidak bisa login).
  final bool disabled;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isAdmin => role == UserRole.admin;
  bool get isOrganizer => role == UserRole.organizer;

  String get roleLabel {
    switch (role) {
      case UserRole.admin:
        return 'Admin';
      case UserRole.organizer:
        return 'Penyelenggara';
      default:
        return 'Mahasiswa';
    }
  }

  String get firstName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.first.isEmpty ? 'Mahasiswa' : parts.first;
  }

  factory UserModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return UserModel(
      uid: doc.id,
      fullName: d['fullName'] as String? ?? '',
      email: d['email'] as String? ?? '',
      role: d['role'] as String? ?? UserRole.user,
      photoUrl: d['photoUrl'] as String?,
      disabled: d['disabled'] == true,
      createdAt: parseTimestamp(d['createdAt']),
      updatedAt: parseTimestamp(d['updatedAt']),
    );
  }

  UserModel copyWith({
    String? fullName,
    String? photoUrl,
    String? role,
    bool? disabled,
  }) {
    return UserModel(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      disabled: disabled ?? this.disabled,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        uid,
        fullName,
        email,
        role,
        photoUrl,
        disabled,
        createdAt,
        updatedAt,
      ];
}
