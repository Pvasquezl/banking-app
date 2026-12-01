/// Validación del formato UUID usado como `deviceId`.
final RegExp _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

/// Whether [value] tiene formato de UUID.
bool isValidDeviceId(String value) => _uuidPattern.hasMatch(value);
