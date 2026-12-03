import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/auth/accessible_user_provider.dart';
import '../../../../core/formatting/money_format.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../accounts/domain/entities/account.dart';
import '../../../accounts/presentation/state/accounts_providers.dart';
import '../../domain/entities/beneficiary.dart';
import '../../domain/entities/transfer_destination.dart';
import '../../domain/use_cases/submit_transfer.dart';
import '../../domain/use_cases/validate_transfer_input.dart';
import '../state/transfers_providers.dart';
import '../widgets/account_picker_sheets.dart';
import '../widgets/add_beneficiary_dialog.dart';
import '../widgets/pending_transfer_banner.dart';
import '../widgets/selector_field.dart';
import '../widgets/transfer_confirm_dialog.dart';
import '../widgets/transfer_labels.dart';

/// Ruta de la pantalla de transferencias.
const transfersRoutePath = '/transfers';

/// Pantalla de transferencias. El formulario se recrea al cambiar el UID para
/// que nunca conserve datos de otra sesión.
class TransferView extends ConsumerWidget {
  const TransferView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final uid = ref.watch(accessibleUidProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.transfersTitle)),
      body: SafeArea(
        child: uid == null
            ? const SizedBox.shrink()
            : _TransferForm(key: ValueKey(uid), uid: uid),
      ),
    );
  }
}

class _TransferForm extends ConsumerStatefulWidget {
  const _TransferForm({required this.uid, super.key});

  final String uid;

  @override
  ConsumerState<_TransferForm> createState() => _TransferFormState();
}

class _TransferFormState extends ConsumerState<_TransferForm> {
  final _amount = TextEditingController();
  final _description = TextEditingController();
  String? _sourceId;
  String? _destinationNumber;
  Beneficiary? _added;

  String get _uid => widget.uid;

  @override
  void initState() {
    super.initState();
    _amount.addListener(_refresh);
    _description.addListener(_refresh);
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  TransferFlow get _flow => ref.read(transferFlowProvider(_uid).notifier);

  Future<void> _pickSource(List<Account> sources) async {
    final account = await showSourceSheet(
      context,
      accounts: sources,
      selectedId: _sourceId,
    );
    if (account != null && mounted) setState(() => _sourceId = account.id);
  }

  Future<void> _pickDestination(
    List<TransferDestination> own,
    List<TransferDestination> beneficiaries,
  ) async {
    final choice = await showDestinationSheet(
      context,
      own: own,
      beneficiaries: beneficiaries,
      selectedNumber: _destinationNumber,
    );
    if (!mounted) return;
    switch (choice) {
      case ChosenDestination(:final destination):
        setState(() => _destinationNumber = destination.accountNumber);
      case AddAccountChoice():
        await _addAccount();
      case null:
    }
  }

  Future<void> _addAccount() async {
    final flow = _flow;
    final beneficiary = await showDialog<Beneficiary>(
      context: context,
      builder: (_) => AddBeneficiaryDialog(onAdd: flow.addBeneficiary),
    );
    if (beneficiary == null || !mounted || !flow.isCurrent) return;
    setState(() {
      _added = beneficiary;
      _destinationNumber = beneficiary.accountNumber;
    });
  }

  Future<void> _confirmAndSubmit({
    required Account source,
    required TransferDestination destination,
    required int cents,
    required String description,
  }) async {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final confirmed = await confirmTransfer(
      context,
      from: '${source.name} · ${source.maskedNumber}',
      to: '${destination.name} · ${destination.maskedNumber}',
      amount: formatMoney(cents / 100, 'GTQ', locale),
      description: description,
    );
    if (!confirmed || !mounted || !_flow.isCurrent) return;
    final messenger = ScaffoldMessenger.of(context);
    final successText = l10n.transfersSuccess;
    final submission = await _flow.submit(
      sourceAccountId: source.id,
      destinationAccountNumber: destination.accountNumber,
      amountCents: cents,
      description: description,
    );
    _finish(submission, messenger, successText);
  }

  Future<void> _retry() async {
    final messenger = ScaffoldMessenger.of(context);
    final successText = AppLocalizations.of(context).transfersSuccess;
    final submission = await _flow.retry();
    _finish(submission, messenger, successText);
  }

  /// Solo navega y avisa si la pantalla y la sesión siguen siendo las mismas.
  void _finish(
    TransferSubmission? submission,
    ScaffoldMessengerState messenger,
    String successText,
  ) {
    if (submission is! SubmissionCompleted || !mounted || !_flow.isCurrent) {
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(successText)));
    if (context.canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final accountsAsync = ref.watch(activeAccountsProvider(_uid));
    final beneficiariesAsync = ref.watch(beneficiariesProvider(_uid));
    final flow = ref.watch(transferFlowProvider(_uid));
    final eligibility = ref.watch(transferEligibilityProvider);

    final Widget content;
    if (accountsAsync.isLoading && !accountsAsync.hasValue) {
      content = Center(
        child: CircularProgressIndicator(semanticsLabel: l10n.commonLoading),
      );
    } else if (accountsAsync.hasError || !accountsAsync.hasValue) {
      content = _Message(
        text: l10n.homeAccountsError,
        onRetry: () => ref.invalidate(activeAccountsProvider(_uid)),
      );
    } else {
      final accounts = accountsAsync.requireValue.accounts;
      final sources = eligibility.sources(accounts);
      final source = sources.where((a) => a.id == _sourceId).firstOrNull;
      final own = eligibility.ownDestinations(accounts, source?.id);
      final beneficiaries = [...?beneficiariesAsync.value, ?_added];
      final beneficiaryDestinations = eligibility.beneficiaryDestinations(
        beneficiaries,
        {for (final a in accounts) ?a.accountNumber},
      );
      final destination = [
        ...own,
        ...beneficiaryDestinations,
      ].where((d) => d.accountNumber == _destinationNumber).firstOrNull;

      final cents = parseAmountCents(_amount.text);
      final description = normalizeDescription(_description.text);
      final canSubmit =
          source != null &&
          destination != null &&
          cents != null &&
          description != null &&
          flow.canStartNew;

      content = ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 24),
        children: [
          if (flow.loadFailed)
            _Message(
              text: l10n.transfersPendingLoadError,
              onRetry: () => _flow.reload(),
            ),
          if (flow.pending case final pending?) ...[
            PendingTransferBanner(
              pending: pending,
              isBusy: flow.isSubmitting,
              error: flow.error,
              onRetry: _retry,
            ),
            const SizedBox(height: 16),
          ] else if (flow.error != null || flow.notSent) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                flow.notSent
                    ? l10n.transfersErrorNotSent
                    : transferErrorMessage(l10n, flow.error!),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (sources.isEmpty)
            Text(l10n.transfersNoSources)
          else ...[
            SelectorField(
              label: l10n.transfersSourceLabel,
              placeholder: l10n.transfersSelectSource,
              title: source?.name,
              subtitle: source == null
                  ? null
                  : l10n.transfersAccountSubtitle(
                      accountTypeLabel(l10n, source.type),
                      source.maskedNumber,
                    ),
              extra: source == null
                  ? null
                  : l10n.transfersAvailableBalance(
                      formatMoney(source.balance, source.currency, locale),
                    ),
              onTap: () => _pickSource(sources),
            ),
            const SizedBox(height: 16),
            SelectorField(
              label: l10n.transfersDestinationLabel,
              placeholder: l10n.transfersSelectDestination,
              title: destination?.name,
              subtitle: destination == null
                  ? null
                  : l10n.transfersAccountSubtitle(
                      accountTypeLabel(l10n, destination.type),
                      destination.maskedNumber,
                    ),
              onTap: () => _pickDestination(own, beneficiaryDestinations),
            ),
            if (beneficiariesAsync.hasError)
              _Message(
                text: l10n.transfersBeneficiariesError,
                onRetry: () => ref.invalidate(beneficiariesProvider(_uid)),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                LengthLimitingTextInputFormatter(15),
              ],
              validator: (value) => parseAmountCents(value ?? '') == null
                  ? l10n.transfersAmountInvalid
                  : null,
              decoration: InputDecoration(
                labelText: l10n.transfersAmountLabel,
                errorMaxLines: 2,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.sentences,
              maxLength: maxTransferDescriptionLength,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) => normalizeDescription(value ?? '') == null
                  ? l10n.transfersDescriptionInvalid
                  : null,
              decoration: InputDecoration(
                labelText: l10n.transfersDescriptionLabel,
                errorMaxLines: 2,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: canSubmit
                  ? () => _confirmAndSubmit(
                      source: source,
                      destination: destination,
                      cents: cents,
                      description: description,
                    )
                  : null,
              child: flow.isSubmitting
                  ? SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        semanticsLabel: l10n.transfersSubmitting,
                      ),
                    )
                  : Text(l10n.transfersSubmit),
            ),
          ],
        ],
      );
    }

    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: content,
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.onRetry});

  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      children: [
        Text(text, textAlign: TextAlign.center),
        TextButton(
          onPressed: onRetry,
          child: Text(AppLocalizations.of(context).homeRetry),
        ),
      ],
    ),
  );
}
