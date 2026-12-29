// Path: lib/app/dependencies.dart
import 'package:get_it/get_it.dart';

import '../core/services/auth_service.dart';
import '../core/services/firebase_auth_service.dart';
import '../features/answer_script_collection/services/answer_script_collection_service.dart';
import '../features/answer_script_collection/services/firebase_answer_script_collection_service.dart';
import '../features/answer_script_collection/viewmodels/answer_script_collection_viewmodel.dart';
import '../features/attendance_record/services/attendance_service.dart';
import '../features/attendance_record/services/firebase_attendance_service.dart';
import '../features/attendance_record/viewmodels/attendance_viewmodel.dart';
import '../features/authentication/viewmodels/auth_viewmodel.dart';
import '../features/authentication/viewmodels/forgot_password_viewmodel.dart';
import '../features/authentication/viewmodels/login_viewmodel.dart';
import '../features/collection_assignment/services/collection_assignment_service.dart';
import '../features/collection_assignment/services/firebase_collection_assignment_service.dart';
import '../features/collection_assignment/viewmodels/collection_assignment_viewmodel.dart';
import '../features/dashboard/viewmodels/dashboard_viewmodel.dart';
import '../features/hall_chat/services/firebase_hall_chat_service.dart';
import '../features/hall_chat/services/hall_chat_service.dart';
import '../features/hall_chat/viewmodels/hall_chat_viewmodel.dart';
import '../features/ocr_attendance/services/ocr_attendance_service.dart';
import '../features/ocr_attendance/viewmodels/ocr_attendance_viewmodel.dart';
import '../features/profile/services/firebase_profile_service.dart';
import '../features/profile/services/profile_service.dart';
import '../features/profile/viewmodels/profile_viewmodel.dart';

// Ref: 08_mvvm.md > Dependency Injection (GetIt Service Locator)
final GetIt dependency = GetIt.instance;

void init() {
  // Guard against double-initialization (hot restart / tests).
  if (dependency.isRegistered<AuthService>()) {
    return;
  }

  // ---------------------------------------------------------------------------
  // Services (registered by abstract interface per 08_mvvm.md)
  // ---------------------------------------------------------------------------
  dependency.registerLazySingleton<AuthService>(() => FirebaseAuthService());
  dependency.registerLazySingleton<ProfileService>(
    () => FirebaseProfileService(),
  );
  dependency.registerLazySingleton<CollectionAssignmentService>(
    () => FirebaseCollectionAssignmentService(),
  );
  dependency.registerLazySingleton<AnswerScriptCollectionService>(
    () => FirebaseAnswerScriptCollectionService(),
  );
  dependency.registerLazySingleton<HallChatService>(
    () => FirebaseHallChatService(),
  );

  dependency.registerLazySingleton<FirebaseAttendanceService>(
    () => FirebaseAttendanceService(),
  );
  dependency.registerLazySingleton<AttendanceService>(
    () => dependency<FirebaseAttendanceService>(),
  );

  dependency.registerLazySingleton<OcrAttendanceService>(
    () => OcrAttendanceService(),
  );

  // ---------------------------------------------------------------------------
  // ViewModels
  // ---------------------------------------------------------------------------
  dependency.registerLazySingleton<AuthViewModel>(
    () => AuthViewModel(dependency<AuthService>()),
  );
  dependency.registerFactory<LoginViewModel>(
    () => LoginViewModel(dependency<AuthService>()),
  );
  dependency.registerFactory<ForgotPasswordViewModel>(
    () => ForgotPasswordViewModel(dependency<AuthService>()),
  );
  dependency.registerFactory<DashboardViewModel>(
    () => DashboardViewModel(
      dependency<AuthService>(),
      dependency<ProfileService>(),
      dependency<CollectionAssignmentService>(),
      dependency(),
    ),
  );
  dependency.registerFactory<ProfileViewModel>(
    () => ProfileViewModel(
      dependency<ProfileService>(),
      dependency<AuthService>(),
    ),
  );
  dependency.registerFactory<CollectionAssignmentViewModel>(
    () => CollectionAssignmentViewModel(
      dependency<CollectionAssignmentService>(),
    ),
  );
  dependency.registerFactory<AnswerScriptCollectionViewModel>(
    () => AnswerScriptCollectionViewModel(
      dependency<AnswerScriptCollectionService>(),
    ),
  );
  dependency.registerFactory<HallChatViewModel>(
    () => HallChatViewModel(dependency<HallChatService>()),
  );
  dependency.registerFactory<OcrAttendanceViewModel>(
    () => OcrAttendanceViewModel(
    dependency (),
    dependency(),
    )
  );
}