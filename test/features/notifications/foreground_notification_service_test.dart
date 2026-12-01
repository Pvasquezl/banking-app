import 'package:banking_app/features/notifications/domain/entities/foreground_message.dart';
import 'package:banking_app/features/notifications/domain/services/foreground_notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeMessageSource source;
  late FakePresenter presenter;
  late FakeGate gate;

  ForegroundNotificationService build() => ForegroundNotificationService(
    source: source,
    presenter: presenter,
    gate: gate,
  );

  Future<void> deliver(ForegroundMessage message) async {
    source.emit(message);
    await Future<void>.delayed(Duration.zero);
  }

  setUp(() {
    source = FakeMessageSource();
    presenter = FakePresenter();
    gate = FakeGate();
  });

  test('muestra título y cuerpo de un mensaje con permiso concedido', () async {
    build().start();
    await deliver(const ForegroundMessage(id: '1', title: 'T', body: 'B'));
    expect(presenter.shown, hasLength(1));
    expect(presenter.shown.single.title, 'T');
    expect(presenter.shown.single.body, 'B');
  });

  test('muestra mensajes con solo título o solo cuerpo', () async {
    build().start();
    await deliver(const ForegroundMessage(id: '1', title: 'Solo título'));
    await deliver(const ForegroundMessage(id: '2', body: 'Solo cuerpo'));
    expect(presenter.shown.map((m) => m.title), ['Solo título', null]);
    expect(presenter.shown.map((m) => m.body), [null, 'Solo cuerpo']);
  });

  test('ignora mensajes sin contenido visible', () async {
    build().start();
    await deliver(const ForegroundMessage(id: '1'));
    await deliver(const ForegroundMessage(id: '2', title: ' ', body: ''));
    expect(presenter.shown, isEmpty);
  });

  test('con permiso denegado no muestra nada ni lo solicita', () async {
    gate.granted = false;
    build().start();
    await deliver(const ForegroundMessage(id: '1', title: 'T'));
    expect(presenter.shown, isEmpty);
    expect(gate.canShowCalls, 1);
  });

  test('un permiso concedido después se aplica al siguiente mensaje', () async {
    gate.granted = false;
    build().start();
    await deliver(const ForegroundMessage(id: '1', title: 'A'));
    gate.granted = true;
    await deliver(const ForegroundMessage(id: '2', title: 'B'));
    expect(presenter.shown.map((m) => m.title), ['B']);
  });

  test('descarta mensajes repetidos, también los concurrentes', () async {
    build().start();
    source
      ..emit(const ForegroundMessage(id: 'x', title: 'T'))
      ..emit(const ForegroundMessage(id: 'x', title: 'T'));
    await Future<void>.delayed(Duration.zero);
    await deliver(const ForegroundMessage(id: 'x', title: 'T'));
    expect(presenter.shown, hasLength(1));
  });

  test('mensajes sin id no se consideran duplicados entre sí', () async {
    build().start();
    await deliver(const ForegroundMessage(title: 'T'));
    await deliver(const ForegroundMessage(title: 'T'));
    expect(presenter.shown, hasLength(2));
  });

  test('start es idempotente: una sola suscripción', () async {
    final service = build()
      ..start()
      ..start();
    expect(source.listenCalls, 1);
    await deliver(const ForegroundMessage(id: '1', title: 'T'));
    expect(presenter.shown, hasLength(1));
    expect(service.isListening, isTrue);
  });

  test('plataforma no soportada: no escucha ni consulta el permiso', () async {
    gate = FakeGate(isSupported: false);
    final service = build()..start();
    expect(source.listenCalls, 0);
    expect(service.isListening, isFalse);
    expect(gate.canShowCalls, 0);
  });

  test('un fallo al presentar no rompe el listener', () async {
    build().start();
    presenter.error = StateError('boom');
    await deliver(const ForegroundMessage(id: '1', title: 'A'));
    presenter.error = null;
    await deliver(const ForegroundMessage(id: '2', title: 'B'));
    expect(presenter.shown.map((m) => m.title), ['B']);
  });

  test('dispose cancela la suscripción', () async {
    final service = build()..start();
    await service.dispose();
    expect(source.hasListener, isFalse);
    expect(service.isListening, isFalse);
  });
}
