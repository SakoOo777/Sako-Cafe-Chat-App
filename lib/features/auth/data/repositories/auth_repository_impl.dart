import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart'; // kIsWeb

import '../../domain/auth_domain.dart';
import '../../domain/entities/user_profile_entity.dart';
import 'user_profile_repository_impl.dart';

class AuthRepositoryImpl implements IAuthRepository {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  final UserProfileRepositoryImpl _userProfileRepository;

  AuthRepositoryImpl(
    this._firebaseAuth,
    this._googleSignIn,
    this._userProfileRepository,
  );

  @override
  Stream<UserEntity?> get currentUser {
    return _firebaseAuth.authStateChanges().map((user) {
      if (user == null) return null;
      return UserEntity(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName ?? '',
        photoUrl: user.photoURL,
      );
    });
  }

  @override
  Future<Either<String, UserEntity>> signInWithGoogle() async {
    try {
      UserCredential userCredential;

      if (kIsWeb) {
        GoogleAuthProvider googleProvider = GoogleAuthProvider();
        userCredential = await _firebaseAuth.signInWithPopup(googleProvider);
      } else {
        final googleUser = await _googleSignIn.signIn();
        if (googleUser == null) return const Left("تم إلغاء تسجيل الدخول");

        final googleAuth = await googleUser.authentication;
        final accessToken = googleAuth.accessToken;
        final idToken = googleAuth.idToken;

        if (accessToken == null && idToken == null) {
          return const Left("فشل الحصول على رموز المصادقة من جوجل");
        }

        final credential = GoogleAuthProvider.credential(
          accessToken: accessToken,
          idToken: idToken,
        );

        userCredential = await _firebaseAuth.signInWithCredential(credential);
      }

      final user = userCredential.user!;
      final userEntity = UserEntity(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName ?? '',
        photoUrl: user.photoURL,
      );

      // استدعاء توليد المفاتيح للمستخدم بعد تسجيل الدخول
      await _userProfileRepository.ensureUserProfile(
        UserProfileEntity(
          uid: user.uid,
          displayName: user.displayName ?? '',
          email: user.email ?? '',
          photoUrl: user.photoURL,
        ),
      );

      return Right(userEntity);
    } catch (e) {
      return Left("خطأ في تسجيل الدخول: ${e.toString()}");
    }
  }

  @override
  Future<void> signOut() async {
    try {
      if (!kIsWeb) await _googleSignIn.signOut();
      await _firebaseAuth.signOut();
    } catch (_) {
      await _firebaseAuth.signOut();
    }
  }
}
