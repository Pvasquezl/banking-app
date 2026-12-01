import 'dart:async';

import 'package:banking_app/features/notifications/data/repositories/fcm_foreground_message_source.dart';
import 'package:banking_app/features/notifications/data/repositories/local_notification_presenter.dart';
import 'package:banking_app/features/notifications/domain/entities/foreground_message.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePlugin implements FlutterLocalNotificationsPlugin {
  int initializeCalls = 0;
  final shown = <Map<String, Object?>>[];
  Object? initializeError;

  @override
  Future<bool?> initialize({
    required InitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
    onDidReceiveBackgroundNotificationResponse,
  }) async {
    initializeCalls++;
    final failure = initializeError;
    if (failure != null) throw failure;
    return true;
  }

  @override
  Future<void> show({
    required int id,
    String? title,
    String? body,
    NotificationDetails? notificationDetails,
    String? payload,
  }) async {
    shown.add({
      'id': id,
      'title': title,
      'body': body,
      'channel': notificationDetails?.android?.channelId,
      'payload': payload,
    });
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('FcmForegroundMessageSource', () {
    test('mapea título, cuerpo e id de la parte notification', () async {
      final controller = StreamController<RemoteMessage>();
      final source = FcmForegroundMessageSource(() => controller.stream);
      final received = source.messages().first;
      controller.add(
        const RemoteMessage(
          messageId: 'm1',
          notification: RemoteNotification(title: 'T', body: 'B'),
          data: {'route': '/algo'},
        ),
      );
      final message = await received;
      expect(message.id, 'm1');
      expect(message.title, 'T');
      expect(message.body, 'B');
    });

    test('un mensaje solo de datos no tiene contenido visible', () {
      final message = FcmForegroundMessageSource.map(
        const RemoteMessage(data: {'k': 'v'}),
      );
      expect(message.hasVisibleContent, isFalse);
    });

    test('no toca el plugin hasta que se llama a messages()', () {
      var touched = false;
      FcmForegroundMessageSource(() {
        touched = true;
        return const Stream.empty();
      });
      expect(touched, isFalse);
    });
  });

  group('LocalNotificationPresenter', () {
    test('inicializa una sola vez y muestra título y cuerpo', () async {
      final plugin = _FakePlugin();
      final presenter = LocalNotificationPresenter(plugin: plugin);
      await presenter.show(
        const ForegroundMessage(id: 'a', title: 'T', body: 'B'),
      );
      await presenter.show(const ForegroundMessage(id: 'b', title: 'T2'));
      expect(plugin.initializeCalls, 1);
      expect(plugin.shown, hasLength(2));
      expect(plugin.shown.first['title'], 'T');
      expect(plugin.shown.first['body'], 'B');
      expect(plugin.shown.last['body'], isNull);
      expect(
        plugin.shown.first['channel'],
        LocalNotificationPresenter.channelId,
      );
    });

    test('no adjunta payload (sin navegación)', () async {
      final plugin = _FakePlugin();
      await LocalNotificationPresenter(plugin: plugin)
          .show(const ForegroundMessage(id: 'a', title: 'T'));
      expect(plugin.shown.single['payload'], isNull);
    });

    test(
      'un mismo id reemplaza la notificación; sin id usa uno nuevo',
      () async {
        final plugin = _FakePlugin();
        final presenter = LocalNotificationPresenter(plugin: plugin);
        await presenter.show(const ForegroundMessage(id: 'a', title: '1'));
        await presenter.show(const ForegroundMessage(id: 'a', title: '2'));
        await presenter.show(const ForegroundMessage(title: '3'));
        await presenter.show(const ForegroundMessage(title: '4'));
        expect(plugin.shown[0]['id'], plugin.shown[1]['id']);
        expect(plugin.shown[2]['id'], isNot(plugin.shown[3]['id']));
      },
    );

    test(
      'si la inicialización falla se reintenta en el siguiente mensaje',
      () async {
        final plugin = _FakePlugin()..initializeError = StateError('boom');
        final presenter = LocalNotificationPresenter(plugin: plugin);
        await expectLater(
          presenter.show(const ForegroundMessage(id: 'a', title: 'T')),
          throwsStateError,
        );
        plugin.initializeError = null;
        await presenter.show(const ForegroundMessage(id: 'b', title: 'T'));
        expect(plugin.initializeCalls, 2);
        expect(plugin.shown, hasLength(1));
      },
    );
  });
}
