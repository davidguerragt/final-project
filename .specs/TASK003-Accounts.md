# Gestión de Cuentas

## Descripción
El objetivo de estas tareas es implementar la funcionalidad de gestión de cuentas en la aplicación, permitiendo a los usuarios crear, editar y eliminar cuentas de tipo "Efectivo" o "Bancaria". La gestión de cuentas es fundamental para asociar transacciones, presupuestos y categorías a cada cuenta, proporcionando al usuario un control completo sobre sus finanzas.

## Requisitos
- Implementar la funcionalidad para crear cuentas de tipo "Efectivo" o "Bancaria".
- Implementar la funcionalidad para editar el nombre y saldo de las cuentas existentes.
- Implementar la funcionalidad para eliminar cuentas existentes.
- Asegurar que el identificador de la cuenta sea único para cada usuario.
- En el caso de las cuentas bancarias, permitir al usuario asociar un banco a la cuenta desde una lista de bancos disponibles.

## Flujo de gestión de cuentas
1. El usuario accede a la sección de "Cuentas" en la aplicación y visualiza las cuentas existentes.
2. El usuario puede seleccionar la opción "Crear cuenta" para crear una nueva cuenta.
3. El usuario elige el tipo de cuenta: "Efectivo" o "Bancaria".
4. El usuario ingresa el nombre de la cuenta y el saldo inicial.    
5. Si el usuario selecciona "Bancaria", se le solicita que seleccione un banco de una lista de bancos disponibles.
6. El usuario confirma la creación de la cuenta.
7. El usuario puede seleccionar una cuenta existente para editar su nombre y saldo.
8. El usuario puede eliminar una cuenta existente, asegurándose de que no haya transacciones asociadas a la cuenta antes de permitir su eliminación.

## Criterios de aceptación
- El usuario debe poder visualizar las cuentas existentes.
- El usuario debe poder crear cuentas de tipo "Efectivo" o "Bancaria" con un nombre y saldo inicial.
- El usuario debe poder editar el nombre y saldo de las cuentas existentes.
- El usuario debe poder eliminar cuentas existentes, siempre y cuando no haya transacciones asociadas a la cuenta.


