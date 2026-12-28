# Incorporación al portafolio (después de ejecutar las verificaciones)

## CobroFlow — gestión B2B de cuentas por cobrar

Aplicación full stack desarrollada con Ruby on Rails y PostgreSQL para centralizar la cobranza de una pyme distribuidora chilena. Permite registrar facturas, importar carteras, controlar pagos parciales y vencimientos, priorizar saldos vencidos y revisar operaciones auditadas. Usa Hotwire para interfaces responsivas, servicios transaccionales, control de acceso por empresa y una suite RSpec.

**Tecnologías:** Ruby on Rails · PostgreSQL · Hotwire · RSpec · Docker · GitHub Actions.

No publicar este texto ni afirmar que las pruebas pasaron hasta comprobar el MVP. Agregar enlace a repositorio real, capturas de las pantallas ejecutadas y resultados de CI. No describirlo como experiencia laboral, producto en producción o integración real con SII.

## Qué demostrar en entrevista

- Registrar una factura y luego un pago parcialmente aplicado.
- Intentar registrar un pago que excede el saldo.
- Mostrar cómo el tablero calcula antigüedad en función del saldo.
- Iniciar sesión como usuario de consulta y probar que no puede escribir.
- Explicar aislamiento de empresas, transacción y bloqueo, y la idempotencia de tareas.
- Mostrar una prueba fallando y luego corregir el código, en vez de presentar solo imágenes.

## Evidencia visual por obtener

- Captura del resumen de cobranza.
- Captura de detalle de factura con pagos parciales.
- Captura de filtros de cartera.
- Captura de GitHub Actions con pruebas exitosas.

> Documento de la primera versión. Los cambios y límites vigentes de V2 están en [docs/v2.md](v2.md).
