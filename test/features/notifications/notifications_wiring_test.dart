import 'package:banking_app/features/notifications/domain/entities/foreground_message.dart';
import 'package:flutter_test/flutter_test.dart';

import '../login/fake_auth_repository.dart';
import '../login/test_helpers.dart';
import 'fakes.dart';

void main() {
  testWidgets('la app registra un único listener y presenta el mensaje', (
    tester,
  ) async {
    final notifications = NotificationsHarness(supported: true);
    await pumpApp(tester, FakeAuthRepository(), notifications: notifications);
    // Reconstruir no duplica la suscripción.
    await tester.pump();
    await tester.pump();
    expect(notifications.source.listenCalls, 1);

    notifications.source.emit(
      const ForegroundMessage(id: 'm', title: 'Hola', body: 'Mundo'),
    );
    await tester.pump();
    expect(notifications.presenter.shown, hasLength(1));
  });

  testWidgets('en plataformas no soportadas la app no escucha', (tester) async {
    final notifications = NotificationsHarness();
    await pumpApp(tester, FakeAuthRepository(), notifications: notifications);
    expect(notifications.source.listenCalls, 0);
    expect(notifications.gate.canShowCalls, 0);
  });
}
