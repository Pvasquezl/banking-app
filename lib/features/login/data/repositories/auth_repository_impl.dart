import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/auth_failure.dart';
import '../../../../core/auth/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../data_sources/firebase_auth_data_source.dart';
import '../models/auth_user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._dataSource);

  final FirebaseAuthDataSource _dataSource;

  @override
  Stream<AuthUser?> authStateChanges() =>
      _dataSource.authStateChanges().map((user) => user?.toEntity());

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _dataSource.signInWithEmail(
        email: email,
        password: password,
      );
      return user.toEntity();
    } on FirebaseAuthException catch (e) {
      throw mapFirebaseAuthCode(e.code);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _dataSource.signOut();
    } on FirebaseAuthException catch (e) {
      throw mapFirebaseAuthCode(e.code);
    }
  }
}

/// Traduce un código de `FirebaseAuthException` a un fallo de dominio.
AuthFailure mapFirebaseAuthCode(String code) => switch (code) {
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' ||
  'invalid-email' => const InvalidCredentialsFailure(),
  'user-disabled' => const UserDisabledFailure(),
  'network-request-failed' => const NetworkFailure(),
  'too-many-requests' => const TooManyRequestsFailure(),
  _ => const UnknownAuthFailure(),
};
