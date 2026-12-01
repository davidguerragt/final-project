# CONSTITUTION.md

## Visión y propósito del proyecto


El proyecto tiene como objetivo principal desarrollar un sistema modular y escalable que integre un frontend móvil, un backend robusto y un agente de IA capaz de interactuar con diversas herramientas externas mediante el Model Context Protocol (MCP). Se busca garantizar la calidad del código, la seguridad y la internacionalización full-stack desde el inicio del desarrollo.

## 1. Arquitectura General del Sistema
El sistema sigue una arquitectura desacoplada orientada a servicios y capacidades agénticas:
* **Cliente Móvil:** Aplicación multiplataforma en Flutter con arquitectura limpia (Clean Architecture).
* **Modelo Offline First:** Estrategia de manejo de datos que prioriza el almacenamiento local y sincroniza con el backend cuando hay conectividad disponible.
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

### 2.4. Validación y Manejo de Errores
* Todas las entradas del usuario deben ser validadas antes de ser procesadas.
* Los errores deben ser manejados de manera centralizada y mostrados al usuario de forma amigable.
* Se debe utilizar `fpdart` para encapsular resultados y errores, evitando excepciones no controladas.

### 2.5. Internacionalización

* Utilizar archivos `.arb` para definir las cadenas de texto en diferentes idiomas.
* Configurar `flutter_localizations` y `intl` para soportar múltiples idiomas.
* Evitar hardcodear textos dentro de los Widgets; siempre utilizar las claves definidas en los archivos de internacionalización.

### 2.6. Testing

* Se deben escribir pruebas unitarias para todos los casos de uso y lógica de negocio.
* Se deben escribir pruebas de integración para los repositorios y controladores.
* Se recomienda el uso de `flutter_test` y `mocktail` para mocks y pruebas.

### 2.7. Buenas Prácticas de Desarrollo
* Seguir el principio de responsabilidad única en todos los componentes.
* Mantener los Widgets lo más puros posible, delegando la lógica de negocio a los Providers/Controllers.
* Evitar el uso de `BuildContext` fuera de los Widgets.
* Documentar todas las funciones públicas y clases con comentarios claros.
* Utilizar `const` siempre que sea posible para mejorar el rendimiento y la inmutabilidad.
* Evitar el uso de variables globales y mantener el estado localizado siempre que sea posible.
* Evitar el uso de `setState` directamente en los Widgets; preferir Providers/Controllers para manejar el estado.

### 2.8. Convenciones de Código
* Seguir la guía de estilo oficial de Dart (`dartfmt` y `analysis_options.yaml`).
* Nombrar las clases y archivos siguiendo el estilo `PascalCase` y `snake_case` respectivamente.
* Evitar abreviaciones ambiguas en nombres de variables y funciones.
* Mantener la consistencia en la organización de imports (`package:` antes de `relative`).
* Utilizar `final` para variables que no cambian y `var` solo cuando sea necesario.
* Escribir pruebas para cualquier lógica compleja o crítica.

### 2.9. Ambientes de Desarrollo

* Definir claramente los entornos de desarrollo, prueba y producción.
* Utilizar archivos de configuración separados para cada entorno.
* Validar todas las variables de entorno utilizando `Zod` o una herramienta similar.
* Evitar hardcodear valores específicos de un entorno dentro del código fuente.
* Utilizar variables de entorno para cualquier configuración que pueda variar entre entornos.

### 2.10. Almacenamiento Local

* Utilizar `SharedPreferences` o `Hive` para almacenamiento local en Flutter.
* Evitar almacenar información sensible sin cifrado.
* Mantener la consistencia en la estructura de los datos almacenados localmente.
* Limpiar el almacenamiento local cuando ya no sea necesario para evitar datos obsoletos.

### 2.11. Autenticación

* La autenticación deberá realizarse usando Firebase Authentication.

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

### 3.4. Base de Datos y ORM (persistencia)
* **ORM:** Prisma o Drizzle (elegir uno y mantener consistencia).
* **Migraciones:** Todas las migraciones deben ser versionadas y revisadas antes de aplicarlas en producción.
* **Seguridad:** Evitar inyecciones SQL y validar todas las entradas de usuario antes de interactuar con la base de datos.
* **Motor de base de datos:** PostgreSQL en Firebase.
* **Estructura de la base de datos:** Normalizada y documentada, con relaciones claras entre tablas y restricciones adecuadas.
* **Scripts de inicialización:** Mantener scripts para poblar la base de datos con datos de prueba y datos iniciales necesarios para el funcionamiento del sistema.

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

## 5. Calidad, Testing y Flujo de Trabajo para IA

### 5.1. Pruebas Automatizadas
* **Flutter:** Tests unitarios para casos de uso y Riverpod providers; Widget tests para componentes críticos.
* **Backend/MCP:** Tests unitarios para cada MCP Tool simulando entradas válidas e inválidas.

### 5.2. Protocolo de Generación de Código (Para el Agente de Desarrollo)
Al recibir una nueva tarea o feature, debes seguir este orden:
1. **Definir Contrato:** Crear/actualizar los esquemas Zod (Backend) y modelos Freezed (Flutter).
2. **Definir Traducciones:** Agregar las claves necesarias en los archivos `.arb` y `locales/`.
3. **Implementar MCP/Backend:** Desarrollar la herramienta MCP, lógica del agente o endpoint.
4. **Implementar UI:** Construir los providers y pantallas en Flutter consumiendo el nuevo contrato.

### 5.4. Pruebas y calidad de código
* **Cobertura:** Mantener una cobertura mínima del 80% en tests unitarios y de integración.
* **Linting:** Aplicar reglas estrictas de linting y formateo tanto en Flutter como en el backend.
* **Revisiones de Código:** Todo cambio debe pasar por revisión de al menos un desarrollador adicional.

### 5.5. Arquitectura de microservicios

### 5.6. Principios no negociables

### 5.8. Rol de la IA

### 5.9. Reglas de negocio estrictas

## 6.Fases del desarrollo

### 6.1. Fase 1 - Documentación de la definición



### 6.2. Fase 2 - Generación de la aplicación móvil
### 6.3. Fase 3 - Generación del backend de la aplicación móvil
### 6.4. Fase 4 - Generación del servidor MCP del proyecto
### 6.5. Fase 5 - Generación del agente de IA del proyecto

