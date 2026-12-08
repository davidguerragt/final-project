# Final Project

Flutter mobile client for Final Project. The initial app uses a feature-first
Clean Architecture layout, Riverpod for state management, `go_router` for
navigation, Freezed for immutable models, and Firebase Authentication.
At startup, an animated Optio splash screen waits for session restoration
before routing to sign-in or the authenticated home screen.

## Requirements

- Flutter stable and Dart 3.11 or newer
- Android Studio or Xcode for the corresponding mobile platform
- A Firebase project with Email/Password authentication enabled

## Install and run

```powershell
flutter pub get
dart run build_runner build
flutter gen-l10n
flutter test
flutter run
```

Without Firebase settings the app still starts and the authentication screens
remain available, but requests return a configuration error. Supply the public
Firebase app options at build time:

```powershell
flutter run `
  --dart-define=FIREBASE_API_KEY=AIzaSyCbmyGtYE7kmB9nPlR8Xw8IzpMlqUZumjU `
  --dart-define=FIREBASE_PROJECT_ID=optio-77fd5 `
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=299647568567 `
  --dart-define=FIREBASE_ANDROID_APP_ID=299647568567:android:2f2d4ac8cfa859a5d6db32
```

Replace each placeholder with the matching value from your Firebase Android
app configuration. The iOS app ID is only needed when running on iOS.

These Firebase client settings are not service-account credentials; never put
private keys or service-account files in the Flutter app.

## Project layout

```text
lib/
  core/             # App configuration, Firebase bootstrap, routing and theme
  features/dashboard/
    presentation/   # Financial overview and budget alerts
  features/auth/
    data/           # Firebase adapter
    domain/         # Auth contract, user entity and input validation
    presentation/   # Screens, widgets and Riverpod providers
  features/finance/
    data/            # Cloud repository and one-time legacy cache migration
    domain/          # Accounts, categories, transactions and budgets
    presentation/    # Finance screens, forms and providers
  l10n/             # Spanish and English ARB translations
test/               # Widget and unit tests
```

Account, category, transaction, and budget records are stored in the
authenticated Cloud Functions backend and scoped to the signed-in user. The app
does not create or update finance records locally and requires an available
backend for reads and writes. On first startup, legacy local records are
uploaded before the local finance cache is cleared; if migration cannot finish,
the cache is retained and the app reports the error rather than losing data.

## Firebase Functions backend

The REST backend lives in `functions/` and verifies Firebase ID tokens before
serving the `/v1` endpoints. Its data access uses the Firebase SQL Connect
Admin SDK; the service and Cloud SQL instance are configured in
`dataconnect/dataconnect.yaml`. The backend does not use a `DATABASE_URL`
secret or a direct PostgreSQL client.

The same backend is available as an authenticated MCP Streamable HTTP server:

```text
https://us-east4-optio-77fd5.cloudfunctions.net/mcpService
```

It exposes tools for authenticated identity and profile management; account,
category, transaction, and budget operations; notifications; and service
health. Each tool delegates to the existing backend route, preserving Firebase
authentication, per-user ownership checks, validation, and error handling.
Clients must send `Authorization: Bearer <Firebase ID token>` with each MCP
request. Do not store a long-lived token in source control. Deleting a user
still requires recent authentication and the exact `DELETE ACCOUNT`
confirmation.

The MCP endpoint accepts the Cloud Functions hostname for the active project
and region. Set `MCP_ALLOWED_HOSTNAMES` to a comma-separated hostname allowlist
when using a custom domain. Browser-originated requests are denied by default;
set `MCP_ALLOWED_ORIGINS` to a comma-separated hostname allowlist if a browser
MCP client is required. Requests without an `Origin` header are supported.

The Flutter app builds its Functions URLs from `FIREBASE_PROJECT_ID` and uses
the `us-east4` region. Deploy SQL Connect and Functions before testing remote
access; without a deployed backend, finance records cannot be read or changed.

After changing `dataconnect/schema/schema.gql` or the connector operations,
regenerate the local Admin SDK from the repository root:

```powershell
firebase dataconnect:sdk:generate --service optio-77fd5-service --location us-east4
```

Validate the Functions code locally with:

```powershell
npm --prefix functions run build
npm --prefix functions test
```

Deploy SQL Connect before the Functions so the generated operations exist when
the backend starts:

```powershell
firebase deploy --only dataconnect --project optio-77fd5
firebase deploy --only functions --project optio-77fd5
```

Review the SQL Connect schema migration prompt before accepting it. Do not use
`--force` to bypass the migration review.

## MCP y agente de IA en Firebase

El agente se expone como funciones callable autenticadas por Firebase:

- `agentChat`: consulta datos mediante las herramientas MCP de solo lectura y
  devuelve propuestas de cambios sin ejecutarlas.
- `agentApproveAction`: ejecuta una propuesta después de que el usuario la
  apruebe explícitamente.
- `agentRejectAction`: descarta una propuesta pendiente.

El modelo usa Gemini 3.5 Flash mediante Vertex AI y la identidad de servicio de
Cloud Functions. Habilita la API de Vertex AI y asigna el rol
`roles/aiplatform.user` a la cuenta de servicio de ejecución antes de invocar el
agente. Cloud Functions y Vertex AI pueden generar cargos según el uso.

El agente conserva un resumen acotado por usuario en SQL Connect. No almacena
mensajes completos ni usa datos para entrenar modelos. Las acciones pendientes
caducan en cinco minutos; la eliminación de cuenta requiere además escribir
`DELETE ACCOUNT` y cumplir la reautenticación reciente que exige el backend.
Los eventos de auditoría omiten el texto de conversación y los argumentos de
las herramientas, y se registran en Cloud Logging.

Consulta la guía de [uso del agente y sus funciones callable](./docs/USO-AGENTE-MCP.md)
para integrar el agente en Flutter o conectar otro cliente MCP.

Genera el SDK después de modificar el esquema:

```powershell
firebase dataconnect:sdk:generate --service optio-77fd5-service --location us-east4 --project optio-77fd5
```

Valida y despliega desde la raíz del repositorio:

```powershell
npm --prefix functions run build
npm --prefix functions test
firebase deploy --only dataconnect --project optio-77fd5
firebase deploy --only functions:mcpService,functions:agentChat,functions:agentApproveAction,functions:agentRejectAction --project optio-77fd5
```

Revisa y acepta solamente la migración aditiva de SQL Connect. No uses
`--force` para omitir la revisión.

# Agent Functions deploying

firebase deploy --only functions:mcpService,functions:agentChat,functions:agentApproveAction,functions:agentRejectAction --project optio-77fd5

firebase deploy --only functions:mcpService,functions:agentChat,functions:agentApproveAction,functions:agentRejectAction --project optio-77fd5