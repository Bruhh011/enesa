import 'package:equatable/equatable.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/user_model.dart';

enum UserFilter { all, user, organizer, admin, disabled }

abstract class UserManagementState extends Equatable {
  const UserManagementState();
  @override
  List<Object?> get props => [];
}

class UserManagementInitial extends UserManagementState {
  const UserManagementInitial();
}

class UserManagementLoading extends UserManagementState {
  const UserManagementLoading();
}

class UserManagementLoaded extends UserManagementState {
  const UserManagementLoaded({
    required this.users,
    this.query = '',
    this.filter = UserFilter.all,
    this.busy = false,
  });

  final List<UserModel> users;
  final String query;
  final UserFilter filter;

  /// true selama operasi tulis berjalan (buat akun, ubah peran, nonaktifkan).
  final bool busy;

  bool _matches(UserModel u, UserFilter f) {
    switch (f) {
      case UserFilter.all:
        return true;
      case UserFilter.user:
        return u.role == UserRole.user && !u.disabled;
      case UserFilter.organizer:
        return u.role == UserRole.organizer && !u.disabled;
      case UserFilter.admin:
        return u.role == UserRole.admin && !u.disabled;
      case UserFilter.disabled:
        return u.disabled;
    }
  }

  int count(UserFilter f) => users.where((u) => _matches(u, f)).length;

  List<UserModel> get filtered {
    final q = query.trim().toLowerCase();
    return users.where((u) {
      final matchQuery = q.isEmpty ||
          u.fullName.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q);
      return _matches(u, filter) && matchQuery;
    }).toList();
  }

  UserManagementLoaded copyWith({
    List<UserModel>? users,
    String? query,
    UserFilter? filter,
    bool? busy,
  }) {
    return UserManagementLoaded(
      users: users ?? this.users,
      query: query ?? this.query,
      filter: filter ?? this.filter,
      busy: busy ?? this.busy,
    );
  }

  @override
  List<Object?> get props => [users, query, filter, busy];
}

class UserManagementSuccess extends UserManagementState {
  const UserManagementSuccess(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class UserManagementError extends UserManagementState {
  const UserManagementError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
