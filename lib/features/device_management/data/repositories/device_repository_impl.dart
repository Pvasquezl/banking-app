import '../../domain/entities/device_registration.dart';
import '../../domain/repositories/device_repository.dart';
import '../data_sources/device_functions_data_source.dart';
import '../models/device_response_parser.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  const DeviceRepositoryImpl(this._dataSource);

  final DeviceFunctionsDataSource _dataSource;

  @override
  Future<DeviceRegistration> register({
    required String deviceId,
    required String platform,
    String? fcmToken,
  }) async {
    final raw = await _dataSource.register(
      deviceId: deviceId,
      platform: platform,
      fcmToken: fcmToken,
    );
    return DeviceResponseParser.registration(raw, deviceId);
  }

  @override
  Future<void> setPrimary(String deviceId) async {
    final raw = await _dataSource.setPrimary(deviceId);
    DeviceResponseParser.setPrimary(raw, deviceId);
  }

  @override
  Future<void> unregister(String deviceId) async {
    final raw = await _dataSource.unregister(deviceId);
    DeviceResponseParser.unregister(raw);
  }
}
