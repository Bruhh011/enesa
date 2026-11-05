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
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String fullName;
  final String email;
  final String role;
  final String? photoUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isAdmin => role == UserRole.admin;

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
      createdAt: parseTimestamp(d['createdAt']),
      updatedAt: parseTimestamp(d['updatedAt']),
    );
  }

  UserModel copyWith({String? fullName, String? photoUrl, String? role}) {
    return UserModel(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  List<Object?> get props =>
      [uid, fullName, email, role, photoUrl, createdAt, updatedAt];
}
