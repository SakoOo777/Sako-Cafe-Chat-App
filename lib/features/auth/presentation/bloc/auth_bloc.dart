import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/auth_domain.dart'; // يحتوي على IAuthRepository و UserEntity

// --- الحالات ---
abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final UserEntity user;
  const Authenticated(this.user);
  @override
  List<Object?> get props => [user];
}

class Unauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
  @override
  List<Object?> get props => [message];
}

// --- الأحداث ---
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class SignInRequested extends AuthEvent {}

class SignOutRequested extends AuthEvent {}

class AuthCheckRequested extends AuthEvent {}

// --- Bloc ---
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final IAuthRepository authRepository;

  AuthBloc({required this.authRepository}) : super(AuthInitial()) {
    // التحقق من حالة المستخدم
    on<AuthCheckRequested>((event, emit) async {
      final stream = authRepository.currentUser;
      await emit.forEach<UserEntity?>(
        stream,
        onData: (user) =>
            user != null ? Authenticated(user) : Unauthenticated(),
      );
    });

    // تسجيل الدخول
    on<SignInRequested>((event, emit) async {
      emit(AuthLoading());
      final result = await authRepository.signInWithGoogle();
      // result من نوع Either<String, UserEntity>
      result.fold(
        (failure) => emit(AuthError(failure)),
        (user) => emit(Authenticated(user)),
      );
    });

    // تسجيل الخروج
    on<SignOutRequested>((event, emit) async {
      emit(AuthLoading());
      await authRepository.signOut();
      emit(Unauthenticated());
    });
  }
}
