import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({required this.email, required this.password});
  final String email;
  final String password;
  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterRequested extends AuthEvent {
  const AuthRegisterRequested({
    required this.fullName,
    required this.email,
    required this.password,
  });
  final String fullName;
  final String email;
  final String password;
  @override
  List<Object?> get props => [fullName, email, password];
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthProfileUpdated extends AuthEvent {
  const AuthProfileUpdated({required this.fullName, this.photoUrl});
  final String fullName;
  final String? photoUrl;
  @override
  List<Object?> get props => [fullName, photoUrl];
}

/// Dikirim setelah foto profil berhasil diunggah (state diperbarui tanpa jaringan).
class AuthPhotoUpdated extends AuthEvent {
  const AuthPhotoUpdated(this.photoUrl);
  final String photoUrl;
  @override
  List<Object?> get props => [photoUrl];
}
