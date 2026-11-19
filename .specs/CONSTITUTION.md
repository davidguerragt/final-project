# CONSTITUTION.md

## Visión y propósito del proyecto


---

## 1. Arquitectura General del Sistema
El sistema sigue una arquitectura desacoplada orientada a servicios y capacidades agénticas:
* **Cliente Móvil:** Aplicación multiplataforma en Flutter con arquitectura limpia (Clean Architecture).
* **Backend Core:** API REST/GraphQL y orquestador de agentes desarrollado en TypeScript.
* **Capa de Herramientas (MCP):** Model Context Protocol (MCP) utilizado para exponer contexto, bases de datos y herramientas externas de forma estandarizada al agente de IA.
* **Agente de IA:** Sistema autónomo capaz de razonar, planificar y ejecutar herramientas mediante MCP para resolver tareas del usuario.

---

## 2. Frontend Móvil (Dart & Flutter)

### 2.1. Stack y Versiones
* **Lenguaje:** Dart (Null Safety estricto activado).
* **Framework:** Flutter (última versión estable).
* **Gestión de Estado:** Riverpod (usando `riverpod_generator` y anotaciones `@riverpod`).
* **Navegación:** `go_router` con rutas fuertemente tipadas.
* **Inmutabilidad y Modelos:** `freezed` y `json_serializable` para DTOs y entidades.

### 2.2. Estructura de Carpetas (Feature-First)
```text
lib/
├── core/               # Configuración global, temas, errores, clientes HTTP, constantes
├── l10n/               # Archivos de internacionalización (.arb)
└── features/
    └── [feature_name]/
        ├── data/       # Repositorios impl, DataSources (API/Local), DTOs
        ├── domain/     # Entidades puras, Interfaces de Repositorios, Casos de Uso
        └── presentation/ # Widgets, Screens, Providers/Controllers
```

### 2.3. Reglas Estrictas de Flutter
* **PROHIBIDO** incluir lógica de negocio o llamadas HTTP dentro de los Widgets.
* Todos los componentes visuales deben soportar modo claro y oscuro (`ThemeData`) y evitar colores hardcodeados.
* Manejo de errores mediante programación funcional (`fpdart` con tipos `Either<Failure, Success>`).

---

## 3. Backend Core (TypeScript)

### 3.1. Stack y Estándares
* **Runtime:** Node.js (LTS) o Bun.
* **Lenguaje:** TypeScript con `"strict": true` en `tsconfig.json`.
* **Framework Web:** Fastify o NestJS (elegir uno y mantener consistencia; preferiblemente Fastify por rendimiento).
* **Validación de Esquemas:** `Zod` para validar todas las entradas HTTP, variables de entorno y respuestas de IA.

### 3.2. Estructura de Carpetas
```text
src/
├── config/             # Variables de entorno validadas con Zod
├── shared/             # Middlewares, manejo global de errores, utilidades
├── modules/            # Dominios de negocio (Controladores, Servicios, Repositorios)
├── ai/
│   ├── agent/          # Lógica de orquestación, prompts del sistema, memoria
│   └── mcp/            # Servidores y clientes Model Context Protocol
└── locales/            # Archivos JSON de traducción para respuestas del servidor/agente
```

### 3.3. Reglas Estrictas de TypeScript
* **PROHIBIDO** el uso del tipo `any`. Utilizar `unknown` con validación de Zod si el tipo es dinámico.
* Toda comunicación con la base de datos debe realizarse a través de un ORM tipado (ej. Prisma o Drizzle).
* Los endpoints deben retornar estructuras estandarizadas `{ success: boolean, data?: T, error?: ErrorDetail }`.

---

## 4. Agente de IA y Model Context Protocol (MCP)

### 4.1. Arquitectura del Agente
* **Orquestación:** El agente vive exclusivamente en el backend (nunca exponer API keys de LLMs en Flutter).
* **Salidas Estructuradas:** Todas las respuestas del LLM hacia el sistema deben forzarse mediante JSON Schema / Zod (`Structured Outputs`).
* **Streaming:** Las respuestas conversacionales hacia Flutter deben enviarse mediante Server-Sent Events (SSE) o WebSockets.

### 4.2. Implementación de MCP (Model Context Protocol)
* **Aislamiento:** Cada integración externa (Base de datos, Calendario, APIs de terceros) debe encapsularse como un **Servidor MCP** independiente utilizando `@modelcontextprotocol/sdk`.
* **Definición de Herramientas (`Tools`):**
  * Cada *Tool* debe tener un nombre en `snake_case`, una descripción clara para el LLM y un esquema de entrada validado con `Zod`.
  * Las herramientas de solo lectura deben exponerse como `Resources` cuando sea posible.
* **Seguridad (Human-in-the-loop):** Cualquier herramienta que realice acciones destructivas o mutaciones críticas (ej. borrar datos, realizar pagos) debe requerir confirmación explícita del usuario en la app móvil antes de ejecutarse.

---

## 5. Internacionalización (i18n) Full-Stack

### 5.1. Reglas en Flutter
* Uso oficial de `flutter_localizations` e `intl`.
* **PROHIBIDO** escribir textos visibles para el usuario directamente en el código (`Text("Hola")` es inválido).
* Todo texto debe provenir de archivos `.arb` (`app_es.arb`, `app_en.arb`, etc.).
* Las claves en `.arb` deben seguir el formato `camelCase` descriptivo por pantalla: `loginScreenWelcomeTitle`.

### 5.2. Reglas en Backend y Agente de IA
* El cliente Flutter debe enviar siempre el encabezado HTTP `Accept-Language` (ej. `es-ES`, `en-US`) en cada petición.
* **Mensajes del Sistema:** Los errores de API y notificaciones deben traducirse en el backend usando `i18next` basándose en el encabezado `Accept-Language`.
* **Comportamiento del Agente de IA:**
  * El *System Prompt* del agente debe inyectar dinámicamente el idioma del usuario: `"Responde siempre en el idioma correspondiente al código ISO: {{userLocale}}"`.
  * Si el usuario cambia de idioma a mitad de una conversación, el agente debe adaptarse inmediatamente en el siguiente turno.

---

## 6. Calidad, Testing y Flujo de Trabajo para IA

### 6.1. Pruebas Automatizadas
* **Flutter:** Tests unitarios para casos de uso y Riverpod providers; Widget tests para componentes críticos.
* **Backend/MCP:** Tests unitarios para cada MCP Tool simulando entradas válidas e inválidas.

### 6.2. Protocolo de Generación de Código (Para el Agente de Desarrollo)
Al recibir una nueva tarea o feature, debes seguir este orden:
1. **Definir Contrato:** Crear/actualizar los esquemas Zod (Backend) y modelos Freezed (Flutter).
2. **Definir Traducciones:** Agregar las claves necesarias en los archivos `.arb` y `locales/`.
3. **Implementar MCP/Backend:** Desarrollar la herramienta MCP, lógica del agente o endpoint.
4. **Implementar UI:** Construir los providers y pantallas en Flutter consumiendo el nuevo contrato.

### Validación de datos


### Pruebas y calidad de código


### Arquitectura de microservicios


### Principios no negociables


### Organización de código

### Rol de la IA

### Reglas de negocio estrictas

## Fases del desarrollo

### Fase 1 - Documentación de la definición
### Fase 2 - Generación de la aplicación móvil
### Fase 3 - Generación del backend de la aplicación móvil
### Fase 4 - Generación del servidor MCP del proyecto
### Fase 5 - Generación del agente de IA del proyecto

