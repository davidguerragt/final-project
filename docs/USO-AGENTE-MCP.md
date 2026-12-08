# Uso del agente de IA y del servidor MCP

El agente está desplegado en Cloud Functions, región `us-east4`. Utiliza Gemini
en Vertex AI y consulta el backend a través del servidor MCP. Las tres
funciones HTTP requieren un Firebase ID token en
`Authorization: Bearer <token>`:

| Función | Método y cuerpo JSON | Resultado |
| --- | --- | --- |
| `agentChatHttp` | `POST {"message":"..."}` | `reply` y `pendingAction` opcional |
| `agentApproveActionHttp` | `POST {"actionId":"..."}` | Ejecuta la propuesta aprobada |
| `agentRejectActionHttp` | `POST {"actionId":"..."}` | Descarta la propuesta |

Las URLs usan el dominio de Cloud Functions:

```text
https://us-east4-optio-77fd5.cloudfunctions.net/agentChatHttp
https://us-east4-optio-77fd5.cloudfunctions.net/agentApproveActionHttp
https://us-east4-optio-77fd5.cloudfunctions.net/agentRejectActionHttp
```

## Enviar un mensaje desde Flutter

Si `http` aún no está declarado como dependencia:

```powershell
flutter pub add http
```

El SDK de Firebase Authentication obtiene o renueva el token al solicitarlo:

```dart
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

Future<Map<String, dynamic>> sendAgentMessage(String message) async {
  final token = await FirebaseAuth.instance.currentUser?.getIdToken();
  if (token == null) {
    throw StateError('El usuario debe iniciar sesión.');
  }

  final response = await http.post(
    Uri.parse(
      'https://us-east4-optio-77fd5.cloudfunctions.net/agentChatHttp',
    ),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
    body: jsonEncode({'message': message}),
  );
  final envelope = jsonDecode(response.body) as Map<String, dynamic>;
  if (response.statusCode < 200 || response.statusCode >= 300) {
    final error = envelope['error'] as Map<String, dynamic>?;
    throw StateError(error?['message'] as String? ?? 'Falló la solicitud.');
  }
  return envelope['data'] as Map<String, dynamic>;
}
```

`message` debe contener entre 1 y 4.000 caracteres. La respuesta incluye
`reply` y `pendingAction`. Esta última es `null` o un objeto con `id`,
`toolName`, `arguments`, `description`, `expiresAt` y `status`.

El agente puede consultar estas herramientas MCP de solo lectura:
`auth_me`, `backend_health`, `users_get_profile`, `finance_list_accounts`,
`finance_get_account`, `finance_list_categories`,
`finance_list_transactions`, `budgets_list` y `notifications_list`.

## Aprobar o rechazar cambios

El agente nunca ejecuta un cambio al proponerlo. Antes de aprobar, muestra al
usuario la descripción y los argumentos exactos de `pendingAction` y requiere
una acción explícita en la interfaz.

Para aprobar, envía `{"actionId":"<id>"}` a `agentApproveActionHttp`. Para
`users_delete_account`, el usuario además debe escribir literalmente
`DELETE ACCOUNT`; el backend requiere también reautenticación reciente.

Para rechazar, envía el mismo `actionId` a `agentRejectActionHttp`. Las propuestas
caducan en cinco minutos. Ante `FAILED_PRECONDITION`, solicita una propuesta
nueva. Ante `UNAVAILABLE` con resultado desconocido, no reintentes
automáticamente; comprueba el estado del backend para evitar duplicar una
operación.

Las propuestas pueden modificar perfil, cuentas, categorías, transacciones,
presupuestos o el estado de lectura de notificaciones. Las operaciones de
eliminación conservan las validaciones del backend.

## Conectar el servidor MCP a Gemini CLI

Gemini CLI puede conectar directamente el servidor MCP Streamable HTTP:

```text
https://us-east4-optio-77fd5.cloudfunctions.net/mcpService
```

En `%USERPROFILE%\.gemini\settings.json`, agrega el servidor bajo `mcpServers`:

```json
{
  "mcpServers": {
    "optio-backend": {
      "httpUrl": "https://us-east4-optio-77fd5.cloudfunctions.net/mcpService",
      "headers": {
        "Authorization": "Bearer ${OPTIO_FIREBASE_ID_TOKEN}"
      },
      "timeout": 30000,
      "trust": false
    }
  }
}
```

En PowerShell, establece `OPTIO_FIREBASE_ID_TOKEN` con el ID token recién
obtenido de una sesión autenticada de la aplicación y luego inicia `gemini` en
esa misma consola:

```powershell
$env:OPTIO_FIREBASE_ID_TOKEN = '<Firebase ID token vigente>'
gemini
```

En Gemini CLI usa `/mcp` para comprobar la conexión y las herramientas. Los ID
tokens de Firebase duran una hora; renueva la variable y reinicia Gemini CLI
cuando expire. No guardes el token en `settings.json`, repositorios ni logs.

## Conectar el Firebase MCP server a VS Code y Copilot

El archivo `.vscode/mcp.json` configura el servidor oficial de Firebase MCP
usando Firebase CLI. Requiere Node.js y npm. Inicia sesión en Firebase CLI
desde PowerShell:

```powershell
npx -y firebase-tools@latest login
```

Después, reinicia el servidor `firebase` en **Chat: Open Customizations** >
**MCP Servers** o vuelve a abrir el workspace. El servidor usa las credenciales
de Firebase CLI de tu usuario, no el ID token de la aplicación. La configuración
limita las herramientas a Authentication, Data Connect y Cloud Functions,
además de las herramientas principales que Firebase MCP siempre habilita.

Para comprobar la conexión, pide a Copilot que use `firebase_get_environment` o
`firebase_list_projects`. Selecciona el proyecto correcto antes de realizar
operaciones; Firebase MCP también expone herramientas que pueden modificar
recursos o desplegar servicios, así que revisa las herramientas y confirma
cuidadosamente cualquier operación de escritura o despliegue.

## Gemini web y móvil

La opción **Connected Apps** de Gemini Apps requiere autenticación OAuth 2.1
para una conexión MCP personalizada. El servidor de este proyecto actualmente
valida Firebase ID tokens y no implementa OAuth ni Dynamic Client Registration,
por lo que no se puede conectar directamente desde Gemini Apps. Para ese
producto se requiere añadir un proveedor OAuth compatible.

El servicio MCP conserva autenticación Firebase y aplica las comprobaciones de
propiedad del backend. El resumen de conversación se guarda por usuario en SQL
Connect; no se almacena el historial completo. Los eventos de auditoría van a
Cloud Logging sin el texto de conversación ni los argumentos de herramientas.
