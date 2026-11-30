import 'dart:async';

import 'package:banking_app/features/login/domain/entities/auth_failure.dart';
import 'package:banking_app/features/login/domain/entities/auth_user.dart';
import 'package:banking_app/features/login/domain/repositories/auth_repository.dart';

/// Fake manual: permite controlar sesión, resultado y contar llamadas.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthUser? initialUser, this.failure, this.delay})
    : _current = initialUser;

  AuthUser? _current;
  AuthFailure? failure;
  Completer<void>? delay;
  int signInCalls = 0;
  final _controller = StreamController<AuthUser?>.broadcast();

  @override
  Stream<AuthUser?> authStateChanges() async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    await delay?.future;
    final error = failure;
    if (error != null) throw error;
    final user = AuthUser(uid: 'uid', email: email);
    _current = user;
    _controller.add(user);
    return user;
  }
}
