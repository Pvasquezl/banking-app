import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/auth/entities/auth_user.dart';

extension FirebaseUserMapper on User {
  AuthUser toEntity() =>
      AuthUser(uid: uid, email: email, displayName: displayName);
}
