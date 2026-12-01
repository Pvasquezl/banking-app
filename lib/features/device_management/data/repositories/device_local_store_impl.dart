import 'dart:convert';

import '../../domain/entities/device_failure.dart';
import '../../domain/entities/device_id.dart';
import '../../domain/entities/pending_sign_out.dart';
import '../../domain/repositories/device_local_store.dart';
import '../data_sources/string_key_value_store.dart';

/// Persistencia del UUID de instalación y de la marca de logout.
///
/// Limitación: si el almacenamiento local se borra por completo, desaparecen
/// UUID y marca a la vez; esa pérdida no es detectable y se trata como una
/// instalación nueva (nunca se recupera automáticamente nada).
class DeviceLocalStoreImpl implements DeviceLocalStore {
  DeviceLocalStoreImpl(this._store, {required this._generateId});

  static const deviceIdKey = 'device_management.device_id';
  static const pendingSignOutKey = 'device_management.pending_sign_out';

  final StringKeyValueStore _store;
  final String Function() _generateId;

  Future<void> _tail = Future<void>.value();
  String? _verifiedId;

  @override
  Future<String> getOrCreateDeviceId() => _serial(() async {
    final cached = _verifiedId;
    if (cached != null) return cached;

    final existing = await _readValidatedId();
    if (existing != null) return _verifiedId = existing;

    // Con una marca pendiente nunca se regenera: perdería la instalación a desasociar.
    if (await _readMark() != null) {
      throw const DeviceStorageFailure(
        'Hay una marca de logout pendiente pero falta el identificador.',
      );
    }

    final id = _generateId();
    if (!isValidDeviceId(id)) {
      throw const DeviceStorageFailure('UUID generado inválido.');
    }
    await _guard(() => _store.write(deviceIdKey, id));
    // Solo se usa tras recuperarlo del almacenamiento.
    if (await _readValidatedId() != id) {
      throw const DeviceStorageFailure('El UUID no se pudo verificar.');
    }
    return _verifiedId = id;
  });

  @override
  Future<String?> readDeviceId() => _serial(() async {
    final id = await _readValidatedId();
    if (id != null) _verifiedId = id;
    return id;
  });

  @override
  Future<PendingSignOut?> readPendingSignOut() => _serial(_readMark);

  @override
  Future<void> writePendingSignOut(PendingSignOut mark) => _serial(() async {
    await _guard(
      () => _store.write(
        pendingSignOutKey,
        jsonEncode({'uid': mark.uid, 'phase': mark.phase.name}),
      ),
    );
    // La marca debe estar persistida antes de continuar con la operación.
    if (await _readMark() != mark) {
      throw const DeviceStorageFailure('La marca no se pudo verificar.');
    }
  });

  @override
  Future<void> clearPendingSignOut() =>
      _serial(() => _guard(() => _store.remove(pendingSignOutKey)));

  Future<String?> _readValidatedId() async {
    final value = await _guard(() => _store.read(deviceIdKey));
    if (value == null) return null;
    if (!isValidDeviceId(value)) {
      throw const DeviceStorageFailure('Identificador almacenado corrupto.');
    }
    return value;
  }

  Future<PendingSignOut?> _readMark() async {
    final raw = await _guard(() => _store.read(pendingSignOutKey));
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw);
      if (json is Map && json['uid'] is String && json['phase'] is String) {
        final uid = json['uid'] as String;
        final phase = SignOutPhase.values.asNameMap()[json['phase']];
        if (uid.isNotEmpty && phase != null) {
          return PendingSignOut(uid: uid, phase: phase);
        }
      }
    } on FormatException {
      // Se trata como corrupta abajo.
    }
    throw const DeviceStorageFailure('Marca de logout corrupta.');
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DeviceFailure {
      rethrow;
    } on Object catch (e) {
      throw DeviceStorageFailure(e.toString());
    }
  }

  /// Serializa todas las operaciones: evita varios UUID para una instalación.
  Future<T> _serial<T>(Future<T> Function() operation) {
    final run = _tail.then((_) => operation());
    _tail = run.then<void>((_) {}, onError: (Object _) {});
    return run;
  }
}
