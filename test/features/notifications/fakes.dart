import 'dart:async';

import 'package:banking_app/features/notifications/domain/entities/foreground_message.dart';
import 'package:banking_app/features/notifications/domain/repositories/foreground_message_source.dart';
import 'package:banking_app/features/notifications/domain/repositories/notification_permission_gate.dart';
import 'package:banking_app/features/notifications/domain/repositories/notification_presenter.dart';
import 'package:banking_app/features/notifications/presentation/state/notifications_providers.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

class FakeMessageSource implements ForegroundMessageSource {
  final _controller = StreamController<ForegroundMessage>.broadcast();
  int listenCalls = 0;

  bool get hasListener => _controller.hasListener;

  void emit(ForegroundMessage message) => _controller.add(message);

  @override
  Stream<ForegroundMessage> messages() {
    listenCalls++;
    return _controller.stream;
  }
}

class FakePresenter implements NotificationPresenter {
  final shown = <ForegroundMessage>[];
  Object? error;

  @override
  Future<void> show(ForegroundMessage message) async {
    final failure = error;
    if (failure != null) throw failure;
    shown.add(message);
  }
}

class FakeGate implements NotificationPermissionGate {
  FakeGate({this.isSupported = true, this.granted = true});

  @override
  bool isSupported;
  bool granted;
  int canShowCalls = 0;

  @override
  Future<bool> canShow() async {
    canShowCalls++;
    return granted;
  }
}

/// Conjunto de fakes y sus overrides.
class NotificationsHarness {
  NotificationsHarness({bool supported = false, bool granted = true})
    : gate = FakeGate(isSupported: supported, granted: granted);

  final source = FakeMessageSource();
  final presenter = FakePresenter();
  final FakeGate gate;

  List<Override> get overrides =>
      notificationsOverrides(source: source, presenter: presenter, gate: gate);
}
