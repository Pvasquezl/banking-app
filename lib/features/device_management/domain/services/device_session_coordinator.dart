import 'dart:async';

import '../../../../core/auth/sign_in_guard.dart';
import '../../../../core/auth/sign_out_precondition.dart';
import '../entities/device_failure.dart';
import '../entities/device_registration.dart';
import '../entities/device_result.dart';
import '../entities/device_support.dart';
import '../repositories/push_messaging.dart';
import '../use_cases/check_sign_in_allowed.dart';
import '../use_cases/clear_pending_sign_out.dart';
import '../use_cases/register_device.dart';
import '../use_cases/set_primary_device.dart';
import '../use_cases/unregister_device.dart';

/// Estado observable de Device Management para la sesión actual.
class DeviceSessionState {
  const DeviceSessionState({
    this.uid,
    this.registration,
    this.failure,
    this.notApplicable = false,
  });

  final String? uid;
  final DeviceRegistration? registration;

  /// Último fallo de la sesión; se limpia cuando una operación posterior tiene éxito.
  final DeviceFailure? failure;

  /// La plataforma no soporta Device Management; no hubo ninguna operación.
  final bool notApplicable;
}

/// Coordina las operaciones de Device Management de una sesión.
///
/// Todas se ejecutan en una cola serial. Cada operación captura la época de la
/// sesión: si la sesión cambió, su resultado se descarta. La época no sustituye
/// a la barrera de logout, que bloquea operaciones nuevas mientras se desasocia.
class DeviceSessionCoordinator implements SignOutPrecondition, SignInGuard {
  DeviceSessionCoordinator({
    required this._support,
    required this._push,
    required this._registerDevice,
    required this._setPrimaryDevice,
    required this._unregisterDevice,
    required this._clearPendingSignOut,
    required this._checkSignInAllowed,
  });

  final DeviceSupportPolicy _support;
  final PushMessaging _push;
  final RegisterDevice _registerDevice;
  final SetPrimaryDevice _setPrimaryDevice;
  final UnregisterDevice _unregisterDevice;
  final ClearPendingSignOut _clearPendingSignOut;
  final CheckSignInAllowed _checkSignInAllowed;

  final _changes = StreamController<DeviceSessionState>.broadcast();
  DeviceSessionState _state = const DeviceSessionState();

  Future<void> _tail = Future<void>.value();
  int _epoch = 0;
  String? _uid;
  bool _signOutBarrier = false;

  Future<void>? _registration;
  bool _registrationFailed = false;
  Future<void>? _tokenSync;
  String? _pendingToken;
  Future<DeviceResult<void>>? _setPrimaryInFlight;
  Future<SignOutPreconditionResult>? _unlinkInFlight;
  StreamSubscription<String>? _tokenSubscription;

  DeviceSessionState get state => _state;

  Stream<DeviceSessionState> get changes => _changes.stream;

  /// Whether un cierre de sesión está en curso y se rechazan operaciones nuevas.
  bool get isSignOutInProgress => _signOutBarrier;

  /// Informa de un cambio de sesión; con la misma identidad no hace nada.
  void onSession(String? uid) {
    if (uid == _uid) return;
    _epoch++;
    _uid = uid;
    _signOutBarrier = false;
    _registration = null;
    _registrationFailed = false;
    _tokenSync = null;
    _pendingToken = null;
    _setPrimaryInFlight = null;
    _unlinkInFlight = null;
    unawaited(_tokenSubscription?.cancel());
    _tokenSubscription = null;

    if (uid == null) {
      _emit(const DeviceSessionState());
      unawaited(_enqueue(_clearPendingSignOut.call));
      return;
    }
    if (_support.resolve() is! DeviceSupported) {
      _emit(DeviceSessionState(uid: uid, notApplicable: true));
      return;
    }
    _emit(DeviceSessionState(uid: uid));
    _tokenSubscription = _push.onTokenRefresh().listen(
      (token) => unawaited(onTokenRefreshed(token)),
      onError: (Object _) {},
    );
    unawaited(registerForSession());
  }

  /// Registra la instalación una sola vez por sesión.
  ///
  /// Tras un fallo, volver a llamar es el reintento manual.
  Future<void> registerForSession() {
    final uid = _uid;
    if (uid == null || _signOutBarrier) return Future<void>.value();
    final existing = _registration;
    if (existing != null && !_registrationFailed) return existing;

    final epoch = _epoch;
    _registrationFailed = false;
    return _registration = _enqueue(() async {
      if (epoch != _epoch) return;
      final result = await _registerDevice();
      if (epoch != _epoch) return;
      _applyRegistration(result, isRegistration: true);
    });
  }

  /// Sincroniza un token FCM renovado; las renovaciones pendientes se consolidan.
  Future<void> onTokenRefreshed(String token) {
    if (_uid == null || _signOutBarrier) return Future<void>.value();
    _pendingToken = token;
    final epoch = _epoch;
    return _tokenSync ??= _enqueue(() async {
      if (epoch != _epoch) return;
      _tokenSync = null;
      final latest = _pendingToken;
      _pendingToken = null;
      // Sin registro confirmado, el token viaja en el siguiente registro manual.
      if (latest == null || _state.registration == null) return;
      final result = await _registerDevice.withToken(latest);
      if (epoch != _epoch) return;
      _applyRegistration(result, isRegistration: false);
    });
  }

  /// Convierte este dispositivo en principal; se llama tras el consentimiento.
  Future<DeviceResult<void>> setPrimary() {
    if (_uid == null) {
      return Future.value(const DeviceError(DeviceUnauthenticated()));
    }
    if (_signOutBarrier) {
      return Future.value(const DeviceError(DeviceUnlinkPending()));
    }
    final epoch = _epoch;
    return _setPrimaryInFlight ??= _enqueue(() async {
      if (epoch != _epoch) {
        return const DeviceError<void>(DeviceAccountMismatch());
      }
      final result = await _setPrimaryDevice();
      if (epoch == _epoch) {
        _setPrimaryInFlight = null;
        final current = _state.registration;
        switch (result) {
          case DeviceOk():
            _emit(
              DeviceSessionState(
                uid: _uid,
                registration: current == null
                    ? null
                    : DeviceRegistration(
                        deviceId: current.deviceId,
                        isPrimary: true,
                        requiresPrimaryConfirmation: false,
                      ),
              ),
            );
          case DeviceError(:final failure):
            _emit(
              DeviceSessionState(
                uid: _uid,
                registration: current,
                failure: failure,
              ),
            );
          case DeviceSkipped():
            break;
        }
      }
      return result;
    });
  }

  @override
  Future<SignOutPreconditionResult> prepare(String uid) {
    if (_support.resolve() is! DeviceSupported) {
      return Future.value(const SignOutPreconditionNotApplicable());
    }
    if (_uid != uid) {
      _emit(
        DeviceSessionState(
          uid: _uid,
          registration: _state.registration,
          failure: const DeviceAccountMismatch(),
        ),
      );
      return Future.value(const SignOutPreconditionPending());
    }
    // La barrera se activa de forma síncrona, antes de esperar la cola.
    _signOutBarrier = true;
    final epoch = _epoch;
    return _unlinkInFlight ??= _enqueue<SignOutPreconditionResult>(() async {
      final result = await _unregisterDevice(uid);
      if (epoch == _epoch) _unlinkInFlight = null;
      switch (result) {
        case DeviceOk():
          return const SignOutPreconditionConfirmed();
        case DeviceSkipped():
          if (epoch == _epoch) _signOutBarrier = false;
          return const SignOutPreconditionNotApplicable();
        case DeviceError(:final failure):
          if (epoch == _epoch) {
            _signOutBarrier = false;
            _emit(
              DeviceSessionState(
                uid: _uid,
                registration: _state.registration,
                failure: failure,
              ),
            );
          }
          return const SignOutPreconditionPending();
      }
    });
  }

  @override
  Future<void> signOutCompleted() => _enqueue(_clearPendingSignOut.call);

  @override
  Future<bool> isAllowed(String uid) =>
      _enqueue(() => _checkSignInAllowed(uid));

  /// Libera la suscripción al token y el stream de cambios.
  Future<void> dispose() async {
    await _tokenSubscription?.cancel();
    await _changes.close();
  }

  void _applyRegistration(
    DeviceResult<DeviceRegistration> result, {
    required bool isRegistration,
  }) {
    switch (result) {
      case DeviceOk(:final value):
        _emit(DeviceSessionState(uid: _uid, registration: value));
      case DeviceSkipped():
        _emit(DeviceSessionState(uid: _uid, notApplicable: true));
      case DeviceError(:final failure):
        if (isRegistration) _registrationFailed = true;
        _emit(
          DeviceSessionState(
            uid: _uid,
            registration: _state.registration,
            failure: failure,
          ),
        );
    }
  }

  void _emit(DeviceSessionState next) {
    _state = next;
    if (!_changes.isClosed) _changes.add(next);
  }

  Future<T> _enqueue<T>(Future<T> Function() operation) {
    final run = _tail.then((_) => operation());
    _tail = run.then<void>((_) {}, onError: (Object _) {});
    return run;
  }
}
