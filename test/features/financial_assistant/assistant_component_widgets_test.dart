import 'package:banking_app/features/financial_assistant/domain/entities/assistant_account.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/assistant_component.dart';
import 'package:banking_app/features/financial_assistant/domain/entities/chat_message.dart';
import 'package:banking_app/features/financial_assistant/presentation/widgets/message_bubble.dart';
import 'package:banking_app/l10n/generated/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

AssistantAccount _account({
  String name = 'Cuenta principal',
  AssistantAccountType type = AssistantAccountType.monetary,
  AssistantCurrency currency = AssistantCurrency.gtq,
  int cents = 123456,
  bool primary = false,
}) => AssistantAccount(
  name: name,
  type: type,
  maskedNumber: '****9876',
  currency: currency,
  balanceCents: cents,
  isPrimary: primary,
);

Future<void> _pump(
  WidgetTester tester,
  AssistantComponent component, {
  Locale locale = const Locale('es'),
  Size size = const Size(320, 640),
  double textScale = 1,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: ThemeData(brightness: brightness),
      localizationsDelegates: const [
        ...GlobalMaterialLocalizations.delegates,
        AppLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: MessageBubble(
            message: ChatMessage(
              id: 1,
              role: ChatRole.assistant,
              text: 'Respuesta',
              component: component,
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('balance_summary muestra título, totales, cuentas y nota', (
    tester,
  ) async {
    await _pump(
      tester,
      BalanceSummaryComponent(
        totals: const [
          AssistantCurrencyTotal(
            currency: AssistantCurrency.gtq,
            totalCents: 123456,
          ),
          AssistantCurrencyTotal(
            currency: AssistantCurrency.usd,
            totalCents: 5000,
          ),
        ],
        accounts: [
          _account(primary: true),
          _account(
            name: 'Dólares',
            type: AssistantAccountType.savings,
            currency: AssistantCurrency.usd,
            cents: 5000,
          ),
        ],
      ),
    );
    expect(find.text('Respuesta'), findsOneWidget);
    expect(find.text('Resumen de las cuentas consultadas'), findsOneWidget);
    expect(find.text('GTQ 1.234,56'), findsWidgets);
    expect(find.text('USD 50,00'), findsWidgets);
    expect(find.text('Cuenta principal'), findsNWidgets(2));
    expect(
      find.text('Información consultada al momento de responder.'),
      findsOneWidget,
    );
    expect(find.text('Ahorro · ****9876'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('balance_summary vacío muestra estado vacío localizado', (
    tester,
  ) async {
    await _pump(
      tester,
      BalanceSummaryComponent(totals: const [], accounts: const []),
    );
    expect(
      find.text('No hay cuentas que coincidan con la consulta.'),
      findsOneWidget,
    );
    expect(
      find.text('Información consultada al momento de responder.'),
      findsOneWidget,
    );
  });

  testWidgets('account_list en inglés con tarjeta y cuenta principal', (
    tester,
  ) async {
    await _pump(
      tester,
      AccountListComponent(
        accounts: [_account(type: AssistantAccountType.card, primary: true)],
      ),
      locale: const Locale('en'),
    );
    expect(find.text('Accounts consulted'), findsOneWidget);
    expect(find.text('Card · ****9876'), findsOneWidget);
    expect(find.text('Primary account'), findsOneWidget);
    expect(find.text('Balance: GTQ 1,234.56'), findsOneWidget);
    expect(find.textContaining('debt'), findsNothing);
    expect(find.textContaining('credit'), findsNothing);
  });

  testWidgets('account_list vacío muestra estado vacío', (tester) async {
    await _pump(tester, AccountListComponent(accounts: const []));
    expect(
      find.text('No hay cuentas que coincidan con la consulta.'),
      findsOneWidget,
    );
  });

  testWidgets('nombres e importes largos con escala de texto sin desbordar', (
    tester,
  ) async {
    await _pump(
      tester,
      AccountListComponent(
        accounts: [
          _account(
            name: 'Cuenta ${'muy larga ' * 9}'.trim(),
            cents: 9007199254740900,
          ),
        ],
      ),
      textScale: 2,
      brightness: Brightness.dark,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Saldo: GTQ 90.071.992.547.409,00'), findsOneWidget);
  });

  testWidgets('importe máximo representable conserva sus centavos', (
    tester,
  ) async {
    await _pump(
      tester,
      AccountListComponent(accounts: [_account(cents: 9007199254740991)]),
    );
    expect(find.text('Saldo: GTQ 90.071.992.547.409,91'), findsOneWidget);
  });

  testWidgets('importe cercano al límite no pierde precisión al formatear', (
    tester,
  ) async {
    await _pump(
      tester,
      AccountListComponent(accounts: [_account(cents: 9007199254740990)]),
    );
    expect(find.text('Saldo: GTQ 90.071.992.547.409,90'), findsOneWidget);
  });

  testWidgets('semántica de la cuenta incluye nombre, tipo, máscara y saldo', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      AccountListComponent(accounts: [_account(primary: true)]),
    );
    expect(
      find.bySemanticsLabel(
        'Cuenta principal, Monetaria, ****9876, Cuenta principal, Saldo: GTQ 1.234,56',
      ),
      findsOneWidget,
    );
    handle.dispose();
  });
}
