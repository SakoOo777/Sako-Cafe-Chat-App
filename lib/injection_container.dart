import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

// Core
import 'core/security/encryption_service.dart';

// Auth feature
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/data/repositories/user_profile_repository_impl.dart';
import 'features/auth/domain/auth_domain.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';

// Chat feature - تم تحديث المسارات هنا
import 'features/chat/presentation/bloc/chat_bloc.dart';
import 'features/chat/data/repositories/chat_repository_impl.dart';
import 'features/chat/domain/repositories/i_chat_repository.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! -------- Bloc --------

  sl.registerFactory(
    () => AuthBloc(authRepository: sl()),
  );

  sl.registerFactory(
    () => ChatBloc(chatRepository: sl()),
  );

  //! -------- Repositories --------

  sl.registerLazySingleton<IAuthRepository>(
    () => AuthRepositoryImpl(
      sl<FirebaseAuth>(),
      sl<GoogleSignIn>(),
      sl<UserProfileRepositoryImpl>(),
    ),
  );

  sl.registerLazySingleton<IChatRepository>(
    () => ChatRepositoryImpl(
      sl<FirebaseFirestore>(),
      sl<EncryptionService>(),
    ),
  );

  sl.registerLazySingleton(
    () => UserProfileRepositoryImpl(sl<FirebaseFirestore>()),
  );

  //! -------- Core --------

  sl.registerLazySingleton(() => EncryptionService());

  //! -------- External --------
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => GoogleSignIn());
}
