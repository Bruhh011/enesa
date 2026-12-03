import 'package:equatable/equatable.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();
  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

class ProfileBusy extends ProfileState {
  const ProfileBusy(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class ProfilePhotoSuccess extends ProfileState {
  const ProfilePhotoSuccess(this.photoUrl);
  final String photoUrl;
  @override
  List<Object?> get props => [photoUrl];
}

class ProfilePasswordSuccess extends ProfileState {
  const ProfilePasswordSuccess();
}

class ProfileFailure extends ProfileState {
  const ProfileFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
