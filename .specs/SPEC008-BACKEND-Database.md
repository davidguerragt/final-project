# Especificación de Base de Datos y ORM (persistencia)

## 1. Introducción
En esta sección se detallará la estructura de la base de datos y el uso del ORM (Object-Relational Mapping) para la persistencia de datos en el proyecto. Se describirán las entidades, relaciones y las configuraciones necesarias para garantizar un acceso eficiente y seguro a los datos.

## 2. Estructura de la Base de Datos
La base de datos se diseñará siguiendo un modelo relacional, con las siguientes entidades principales:

### 2.1. Entidades Principales
* **User**: Representa a los usuarios del sistema, incluyendo información de autenticación y perfil.
    - _Atributos_: id, username, email, password_hash, created_at, updated_at.
* **Profile**: Contiene información adicional sobre los usuarios, como preferencias y configuraciones.
    - _Atributos_: id, user_id, first_name, last_name, phone, address.
* **Account**: Almacena detalles de las cuentas asociadas a los usuarios para la gestión de gastos.
    - _Atributos_: id, user_id, account_number, balance, created_at, updated_at.
* **Transaction**: Registra las transacciones financieras realizadas por los usuarios, incluyendo montos, fechas y categorías.
    - _Atributos_: id, account_id, category_id, amount, date, description.
* **Category**: Define las categorías de gastos e ingresos para organizar las transacciones.
    - _Atributos_: id, name, type.
* **Budget**: Permite a los usuarios establecer límites de gasto y seguimiento de sus finanzas.
    - _Atributos_: id, user_id, category_id, limit_amount, period.
