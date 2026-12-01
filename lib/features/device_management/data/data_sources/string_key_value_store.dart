import 'package:shared_preferences/shared_preferences.dart';

/// Almacén clave-valor de cadenas. Permite sustituir el plugin en las pruebas.
abstract interface class StringKeyValueStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> remove(String key);
}

/// Implementación con `SharedPreferencesAsync` (lecturas sin caché en memoria,
/// de modo que cada lectura refleja lo realmente persistido).
class SharedPreferencesStringStore implements StringKeyValueStore {
  SharedPreferencesStringStore([SharedPreferencesAsync? preferences])
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> read(String key) => _preferences.getString(key);

  @override
  Future<void> write(String key, String value) =>
      _preferences.setString(key, value);

  @override
  Future<void> remove(String key) => _preferences.remove(key);
}
