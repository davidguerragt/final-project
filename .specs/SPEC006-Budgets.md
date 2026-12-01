# Especificación de la funcionalidad de Presupuestos
## Introducción
La funcionalidad de presupuestos permite al usuario establecer y gestionar límites financieros para diferentes categorías o áreas de gasto. Esta característica ayuda a los usuarios a controlar sus gastos y aplanar su situación financiera.

## Requisitos
- El usuario debe poder visualizar un listado de todos los presupuestos existentes y sus detalles, incluyendo el estado de cumplimiento y el monto restante, de forma gráfica y textual.
- El usuario debe poder crear un presupuesto para una categoría específica, definiendo un monto límite.
- El usuario debe poder editar los detalles de un presupuesto existente, como el monto límite o el período.
- El usuario debe poder eliminar un presupuesto existente, siempre y cuando no haya sido utilizado en transacciones.
- El usuario debe poder visualizar un resumen de sus presupuestos, incluyendo el estado de cumplimiento.

## Flujo de gestión de presupuestos
1. El usuario accede a la sección de "Presupuestos" en la aplicación y visualiza un listado de todos los presupuestos existentes, incluyendo el estado de cumplimiento y el monto restante, de forma gráfica y textual.
2. El usuario puede seleccionar la opción "Crear presupuesto" para registrar un nuevo límite financiero.
3. El usuario ingresa el nombre de la categoría y el monto límite del presupuesto.
4. El usuario confirma la creación del presupuesto.
5. El usuario puede seleccionar un presupuesto existente para editar sus detalles.
6. El usuario puede eliminar un presupuesto existente, asegurándose de que no esté asociado a ninguna transacción antes de permitir su eliminación.

## Criterios de aceptación
- El usuario debe poder visualizar un listado completo de todos los presupuestos existentes y sus detalles, incluyendo el estado de cumplimiento y el monto restante, de forma gráfica y textual.
- El usuario debe poder crear presupuestos con montos únicos y categorías específicas.
- El usuario debe poder editar los detalles de los presupuestos existentes.
- El usuario debe poder eliminar presupuestos existentes, siempre y cuando no haya transacciones asociadas a ellos.
- El usuario debe poder visualizar un resumen completo de todos los presupuestos disponibles.