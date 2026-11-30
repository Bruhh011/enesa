import 'package:equatable/equatable.dart';

import '../../data/models/user_model.dart';
import 'user_management_state.dart';

abstract class UserManagementEvent extends Equatable {
  const UserManagementEvent();
  @override
  List<Object?> get props => [];
}

class UsersFetchRequested extends UserManagementEvent {
  const UsersFetchRequested();
}

class UsersSearchChanged extends UserManagementEvent {
  const UsersSearchChanged(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

class UsersFilterChanged extends UserManagementEvent {
  const UsersFilterChanged(this.filter);
  final UserFilter filter;
  @override
  List<Object?> get props => [filter];
}

class UserCreateRequested extends UserManagementEvent {
  const UserCreateRequested({
    required this.fullName,
    required this.email,
    required this.password,
    required this.role,
  });
  final String fullName;
  final String email;
  final String password;
  final String role;
  @override
  List<Object?> get props => [fullName, email, password, role];
}

class UserRoleChangeRequested extends UserManagementEvent {
  const UserRoleChangeRequested({
    required this.actorUid,
    required this.uid,
    required this.role,
  });
  final String actorUid;
  final String uid;
  final String role;
  @override
  List<Object?> get props => [actorUid, uid, role];
}

class UserDisabledToggled extends UserManagementEvent {
  const UserDisabledToggled({
    required this.actorUid,
    required this.user,
    required this.disabled,
  });
  final String actorUid;
  final UserModel user;
  final bool disabled;
  @override
  List<Object?> get props => [actorUid, user, disabled];
}

/// Event internal dari stream Firestore.
class UsersStreamUpdated extends UserManagementEvent {
  const UsersStreamUpdated(this.users);
  final List<UserModel> users;
  @override
  List<Object?> get props => [users];
}

class UsersStreamFailed extends UserManagementEvent {
  const UsersStreamFailed(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
