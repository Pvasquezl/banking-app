import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';

/// Resumen de la transferencia que el usuario debe confirmar.
Future<bool> confirmTransfer(
  BuildContext context, {
  required String from,
  required String to,
  required String amount,
  required String description,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      Widget row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            Text(value, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      );
      return AlertDialog(
        title: Text(l10n.transfersConfirmTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              row(l10n.transfersConfirmFrom, from),
              row(l10n.transfersConfirmTo, to),
              row(l10n.transfersConfirmAmount, amount),
              row(l10n.transfersConfirmDescription, description),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.transfersCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.transfersConfirmAction),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}
