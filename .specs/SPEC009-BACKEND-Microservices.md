# Especificación de Microservicios

## 1. Introducción
En esta sección se detallará la arquitectura de microservicios del proyecto con Cloud Functions de Firebase, describiendo los servicios individuales, sus responsabilidades y cómo se comunican entre sí. Se proporcionará una visión general de la estructura del sistema y las interacciones entre los diferentes componentes.

## 2. Arquitectura de Microservicios
La arquitectura de microservicios se basa en la división del sistema en servicios independientes, cada uno con su propia lógica de negocio y base de datos. Esto permite una mayor escalabilidad, flexibilidad y facilidad de mantenimiento. Cada microservicio se comunicará con otros a través de APIs bien definidas, utilizando protocolos como HTTP/REST o gRPC.

## 3. Servicios Principales
### 3.1. Servicio de Autenticación y Autorización
* **Responsabilidad**: Gestionar la autenticación de usuarios, emisión de tokens y control de acceso a lo                                          s recursos del sistema.
* **Tecnologías**: JWT para tokens, OAuth2 para autorización.                              

### 3.2. Servicio de Gestión de Usuarios
* **Responsabilidad**: Manejar la creación, actualización y eliminación de usuarios, así como la gestión de perfiles y configuraciones.
* **Tecnologías**: Base de datos relacional para almacenamiento de usuarios y perfiles.
* **Endpoints**: CRUD de usuarios, gestión de perfiles.

### 3.3. Servicio de Gestión de Cuentas y Transacciones
* **Responsabilidad**: Gestionar las cuentas de los usuarios, registrar transacciones financieras y organizar las transacciones por categorías.
* **Tecnologías**: Base de datos relacional para almacenamiento de cuentas y transacciones.
* **Endpoints**: CRUD de cuentas, registro de transacciones, organización por categorías.

### 3.4. Servicio de Gestión de Presupuestos
* **Responsabilidad**: Permitir a los usuarios establecer límites de gasto, seguimiento de presupuestos y generar alertas cuando se superen los límites establecidos.
* **Tecnologías**: Base de datos relacional para almacenamiento de presupuestos y límites.
* **Endpoints**: CRUD de presupuestos, seguimiento de límites, generación de alertas.

### 3.5. Servicio de Notificaciones
* **Responsabilidad**: Enviar notificaciones a los usuarios sobre eventos importantes, como transacciones, alertas de presupuesto y actualizaciones del sistema.
* **Tecnologías**: Servicios de mensajería y correo electrónico para la entrega de notificaciones.

