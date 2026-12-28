# Arquitectura

Monolito modular Rails 8, Hotwire (Turbo y Stimulus), ERB, PostgreSQL. Un solo despliegue simplifica el MVP y permite mostrar convenciones de Rails.

```mermaid
flowchart TD
  B[Navegador] --> C[Controladores Rails]
  C --> S[Sesión y membresía]
  C --> M[Modelos Active Record]
  C --> SV[Servicios de dominio]
  SV --> M
  M --> DB[(PostgreSQL)]
  C --> J[Active Job]
  J --> M
```

```mermaid
erDiagram
  COMPANY ||--o{ MEMBERSHIP : has
  USER ||--o{ MEMBERSHIP : belongs
  COMPANY ||--o{ CLIENT : owns
  COMPANY ||--o{ INVOICE : owns
  CLIENT ||--o{ INVOICE : billed
  INVOICE ||--o{ PAYMENT : receives
  USER ||--o{ PAYMENT : records
  INVOICE ||--o{ REMINDER : schedules
  COMPANY ||--o{ AUDIT_EVENT : owns
  USER o|--o{ AUDIT_EVENT : acts
```

- Controladores: HTTP, autenticación, autorización, parámetros permitidos y respuestas.
- Modelos: estructura relacional, asociaciones, validaciones y estados derivados.
- Servicios: transacciones de escritura, reglas de negocio y reportes.
- Jobs: generación idempotente de tareas internas, invocación manual en MVP.
- Base: restricciones, claves foráneas y unicidad. Una clave foránea compuesta impide asociar factura con cliente de otra empresa.
- Toda cantidad monetaria se guarda como entero CLP (`bigint`).

## Decisiones que debes poder explicar en entrevista

1. Bloqueo pesimista de factura antes de aceptar pagos. Dos analistas podrían intentar registrar abonos simultáneos; por eso no basta una validación en el navegador.
2. El saldo es el total menos pagos persistidos. Evitar una columna de saldo duplicada evita desincronización.
3. El estado es una propiedad derivada: cambia al pasar la fecha sin necesidad de actualizar la tabla.
4. Los permisos se revisan en servidor, no solo ocultando botones.
5. Una importación CSV completa es una unidad de trabajo; si falla una fila, no se registra ninguna.
6. Rails SSR con Turbo reduce complejidad de una SPA para un producto centrado en formularios y tablas. Stimulus se utiliza para autocompletar vencimiento, y el servidor valida fechas.
7. La auditoría de acciones de escritura se almacena en la transacción, pero no es un registro legal inmutable.

## Referencias oficiales

- Rails Getting Started: https://guides.rubyonrails.org/v8.0/getting_started.html
- Rails Security: https://guides.rubyonrails.org/v8.0/security.html
- Active Record Query Interface: https://guides.rubyonrails.org/active_record_querying.html

> Documento de la primera versión. Los cambios y límites vigentes de V2 están en [docs/v2.md](v2.md).
