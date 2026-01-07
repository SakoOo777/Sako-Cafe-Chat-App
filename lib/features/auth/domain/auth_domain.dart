import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

/// تمثيل المستخدم في طبقة النطاق
class UserEntity extends Equatable {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;

  const UserEntity({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
  });

  @override
  List<Object?> get props => [uid, email, displayName, photoUrl];
}

/// واجهة مستودع الهوية (Interface)
abstract class IAuthRepository {
  Future<Either<String, UserEntity>> signInWithGoogle();
  Future<void> signOut();
  Stream<UserEntity?> get currentUser;
}
