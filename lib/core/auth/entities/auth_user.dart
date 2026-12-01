/// Usuario autenticado, independiente del proveedor de identidad.
class AuthUser {
  const AuthUser({required this.uid, this.email});

  final String uid;
  final String? email;
}
