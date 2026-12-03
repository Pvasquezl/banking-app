import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'app.dart';
import 'features/accounts/data/data_sources/accounts_data_source.dart';
import 'features/accounts/data/repositories/account_repository_impl.dart';
import 'features/accounts/presentation/state/accounts_providers.dart';
import 'features/device_management/data/data_sources/device_functions_data_source.dart';
import 'features/device_management/data/data_sources/string_key_value_store.dart';
import 'features/device_management/data/repositories/device_local_store_impl.dart';
import 'features/device_management/data/repositories/device_repository_impl.dart';
import 'features/device_management/data/repositories/platform_device_support.dart';
import 'features/device_management/data/repositories/push_messaging_impl.dart';
import 'features/device_management/domain/entities/device_result.dart';
import 'features/device_management/domain/entities/device_support.dart';
import 'features/device_management/domain/repositories/push_messaging.dart';
import 'features/device_management/domain/use_cases/manage_notification_permission.dart';
import 'features/device_management/presentation/state/device_providers.dart';
import 'features/financial_assistant/data/data_sources/financial_assistant_functions_data_source.dart';
import 'features/financial_assistant/data/repositories/financial_assistant_repository_impl.dart';
import 'features/financial_assistant/presentation/state/financial_assistant_providers.dart';
import 'features/login/data/data_sources/firebase_auth_data_source.dart';
import 'features/login/data/repositories/auth_repository_impl.dart';
import 'features/login/presentation/state/auth_providers.dart';
import 'features/notifications/data/repositories/fcm_foreground_message_source.dart';
import 'features/notifications/data/repositories/local_notification_presenter.dart';
import 'features/notifications/domain/repositories/notification_permission_gate.dart';
import 'features/notifications/presentation/state/notifications_providers.dart';
import 'features/transactions/data/data_sources/transactions_data_source.dart';
import 'features/transactions/data/repositories/transaction_repository_impl.dart';
import 'features/transactions/presentation/state/transactions_providers.dart';
import 'features/transfers/data/data_sources/beneficiaries_data_source.dart';
import 'features/transfers/data/data_sources/transfers_functions_data_source.dart';
import 'features/transfers/data/repositories/pending_transfer_store_impl.dart';
import 'features/transfers/data/repositories/transfer_repository_impl.dart';
import 'features/transfers/presentation/state/transfers_providers.dart';
import 'features/user_profile/data/data_sources/user_profile_data_source.dart';
import 'features/user_profile/data/repositories/user_profile_repository_impl.dart';
import 'features/user_profile/presentation/state/user_profile_providers.dart';
import 'firebase_options.dart';

class _DevicePermissionGate implements NotificationPermissionGate {
  const _DevicePermissionGate(this._support, this._permission);

  final DeviceSupportPolicy _support;
  final ManageNotificationPermission _permission;

  @override
  bool get isSupported => _support.resolve() is DeviceSupported;

  @override
  Future<bool> canShow() async {
    final result = await _permission.current();
    return result is DeviceOk<PushPermission> &&
        result.value == PushPermission.granted;
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  const support = PlatformDeviceSupport();
  final push = PushMessagingImpl();

  runApp(
    ProviderScope(
      overrides: [
        ...authProviderOverrides(
          AuthRepositoryImpl(FirebaseAuthDataSource(FirebaseAuth.instance)),
        ),
        ...accountsOverrides(
          AccountRepositoryImpl(AccountsDataSource.firebase()),
        ),
        ...transactionsOverrides(
          TransactionRepositoryImpl(TransactionsDataSource.firebase()),
        ),
        ...userProfileOverrides(
          UserProfileRepositoryImpl(
            UserProfileDataSource.firebase(),
            Firebase.app().options.storageBucket,
          ),
        ),
        ...transfersOverrides(
          repository: TransferRepositoryImpl(
            TransfersFunctionsDataSource.firebase(),
            BeneficiariesDataSource.firebase(),
          ),
          store: PendingTransferStoreImpl(SharedPreferencesStringStore()),
        ),
        ...deviceManagementOverrides(
          repository: DeviceRepositoryImpl(
            DeviceFunctionsDataSource.firebase(),
          ),
          store: DeviceLocalStoreImpl(
            SharedPreferencesStringStore(),
            generateId: const Uuid().v4,
          ),
          push: push,
          support: support,
        ),
        ...financialAssistantOverrides(
          FinancialAssistantRepositoryImpl(
            FinancialAssistantFunctionsDataSource.firebase(),
          ),
        ),
        ...notificationsOverrides(
          source: FcmForegroundMessageSource(),
          presenter: LocalNotificationPresenter(),
          gate: _DevicePermissionGate(
            support,
            ManageNotificationPermission(support: support, push: push),
          ),
        ),
      ],
      child: const BankingApp(),
    ),
  );
}
