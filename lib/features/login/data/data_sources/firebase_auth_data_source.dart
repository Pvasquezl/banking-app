import 'package:firebase_auth/firebase_auth.dart';

/// Único punto de acceso al SDK de Firebase Authentication.
class FirebaseAuthDataSource {
  const FirebaseAuthDataSource(this._auth);

  final FirebaseAuth _auth;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  Future<User> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw FirebaseAuthException(code: 'null-user');
    }
    return user;
  }

  Future<void> signOut() => _auth.signOut();
}
