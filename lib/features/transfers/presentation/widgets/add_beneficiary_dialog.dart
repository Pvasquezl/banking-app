import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/beneficiary.dart';
import '../../domain/entities/transfer_result.dart';
import '../../domain/use_cases/validate_transfer_input.dart';
import 'transfer_labels.dart';

/// Diálogo para agregar un beneficiario por número de cuenta. Se cierra con el
/// [Beneficiary] devuelto por el servidor; bloquea el doble envío.
class AddBeneficiaryDialog extends StatefulWidget {
  const AddBeneficiaryDialog({required this.onAdd, super.key});

  final Future<AddBeneficiaryResult> Function(String accountNumber) onAdd;

  @override
  State<AddBeneficiaryDialog> createState() => _AddBeneficiaryDialogState();
}

class _AddBeneficiaryDialogState extends State<AddBeneficiaryDialog> {
  final _controller = TextEditingController();
  AddBeneficiaryError? _error;
  var _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final number = normalizeAccountNumber(_controller.text);
    if (_busy) return;
    if (number == null) {
      setState(() => _error = AddBeneficiaryError.invalidAccountNumber);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await widget.onAdd(number);
    if (!mounted) return;
    switch (result) {
      case BeneficiaryAdded(:final beneficiary):
        Navigator.of(context).pop(beneficiary);
      case AddBeneficiaryFailed(:final error):
        setState(() {
          _busy = false;
          _error = error;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.transfersAddTitle),
      content: TextField(
        controller: _controller,
        enabled: !_busy,
        autofocus: true,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        autofillHints: const [],
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(10),
        ],
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: l10n.transfersAccountNumberLabel,
          errorText: _error == null
              ? null
              : addBeneficiaryErrorMessage(l10n, _error!),
          errorMaxLines: 3,
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.transfersCancel),
        ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    semanticsLabel: l10n.transfersSubmitting,
                  ),
                )
              : Text(l10n.transfersAddAction),
        ),
      ],
    );
  }
}
