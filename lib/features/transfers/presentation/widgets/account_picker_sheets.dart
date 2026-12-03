import 'package:material_ui/material_ui.dart';

import '../../../../core/formatting/money_format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../accounts/domain/entities/account.dart';
import '../../domain/entities/transfer_destination.dart';
import 'transfer_labels.dart';

/// Elección en la hoja de destinos.
sealed class DestinationChoice {
  const DestinationChoice();
}

final class ChosenDestination extends DestinationChoice {
  const ChosenDestination(this.destination);

  final TransferDestination destination;
}

final class AddAccountChoice extends DestinationChoice {
  const AddAccountChoice();
}

/// Hoja inferior para elegir la cuenta de origen.
Future<Account?> showSourceSheet(
  BuildContext context, {
  required List<Account> accounts,
  required String? selectedId,
}) => showModalBottomSheet<Account>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final account in accounts)
            ListTile(
              selected: account.id == selectedId,
              title: Text(account.name),
              subtitle: Text(
                '${l10n.transfersAccountSubtitle(accountTypeLabel(l10n, account.type), account.maskedNumber)}\n'
                '${l10n.transfersAvailableBalance(formatMoney(account.balance, account.currency, locale))}',
              ),
              isThreeLine: true,
              onTap: () => Navigator.of(context).pop(account),
            ),
        ],
      ),
    );
  },
);

/// Hoja inferior de destinos agrupados en cuentas propias y beneficiarios.
Future<DestinationChoice?> showDestinationSheet(
  BuildContext context, {
  required List<TransferDestination> own,
  required List<TransferDestination> beneficiaries,
  required String? selectedNumber,
}) => showModalBottomSheet<DestinationChoice>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final titleStyle = Theme.of(context).textTheme.titleSmall;

    Widget tile(TransferDestination d) => ListTile(
      selected: d.accountNumber == selectedNumber,
      title: Text(d.name),
      subtitle: Text(
        l10n.transfersAccountSubtitle(
          accountTypeLabel(l10n, d.type),
          d.maskedNumber,
        ),
      ),
      trailing: d.balance == null
          ? null
          : Text(formatMoney(d.balance!, d.currency ?? 'GTQ', locale)),
      onTap: () => Navigator.of(context).pop(ChosenDestination(d)),
    );

    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          if (own.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 4),
              child: Text(l10n.transfersOwnAccounts, style: titleStyle),
            ),
            for (final d in own) tile(d),
          ],
          if (beneficiaries.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 4),
              child: Text(l10n.transfersBeneficiaries, style: titleStyle),
            ),
            for (final d in beneficiaries) tile(d),
          ],
          if (own.isEmpty && beneficiaries.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.transfersNoDestinations),
            ),
          ListTile(
            leading: const Icon(Icons.add),
            title: Text(l10n.transfersAddAccount),
            onTap: () => Navigator.of(context).pop(const AddAccountChoice()),
          ),
        ],
      ),
    );
  },
);
