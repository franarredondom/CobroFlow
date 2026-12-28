# Caso de estudio: Distribuidora Horizonte

## Problema

Una distribuidora B2B ficticia de la Región Metropolitana vende materiales e insumos a ferreterías, transportistas y comercios, con plazos habituales de crédito de 15 a 60 días. Sus documentos tributarios ya se emiten desde un sistema externo. El equipo de administración recibe pagos por transferencia, actualmente controla la cartera en planillas y necesita identificar atrasos, registrar abonos y conservar el historial.

CobroFlow no es un emisor tributario ni un banco. Centraliza el seguimiento interno de cuentas por cobrar.

## Personas y permisos

| Perfil | Responsabilidades |
| --- | --- |
| Administrador | Consultar, gestionar clientes y facturas, importar cartera, registrar pagos, generar tareas, anular registros sin abonos y consultar auditoría. |
| Analista | Gestionar clientes, facturas, importación, pagos y tareas; no anula ni consulta auditoría. |
| Consulta | Puede consultar cartera, clientes, dashboard, tareas y exportar CSV sin alterar información. |

## Flujo representativo

1. Administración registra un cliente con condición de crédito de 30 días.
2. Ingresa una factura ya emitida por $1.850.000, con folio y fechas.
3. El cliente transfiere $500.000; el analista registra la referencia.
4. La cartera pasa a $1.350.000 pendientes. Si vence, se clasifica como vencida aunque tenga un pago parcial.
5. El analista genera tareas de cobranza; el proceso es idempotente por día y factura.
6. Registra pagos restantes hasta saldo cero. El estado cambia a pagada automáticamente.
7. Administración revisa la auditoría y exporta la cartera.

## Reglas

- Aislamiento de empresas por membresía y consultas siempre desde empresa activa.
- Folio único por empresa; RUT/identificador único por empresa.
- Fechas consistentes; importes enteros y positivos en pesos, no flotantes.
- Sin pagos mayores al saldo; operación y auditoría dentro de la misma transacción, con bloqueo de fila.
- No registrar pagos de facturas anuladas ni anular facturas con pagos.
- El estado se deriva de datos y fecha; no se cambia manualmente.
- Referencia única por factura; importación CSV atómica, hasta 500 filas.
- Antigüedad calculada sobre saldo pendiente y no sobre monto original.
- Tareas de cobranza internas, no envío automático de correos.

## Roadmap para una versión empresarial

| Prioridad | Historia | Criterio de aceptación |
| --- | --- | --- |
| P0 | Corrección de pagos mediante reversa | Se conserva el original, requiere motivo y vuelve a calcularse saldo. |
| P0 | Seguridad de cuentas | Restablecimiento de contraseña, invitación, expiración de sesiones y limitación distribuida. |
| P1 | Conciliación bancaria | Cargar CSV de movimientos, sugerir asociaciones y revisar antes de aplicar. |
| P1 | Seguimiento de contacto | Registrar llamada, correo manual, compromiso de pago y fecha de seguimiento. |
| P1 | Procesamiento programado | Cola persistente y tarea diaria con reintentos, monitoreo y logs. |
| P1 | Paginación y cálculos agregados SQL | Soportar carteras grandes sin cargar todos los registros. |
| P2 | Integración tributaria | Solo previa validación y permisos de la integración oficial; no simular emisión real. |
| P2 | Despliegue público seguro | Backups, HTTPS, aislamiento, secretos, observabilidad y revisión de seguridad. |

> Documento de la primera versión. Los cambios y límites vigentes de V2 están en [docs/v2.md](v2.md).
