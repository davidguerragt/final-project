# Tarea: Desarrollo de Microservicios para el Backend
## 1. Objetivo
El objetivo de esta tarea es desarrollar los microservicios necesarios para el backend del proyecto con Cloud Functions de Firebase, siguiendo la arquitectura definida en la especificación de microservicios. Esto incluye la implementación de servicios individuales, sus responsabilidades y la comunicación entre ellos a través de APIs bien definidas.

## 2. Entregables
1. Documento de especificación de microservicios.
2. Implementación de los microservicios en Cloud Functions de Firebase.
3. Pruebas unitarias y de integración para cada microservicio.

## 3. Descripción de los Microservicios
### 3.1. Servicio de Autenticación y Autorización
* **Responsabilidad**: Gestionar la autenticación de usuarios, emisión de tokens y control de acceso a los recursos del sistema.
* **Tecnologías**: JWT para tokens, OAuth2 para autorización.

### 3.2. Servicio de Gestión de Usuarios
* **Responsabilidad**: Manejar la creación, actualización y eliminación de usuarios, así como la gestión de perfiles y configuraciones.
* **Tecnologías**: Base de datos relacional para almacenamiento de usuarios y perfiles.

### 3.3. Servicio de Gestión de Cuentas y Transacciones
* **Responsabilidad**: Gestionar las cuentas de los usuarios, registrar transacciones financieras y organizar las transacciones por categorías.
* **Tecnologías**: Base de datos relacional para almacenamiento de cuentas y transacciones.

### 3.4. Servicio de Gestión de Presupuestos
* **Responsabilidad**: Permitir a los usuarios establecer límites de gasto, seguimiento de presupuestos y generar alertas cuando se superen los límites establecidos.
* **Tecnologías**: Base de datos relacional para almacenamiento de presupuestos y límites.
