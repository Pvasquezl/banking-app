import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../transfers/presentation/views/transfer_view.dart';

/// Acciones rápidas; Enviar abre Transferencias y el resto sigue sin destino.
class HomeQuickActions extends StatelessWidget {
  const HomeQuickActions({required this.showReceive, super.key});

  final bool showReceive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Action(
          icon: Icons.arrow_upward,
          label: l10n.homeActionSend,
          onPressed: () => context.push(transfersRoutePath),
        ),
        if (showReceive)
          _Action(icon: Icons.arrow_downward, label: l10n.homeActionReceive),
        _Action(icon: Icons.receipt_long, label: l10n.homeActionMovements),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton.filledTonal(
        onPressed: onPressed,
        icon: Icon(icon),
        iconSize: 28,
        constraints: const BoxConstraints.tightFor(width: 56, height: 56),
      ),
      const SizedBox(height: 6),
      Text(
        label,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelMedium,
      ),
    ],
  );
}
