import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../../domain/repositories/push_messaging.dart';

/// Firebase Messaging bajo demanda: nada se inicializa hasta la primera llamada,
/// por lo que en plataformas no soportadas no se toca el plugin.
class PushMessagingImpl implements PushMessaging {
  PushMessagingImpl([FirebaseMessaging Function()? messaging])
    : _messaging = messaging ?? (() => FirebaseMessaging.instance);

  final FirebaseMessaging Function() _messaging;

  @override
  Future<PushPermission> permission() async => mapAuthorization(
    (await _messaging().getNotificationSettings()).authorizationStatus,
  );

  @override
  Future<PushPermission> requestPermission() async => mapAuthorization(
    (await _messaging().requestPermission()).authorizationStatus,
  );

  @override
  Future<String?> getToken() async {
    try {
      // ignore: deprecated_member_use, el contrato exige un token FCM (onRegistered entrega un FID).
      return await _messaging().getToken();
    } on Object {
      // Sin token el registro continúa; el siguiente refresh lo sincroniza.
      return null;
    }
  }

  @override
  // ignore: deprecated_member_use, el contrato exige un token FCM (onRegistered entrega un FID).
  Stream<String> onTokenRefresh() => _messaging().onTokenRefresh;

  static PushPermission mapAuthorization(AuthorizationStatus status) =>
      switch (status) {
        AuthorizationStatus.authorized ||
        AuthorizationStatus.provisional => PushPermission.granted,
        AuthorizationStatus.denied => PushPermission.denied,
        AuthorizationStatus.deniedPermanently =>
          PushPermission.deniedPermanently,
        AuthorizationStatus.notDetermined => PushPermission.notDetermined,
      };
}
