# Uso del agente de IA mediante MCP

El agente está desplegado como funciones callable de Firebase en la región
`us-east4`. Utiliza Gemini en Vertex AI y las herramientas del servidor MCP
para consultar el backend. Las llamadas requieren que el usuario haya iniciado
sesión con Firebase Authentication.

## Preparación en Flutter

Si el proyecto cliente todavía no tiene Cloud Functions para Flutter, agrega
la dependencia:

```powershell
flutter pub add cloud_functions
```

Inicializa el cliente con la misma instancia de Firebase y región del backend:

```dart
import 'package:cloud_functions/cloud_functions.dart';

final functions = FirebaseFunctions.instanceFor(region: 'us-east4');
```

El SDK callable adjunta automáticamente el token del usuario autenticado. No
envíes tokens en el cuerpo de la solicitud ni los guardes en el código.

## Enviar un mensaje

Invoca `agentChat` con un mensaje de hasta 4.000 caracteres:

```dart
final response = await functions
    .httpsCallable('agentChat')
    .call(<String, dynamic>{
  'message': '¿Cuánto he gastado este mes?',
});

final data = Map<String, dynamic>.from(response.data as Map);
final reply = data['reply'] as String;
final pendingAction = data['pendingAction'];
```

La respuesta contiene:

- `reply`: respuesta del agente.
- `pendingAction`: `null` si no hay cambios propuestos; en caso contrario,
  incluye `id`, `toolName`, `arguments`, `description`, `expiresAt` y `status`.

El agente puede consultar estas herramientas MCP de solo lectura:
`auth_me`, `backend_health`, `users_get_profile`, `finance_list_accounts`,
`finance_get_account`, `finance_list_categories`,
`finance_list_transactions`, `budgets_list` y `notifications_list`.

## Aprobar o rechazar una acción

El agente nunca ejecuta cambios al proponerlos. Antes de aprobar, muestra al
usuario la descripción y los argumentos exactos de `pendingAction`; requiere
una acción explícita del usuario en la interfaz.

Para aprobar:

```dart
final action = Map<String, dynamic>.from(pendingAction as Map);
final approval = <String, dynamic>{'actionId': action['id']};

if (action['toolName'] == 'users_delete_account') {
  // Solicita que el usuario escriba literalmente esta frase.
  approval['deleteConfirmation'] = 'DELETE ACCOUNT';
}

final result = await functions
    .httpsCallable('agentApproveAction')
    .call(approval);
```

La eliminación de cuenta también requiere reautenticación reciente; la
confirmación escrita no sustituye ese requisito. Si el usuario no aprueba,
descarta la propuesta con:

```dart
await functions
    .httpsCallable('agentRejectAction')
    .call(<String, dynamic>{'actionId': action['id']});
```

Las propuestas caducan a los cinco minutos. Si `agentApproveAction` devuelve
`failed-precondition`, solicita una propuesta nueva. Si devuelve `unavailable`
con un resultado de ejecución desconocido, no reintentes automáticamente:
verifica primero el estado del backend para evitar duplicar una operación.

Las acciones que el agente puede proponer abarcan actualizaciones de perfil,
cuentas, categorías, transacciones, presupuestos y notificaciones. La
eliminación de cuenta conserva la confirmación y reautenticación exigidas por
el backend.

## Uso del servidor MCP directamente

El endpoint MCP Streamable HTTP es:

```text
https://us-east4-optio-77fd5.cloudfunctions.net/mcpService
```

Un cliente MCP debe enviar el Firebase ID token en
`Authorization: Bearer <Firebase ID token>` y seguir el protocolo MCP para
inicializar la sesión y listar o ejecutar herramientas. No expongas el token en
logs, URLs ni repositorios.

El registro de conversación conserva un resumen acotado por usuario en SQL
Connect, no el historial completo. Los registros de auditoría se escriben en
Cloud Logging sin incluir el mensaje ni los argumentos de las herramientas.
La eliminación de la cuenta también elimina ese resumen.

## Errores

Las funciones callable pueden devolver errores Firebase como
`unauthenticated`, `invalid-argument`, `failed-precondition`, `unavailable` o
`internal`. En Flutter se reciben como `FirebaseFunctionsException`; muestra
un mensaje claro y no presentes una operación como exitosa si hubo error.
