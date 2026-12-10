import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import 'data/repositories/admin_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/category_repository.dart';
import 'data/repositories/event_repository.dart';
import 'data/repositories/organizer_repository.dart';
import 'data/repositories/submission_repository.dart';
import 'data/repositories/wishlist_repository.dart';
import 'data/services/cloudinary_service.dart';
import 'data/services/firebase_auth_service.dart';
import 'data/services/firestore_service.dart';
import 'data/services/push_notification_service.dart';
import 'bloc/admin_event/admin_event_bloc.dart';
import 'bloc/approval/approval_bloc.dart';
import 'bloc/auth/auth_bloc.dart';
import 'bloc/dashboard/dashboard_bloc.dart';
import 'bloc/organizer/organizer_bloc.dart';
import 'bloc/organizer_profile/organizer_profile_bloc.dart';
import 'bloc/profile/profile_bloc.dart';
import 'bloc/user_management/user_management_bloc.dart';
import 'bloc/event/event_bloc.dart';
import 'bloc/submission/submission_bloc.dart';
import 'bloc/wishlist/wishlist_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  // Services
  sl.registerLazySingleton<FirebaseAuthService>(
    () => FirebaseAuthService(FirebaseAuth.instance),
  );
  sl.registerLazySingleton<FirestoreService>(
    () => FirestoreService(FirebaseFirestore.instance),
  );

  sl.registerLazySingleton<CloudinaryService>(() => CloudinaryService());

  sl.registerLazySingleton<PushNotificationService>(
    () => PushNotificationService(firestoreService: sl<FirestoreService>()),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepository(
      authService: sl<FirebaseAuthService>(),
      firestoreService: sl<FirestoreService>(),
      cloudinaryService: sl<CloudinaryService>(),
    ),
  );
  sl.registerLazySingleton<EventRepository>(
    () => EventRepository(sl<FirestoreService>()),
  );
  sl.registerLazySingleton<OrganizerRepository>(
    () => OrganizerRepository(sl<FirestoreService>()),
  );
  sl.registerLazySingleton<CategoryRepository>(
    () => CategoryRepository(sl<FirestoreService>()),
  );
  sl.registerLazySingleton<WishlistRepository>(
    () => WishlistRepository(sl<FirestoreService>()),
  );

  sl.registerLazySingleton<SubmissionRepository>(
    () => SubmissionRepository(
      firestoreService: sl<FirestoreService>(),
      cloudinaryService: sl<CloudinaryService>(),
    ),
  );

  sl.registerLazySingleton<AdminRepository>(
    () => AdminRepository(
      firestoreService: sl<FirestoreService>(),
      cloudinaryService: sl<CloudinaryService>(),
      authService: sl<FirebaseAuthService>(),
    ),
  );

  // BLoCs (factory: instance baru per BlocProvider)
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(
      authRepository: sl<AuthRepository>(),
      pushNotifications: sl<PushNotificationService>(),
    ),
  );
  sl.registerFactory<EventBloc>(
    () => EventBloc(
      eventRepository: sl<EventRepository>(),
      categoryRepository: sl<CategoryRepository>(),
    ),
  );
  sl.registerFactory<WishlistBloc>(
    () => WishlistBloc(
      wishlistRepository: sl<WishlistRepository>(),
      eventRepository: sl<EventRepository>(),
    ),
  );
  sl.registerFactory<SubmissionBloc>(
    () => SubmissionBloc(submissionRepository: sl<SubmissionRepository>()),
  );
  sl.registerFactory<DashboardBloc>(
    () => DashboardBloc(adminRepository: sl<AdminRepository>()),
  );
  sl.registerFactory<ApprovalBloc>(
    () => ApprovalBloc(
      adminRepository: sl<AdminRepository>(),
      categoryRepository: sl<CategoryRepository>(),
    ),
  );
  sl.registerFactory<AdminEventBloc>(
    () => AdminEventBloc(
      adminRepository: sl<AdminRepository>(),
      categoryRepository: sl<CategoryRepository>(),
    ),
  );
  sl.registerFactory<ProfileBloc>(
    () => ProfileBloc(authRepository: sl<AuthRepository>()),
  );
  sl.registerFactory<UserManagementBloc>(
    () => UserManagementBloc(adminRepository: sl<AdminRepository>()),
  );
  sl.registerFactory<OrganizerBloc>(
    () => OrganizerBloc(organizerRepository: sl<OrganizerRepository>()),
  );
  sl.registerFactory<OrganizerProfileBloc>(
    () => OrganizerProfileBloc(organizerRepository: sl<OrganizerRepository>()),
  );
}
