# Contrato compartido — Device Management API

**Versión:** 1.0  
**Estado:** acuerdos confirmados y contrastados con el backend existente.  
**Consumidores:** aplicaciones cliente autenticadas y backend Firebase.

## 1. Objetivo y alcance

Definir un contrato común para registrar instalaciones, identificar su condición
de principal o secundaria, cambiar el dispositivo principal y desasociar una
instalación antes del cierre de sesión.

Este contrato es autocontenido. No prescribe la arquitectura, las dependencias,
el almacenamiento local ni los componentes de interfaz de ningún repositorio.
Las implementaciones cliente y servidor deben respetar los mismos nombres,
estructuras, reglas y errores descritos aquí.

Las únicas operaciones públicas de este contrato son:

1. `registerOrCheckDevice`.
2. `setPrimaryDevice`.
3. `unregisterDevice`.

La actualización del token FCM se realiza mediante `registerOrCheckDevice`.
No se define una operación adicional para tokens, consulta pasiva de estado,
listado de dispositivos ni envío de notificaciones desde el cliente.

## 2. Comunicación y autenticación

- Mecanismo: Firebase HTTPS Callable Functions v2.
- Todas las operaciones requieren Firebase Authentication.
- El servidor obtiene exclusivamente la identidad de `request.auth.uid`.
- El cliente no debe incluir `uid`, `ownerUid` ni otra identidad en los datos.
- El SDK Callable gestiona el contexto de autenticación y las envolturas del
  protocolo. Los ejemplos de solicitudes son el objeto de datos de la llamada;
  los de respuestas son el resultado de aplicación, no una envoltura HTTP.
- Los fallos se comunican como errores Callable, no como una respuesta exitosa
  con `success: false`.
- El proyecto y la región se configuran para el entorno de despliegue acordado.
  Este contrato no fija URLs HTTP ni credenciales.
- No se permite asumir acceso directo del cliente a Firestore para administrar
  o consultar esta información.

La comprobación de autenticación precede a la validación del contenido: una
solicitud sin identidad se rechaza con `unauthenticated`, aunque sus datos
tampoco sean válidos.

## 3. Modelo conceptual e invariantes

### 3.1. Instalación y `deviceId`

`deviceId` es un UUID válido que identifica lógicamente una instalación de la
aplicación. Debe generarse una vez, persistirse localmente y reutilizarse entre
sesiones y cuentas de esa instalación.

- No es un UID de Firebase Authentication.
- No es el token FCM ni debe cambiar cuando este se renueve.
- Debe conservarse después del logout, incluso cuando la desasociación finalice
  correctamente.
- No es una prueba criptográfica de identidad física ni de posesión de hardware.
  Conocer un identificador no sustituye la autenticación ni la autorización.

Una instalación solo puede estar asociada a una cuenta a la vez. No se permite
transferirla automáticamente a otra cuenta ni reclamarla porque parezca
abandonada.

### 3.2. Asociación consistente

Una asociación registrada requiere dos registros concordantes:

1. El registro del dispositivo dentro de la cuenta autenticada.
2. La asociación global de la instalación con esa misma cuenta.

La ausencia de ambos registros permite un registro nuevo. La presencia de solo
uno, cuando se espera una asociación existente, es un estado inconsistente y no
autoriza reconstruir automáticamente el registro faltante.

El contrato no permite obtener el UID de otra cuenta, sus tokens ni sus
documentos de dispositivo.

### 3.3. Dispositivo principal

Cada usuario tiene como máximo un dispositivo principal. La referencia
`primaryDeviceId` es la única fuente de verdad; no se mantiene una condición
independiente de principal por cada dispositivo.

Un principal válido requiere:

- Una referencia principal existente y no nula.
- Un dispositivo referenciado que exista dentro de la cuenta y esté activo.
- Una asociación global correspondiente a esa misma cuenta.

Si no hay principal, la referencia es `null`. Una referencia a un dispositivo
inexistente, inactivo o con asociación global inválida no identifica un
principal válido.

Un principal puede no tener token FCM. La ausencia de token, por sí sola, no lo
convierte en un principal inválido ni autoriza promover un secundario.

### 3.4. Consistencia y confirmación

Los cambios de asociación, el registro y reactivación, la selección del
principal y la desasociación se realizan atómicamente mediante transacciones de
Firestore. Todas las lecturas necesarias preceden a las escrituras.

Las respuestas exitosas se devuelven únicamente después de confirmar la
operación. Un error no debe presentarse al usuario como un cambio confirmado.

Las respuestas describen el estado observado al confirmar esa solicitud. No
constituyen una reserva permanente: otra operación posterior puede cambiar el
principal o desasociar el dispositivo.

## 4. Tipos y validación de solicitudes

Cada solicitud debe ser un objeto JSON con exactamente los campos permitidos
por la operación. Se rechazan estructuras inesperadas y campos adicionales.

| Campo | Tipo | Restricción |
| --- | --- | --- |
| `deviceId` | string | UUID válido; obligatorio en las tres operaciones. |
| `platform` | string | Obligatorio solo en `registerOrCheckDevice`; uno de `android`, `ios`, `web`, `macos`, `windows`. |
| `fcmToken` | string opcional | Admitido solo en `registerOrCheckDevice`; no vacío y con al menos un carácter que no sea espacio en blanco. |

`fcmToken: null`, una cadena vacía o compuesta únicamente por espacios no
equivalen a omitir el token y deben rechazarse con `invalid-argument`.

No se admiten campos como `isPrimary`, `isActive`, `primaryDeviceId`, `uid`,
`ownerUid`, marcas de tiempo ni indicadores de confirmación en las solicitudes.

## 5. `registerOrCheckDevice`

### 5.1. Responsabilidad

Registrar o actualizar la instalación autenticada, reactivarla si corresponde,
sincronizar opcionalmente su token FCM y determinar si es principal o secundaria.
No es una consulta de solo lectura.

Debe utilizarse después de iniciar o restaurar una sesión autenticada que
requiera registrar o sincronizar la instalación y cuando haya un token FCM nuevo
que sincronizar. No es necesario disponer de token para registrar el dispositivo.

### 5.2. Solicitud

| Parámetro | Obligatorio |
| --- | --- |
| `deviceId` | Sí |
| `platform` | Sí, también en renovaciones del token. |
| `fcmToken` | No |

Con token:

```json
{
  "deviceId": "f47ac10b-58cc-4372-a567-0e02b2c3d479",
  "platform": "android",
  "fcmToken": "example-fcm-token"
}
```

Sin token disponible:

```json
{
  "deviceId": "f47ac10b-58cc-4372-a567-0e02b2c3d479",
  "platform": "android"
}
```

### 5.3. Reglas de asociación, actualización y reactivación

1. Verificar autenticación y validar los datos.
2. Si la asociación global pertenece a otra cuenta, rechazar la solicitud con
   `failed-precondition` y `details.reason = DEVICE_ALREADY_ASSOCIATED`.
3. Si no existen el registro global ni el dispositivo del usuario, crear la
   asociación para el usuario autenticado.
4. Si ambos existen y corresponden a ese usuario, actualizar el registro.
5. Si existe solo uno de los dos registros, rechazar con `failed-precondition`.
   En particular, una asociación global del usuario sin su registro de
   dispositivo es una inconsistencia, no una autorización para reconstruirlo.
6. El dispositivo registrado o actualizado queda con `isActive = true`.
7. Actualizar `updatedAt` y `lastSeenAt` con tiempos del servidor. En un registro
   existente se conserva su fecha de creación.
8. Reemplazar el token almacenado únicamente cuando se proporciona `fcmToken`.
   Si se omite, conservar el existente; no borrarlo ni reemplazarlo por vacío.
9. Resolver el principal con las reglas de la sección siguiente.

Si el dispositivo existente estaba inactivo y los dos registros son
consistentes y pertenecen al usuario, esta misma operación lo **reactiva**.
La reactivación actualiza su actividad, conserva o reemplaza el token según la
solicitud y evalúa nuevamente la selección del principal.

La excepción de reactivación pertenece a esta operación. No permite reclamar
instalaciones ajenas ni reconstruir asociaciones inconsistentes.

### 5.4. Selección del principal

| Estado al procesar la solicitud | Resultado |
| --- | --- |
| Primer dispositivo, sin principal válido | El dispositivo que se registra queda principal. |
| No existe principal válido, aunque haya secundarios | El dispositivo que realiza esta llamada queda principal. |
| El dispositivo que llama ya es el principal válido | Conserva esa condición. |
| Existe otro dispositivo principal válido | El dispositivo que llama queda secundario; se requiere confirmación para sustituir al principal. |

La recuperación de principal se aplica tanto a instalaciones nuevas como a
secundarios que vuelvan a invocar la operación. No es una promoción en segundo
plano ni ocurre como efecto de `unregisterDevice`.

Con un principal válido, actualizar un token no cambia la selección. Cuando no
hay principal válido, una llamada usada para sincronizar un token sigue siendo
una llamada de registro y aplica la regla de recuperación anterior.

### 5.5. Respuestas

Principal:

```json
{
  "success": true,
  "deviceId": "f47ac10b-58cc-4372-a567-0e02b2c3d479",
  "isPrimary": true,
  "requiresPrimaryConfirmation": false
}
```

Secundario:

```json
{
  "success": true,
  "deviceId": "f47ac10b-58cc-4372-a567-0e02b2c3d479",
  "isPrimary": false,
  "requiresPrimaryConfirmation": true
}
```

Los cuatro campos son obligatorios. Las únicas combinaciones de indicadores
son las dos mostradas. No se devuelve el identificador de otro principal ni
ningún token FCM.

`requiresPrimaryConfirmation: true` significa que el cliente debe solicitar
consentimiento antes de llamar a `setPrimaryDevice`. El usuario puede rechazarlo
y continuar utilizando la aplicación como secundario. El rechazo no requiere
otra llamada ni desasocia el dispositivo.

### 5.6. Idempotencia

Repetir una solicitud válida para la misma asociación no crea dispositivos
duplicados ni cambia su propietario. Sí puede actualizar actividad, plataforma
y el token proporcionado.

No se garantiza una respuesta idéntica entre repeticiones: el estado del
principal puede haber cambiado y debe evaluarse en cada solicitud. Una
repetición puede recuperar un principal que dejó de ser válido.

## 6. `setPrimaryDevice`

### 6.1. Responsabilidad y consentimiento

Establecer el dispositivo solicitado como principal de la cuenta autenticada.
El cliente debe enviar el identificador de su instalación y ejecutar la llamada
solo después del consentimiento explícito del usuario cuando sustituya a un
principal válido.

No existe un parámetro de confirmación ni una prueba criptográfica de que la
llamada provenga del hardware identificado. El servidor valida autenticación,
propiedad y estado independientemente de cualquier comprobación previa del
cliente; el cliente es responsable de obtener el consentimiento.

### 6.2. Solicitud

```json
{
  "deviceId": "f47ac10b-58cc-4372-a567-0e02b2c3d479"
}
```

### 6.3. Reglas y prioridad de errores

1. Verificar autenticación y validar el UUID.
2. Si existe asociación global con otra cuenta, devolver `permission-denied`,
   incluso si no existe un registro de dispositivo para el usuario que llama.
3. Si no existe el dispositivo del usuario y no se aplicó el rechazo anterior,
   devolver `not-found`.
4. Si el dispositivo existe pero falta su asociación global, devolver
   `failed-precondition`.
5. Si el dispositivo está inactivo, devolver `failed-precondition`; esta
   operación no lo reactiva.
6. Si está activo y asociado correctamente, establecerlo como principal de
   manera atómica. No es necesario un token FCM.
7. Si ya era principal, devolver éxito sin cambios innecesarios.

### 6.4. Respuesta

```json
{
  "success": true,
  "deviceId": "f47ac10b-58cc-4372-a567-0e02b2c3d479",
  "isPrimary": true
}
```

Los tres campos son obligatorios. El cliente solo debe dar por confirmado el
cambio después de recibir esta respuesta.

### 6.5. Idempotencia y concurrencia

Repetir la selección del principal actual es exitoso y no requiere una nueva
escritura. No se crean asociaciones como efecto de esta operación.

Si otro dispositivo cambia el principal mientras un diálogo de confirmación
está abierto, aceptar y ejecutar esta llamada selecciona el dispositivo
solicitado sobre el estado vigente al confirmar la operación.

No hay un parámetro de versión ni una condición sobre el principal anterior.
Las selecciones concurrentes se serializan: el estado resultante corresponde
al orden de confirmación de las operaciones y mantiene una sola referencia
principal. No se garantiza que un dispositivo siga siendo principal después de
otra selección posterior.

## 7. `unregisterDevice`

### 7.1. Responsabilidad

Desasociar la instalación del usuario autenticado y liberarla para una
asociación posterior. Debe invocarse antes de cerrar esa sesión.

### 7.2. Solicitud

```json
{
  "deviceId": "f47ac10b-58cc-4372-a567-0e02b2c3d479"
}
```

### 7.3. Reglas y prioridad de errores

1. Verificar autenticación y validar el UUID.
2. Si la asociación global pertenece a otra cuenta, devolver
   `permission-denied`. No eliminar registros ni revelar la otra identidad.
3. Si existen los dos registros y corresponden al usuario autenticado,
   eliminarlos atómicamente. Esto elimina también el token almacenado dentro
   del registro de dispositivo.
4. La eliminación está permitida tanto para un dispositivo activo como para
   uno inactivo, siempre que su asociación sea consistente.
5. Si la referencia principal apuntaba al dispositivo eliminado, establecer
   `primaryDeviceId = null`. Si apuntaba a otro, conservarla.
6. No promover automáticamente ningún secundario.
7. Si ambos registros ya están ausentes y la referencia principal no apunta
   al dispositivo, responder exitosamente sin realizar cambios.
8. Si falta uno de los registros, o si ambos faltan pero la referencia principal
   todavía apunta al dispositivo, devolver `failed-precondition`. No informar
   una desasociación exitosa ni reconstruir registros.

La condición de inactivo no produce un rechazo en esta operación. La
desasociación elimina la asociación; no constituye una reactivación.

### 7.4. Respuesta

```json
{
  "success": true
}
```

No se devuelve un reemplazo de principal, un token ni información sobre otras
cuentas.

### 7.5. Idempotencia y cierre de sesión

Una repetición es exitosa solamente si se cumple el estado consistente de
desasociación descrito en la regla 7. Si otra cuenta adquirió la instalación
entre solicitudes, la llamada de la identidad anterior debe fallar con
`permission-denied`, sin afectar a la nueva cuenta.

El orden obligatorio es:

1. Invocar `unregisterDevice` mientras la identidad anterior siga autenticada.
2. Esperar una respuesta con `success: true`.
3. Cerrar la sesión de Firebase Authentication.
4. Conservar el mismo `deviceId` local.

Ante un fallo o una respuesta no confirmada, no presentar el logout como
exitoso ni permitir asociar otra cuenta a la instalación pendiente. Conservar
el identificador y reintentar con la identidad anterior. Si ya no se dispone de
esa identidad, este contrato no autoriza reclamar la instalación desde otra
cuenta ni define un mecanismo administrativo de recuperación.

## 8. Errores Callable

### 8.1. Catálogo cerrado

| Código | Cuándo aplica | `details.reason` |
| --- | --- | --- |
| `unauthenticated` | Cualquier operación sin identidad autenticada. | No definido. |
| `invalid-argument` | Datos inválidos, tipos incorrectos, campos faltantes o adicionales. | No definido. |
| `failed-precondition` | Registro de una instalación asociada a otra cuenta. | `DEVICE_ALREADY_ASSOCIATED` |
| `failed-precondition` | Asociación ausente/inconsistente donde se requiere una asociación existente; referencia residual incompatible con una desasociación repetida. | No definido. |
| `failed-precondition` | `setPrimaryDevice` sobre un dispositivo inactivo. | No definido. |
| `permission-denied` | `setPrimaryDevice` o `unregisterDevice` sobre una instalación asociada a otra cuenta. | No definido. |
| `not-found` | `setPrimaryDevice` cuando no existe el dispositivo, salvo que corresponda primero el rechazo por propiedad ajena. | No definido. |
| `unavailable` | Servicio temporalmente no disponible; incluye fallos temporales, plazos agotados y conflictos transaccionales que no se resolvieron tras los reintentos del servidor. | No definido. |
| `internal` | Fallo interno inesperado. | No definido. |

La ausencia de ambos registros en un registro nuevo y la desasociación repetida
consistente son excepciones exitosas expresamente definidas; no deben
clasificarse como asociación ausente incompatible.

`DEVICE_ALREADY_ASSOCIATED` es el único valor de `details.reason` acordado.
Cuando una situación no tiene razón definida, no agregar una ni depender de su
presencia. No deben introducirse otros códigos de aplicación o razones sin
acuerdo explícito entre ambos repositorios.

Los errores no contienen tokens, UID de otras cuentas, documentos completos,
trazas ni detalles de los servicios internos. Los textos de `message` son
informativos: el cliente debe decidir por `code` y, únicamente cuando esté
definido, por `details.reason`, no mediante comparación de mensajes.

### 8.2. Ejemplos normalizados

Estos objetos ilustran las propiedades relevantes del error entregado por el
SDK Callable. No son respuestas de éxito ni nuevas envolturas que el cliente
deba enviar. Los textos son ilustrativos, no identificadores del contrato.

Instalación ajena durante el registro:

```json
{
  "code": "failed-precondition",
  "message": "Installation is already associated.",
  "details": {
    "reason": "DEVICE_ALREADY_ASSOCIATED"
  }
}
```

Intento de seleccionar o desasociar una instalación ajena:

```json
{
  "code": "permission-denied",
  "message": "Device access denied."
}
```

Intento de seleccionar un dispositivo inexistente:

```json
{
  "code": "not-found",
  "message": "Device not found."
}
```

### 8.3. Interpretación y reintentos

- `unauthenticated`: recuperar una identidad válida antes de repetir. No
  cambiar silenciosamente a otra cuenta para completar una desasociación.
- `invalid-argument`: corregir la solicitud; no repetir indefinidamente los
  mismos datos inválidos.
- `failed-precondition` con `DEVICE_ALREADY_ASSOCIATED`: no reclamar la
  instalación ni generar otro identificador para eludir su asociación.
- `failed-precondition` sin razón: no asumir que es un conflicto con otra
  cuenta. Evaluar el estado y la operación; no reconstruir registros desde el
  cliente. El rechazo de una selección por inactividad no impide que un
  registro consistente pueda reactivarse mediante `registerOrCheckDevice`.
- `permission-denied`: no repetir como intento de apropiación ni tratar la
  acción como completada.
- `not-found`: no dar por realizado el cambio de principal; no existe un
  dispositivo seleccionable para esa solicitud.
- `unavailable`: admite reintentos controlados con espera y sin solicitudes
  concurrentes duplicadas para la misma intención.
- `internal`: no asumir éxito ni clasificarlo como conflicto de asociación;
  permitir recuperación controlada y diagnóstico sin exponer datos sensibles.

Si se pierde una respuesta, no puede inferirse que la operación no se confirmó.
Los reintentos deben respetar la idempotencia descrita para cada operación y la
identidad original. Este contrato no incorpora claves de idempotencia ni
garantiza reproducción exacta de respuestas anteriores.

## 9. Concurrencia e integridad entre operaciones

- Dos registros iniciales simultáneos de una cuenta no pueden producir dos
  principales. Uno queda principal y el otro observa el estado actualizado y
  queda secundario.
- Dos cuentas que reclaman simultáneamente una instalación no pueden obtener
  ambas la asociación. Solo una puede registrarla; la otra recibe el rechazo
  acordado.
- Los cambios de principal concurrentes mantienen una sola referencia.
- Registrar un secundario con un principal válido nunca equivale a aceptar un
  cambio pendiente en la interfaz.
- Una actualización de token no representa por sí misma una selección de
  principal. La excepción de recuperación se evalúa cuando no hay uno válido.
- El resultado de una solicitud anterior no sustituye la autorización ni la
  validación de las solicitudes posteriores.

## 10. Token FCM y notificaciones

- `deviceId` y el token FCM tienen ciclos de vida independientes.
- Disponer de token o de permiso de notificaciones no significa ser principal.
- Un dispositivo puede registrarse y ser principal sin token.
- Renovar el token no debe generar una instalación nueva. Debe sincronizarse
  mediante `registerOrCheckDevice`, incluyendo también `deviceId` y `platform`.
- Omitir el token conserva el almacenado; este contrato no define una solicitud
  para borrarlo sin desasociar el dispositivo.
- Las notificaciones se dirigen exclusivamente al token del principal válido.
  Sin principal válido o sin token de ese principal, no se envían.
- No existe fallback a secundarios, aunque tengan tokens válidos.
- Un rechazo permanente del token puede limpiarlo sin eliminar la asociación,
  desactivar el dispositivo ni cambiar el principal. La limpieza no debe borrar
  un token renovado mientras se procesaba el envío anterior.
- Los fallos temporales de envío no autorizan eliminar tokens.
- Los errores de notificaciones no invalidan operaciones de negocio ya
  confirmadas.
- El cliente recibe notificaciones; no decide destinatarios ni envía
  notificaciones directamente mediante estas operaciones.
- No se deben incluir datos financieros sensibles en las notificaciones.

Este contrato no define un esquema de payload push, enlaces de navegación ni
una garantía de entrega. Esos aspectos no pueden inferirse de las respuestas de
Device Management.

## 11. Aclaraciones finales y conformidad

Los siguientes puntos precisan las formulaciones generales de la especificación
funcional y forman parte de los acuerdos de este contrato:

1. La prohibición de promoción automática de secundarios se refiere a no
   sustituir un principal válido sin consentimiento y a no promover durante
   la desasociación. No impide recuperar un principal mediante una llamada de
   registro cuando no existe uno válido.
2. La regla de error por inactividad es específica de `setPrimaryDevice`.
   `registerOrCheckDevice` reactiva asociaciones consistentes y
   `unregisterDevice` permite eliminarlas incluso si están inactivas.
3. Una asociación global del usuario sin el registro correspondiente de
   dispositivo es una inconsistencia, no un registro nuevo.
4. La desasociación repetida solo es exitosa si faltan ambos registros y la
   referencia principal no apunta al dispositivo.
5. No se añaden razones de error distintas de `DEVICE_ALREADY_ASSOCIATED`.

El contrato se ha contrastado con las tres Callable, sus validaciones y
servicios y el servicio de notificaciones existentes. Con las aclaraciones
anteriores, no se identifican discrepancias funcionales pendientes entre los
acuerdos y esa implementación.

La recuperación administrativa de instalaciones abandonadas, las políticas de
expiración y nuevas operaciones quedan fuera de esta versión. Los detalles de
despliegue por entorno y un eventual contrato de contenido push se coordinan
por separado; su ausencia no agrega parámetros ni comportamientos a esta API.
