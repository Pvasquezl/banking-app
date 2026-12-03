import 'package:material_ui/material_ui.dart';

import '../../domain/entities/assistant_component.dart';
import 'account_list_card.dart';
import 'balance_summary_card.dart';

/// Elige la tarjeta nativa que corresponde al componente del asistente.
class AssistantComponentView extends StatelessWidget {
  const AssistantComponentView({required this.component, super.key});

  final AssistantComponent component;

  @override
  Widget build(BuildContext context) => switch (component) {
    final BalanceSummaryComponent summary => BalanceSummaryCard(
      component: summary,
    ),
    final AccountListComponent list => AccountListCard(accounts: list.accounts),
  };
}
