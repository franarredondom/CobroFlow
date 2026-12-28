# CobroFlow

**Sistema B2B de gestión de cuentas por cobrar** · Ruby on Rails · PostgreSQL · Hotwire

CobroFlow es un proyecto de portafolio inspirado en el trabajo de administración de una distribuidora chilena. Permite centralizar facturas emitidas en un sistema externo, registrar pagos parciales, controlar vencimientos y priorizar cobranzas con una bitácora de eventos.

**Estado: MVP de desarrollo.** Código fuente preparado para ejecución local; la ejecución de Rails y la suite de RSpec están pendientes de verificación en un entorno con Ruby y PostgreSQL. No es software certificado ni una integración bancaria o tributaria.

## Probar en Windows con Docker Desktop

Con Docker Desktop en ejecución, abre PowerShell dentro de la carpeta `CobroFlow`:

```powershell
docker compose up --build
```

Abre http://localhost:3000. Los datos de demostración se crean automáticamente. El primer inicio puede tardar mientras se descargan imágenes y gemas.

| Rol | Correo |
| --- | --- |
| Administración | admin@demo.cobroflow.test |
| Analista | analista@demo.cobroflow.test |
| Consulta | consulta@demo.cobroflow.test |

Contraseña de las tres cuentas: `DemoCobroFlow!2026`. Son credenciales locales de ejemplo; nunca se deben usar en producción. El administrador tiene acceso a dos empresas ficticias para probar el aislamiento.

Para detener:

```powershell
docker compose down
```

Los datos persisten en un volumen. Si quieres reiniciar únicamente los datos de la demo, `docker compose down -v` los elimina definitivamente; úsalo solo sobre una demo descartable.

## Probar la suite

```powershell
docker compose run --rm -e RAILS_ENV=test -e DEMO_SEED=false web bin/rails db:create db:migrate
docker compose run --rm -e RAILS_ENV=test -e DEMO_SEED=false web bundle exec rspec
```

El repositorio incluye CI con PostgreSQL para ejecutar la misma suite al subir el proyecto a GitHub. La configuración inicial no incluye un Gemfile.lock: genéralo y versionalo una vez instalado:

```powershell
docker compose run --rm -v "${PWD}:/app" web bundle lock
```

## Sin Docker (alternativa)

Instala Ruby 3.3 y PostgreSQL 16; crea un usuario local `cobroflow` con permiso para crear bases de desarrollo y pruebas y configura las variables DB_HOST, DB_USER, DB_PASSWORD y DEMO_SEED. Luego ejecuta `bundle install`, `bin/rails db:prepare`, `bin/rails db:seed`, `bin/rails server`.

## Funcionalidades implementadas en código

- Dashboard, aging de cartera y vencimientos próximos.
- Clientes y condiciones de crédito.
- Facturas con filtros, CSV y estado calculado.
- Registro de pagos parciales y totales con control de saldo y concurrencia.
- Importación CSV de facturas existentes, transaccional y sin folios duplicados.
- Varias empresas, roles y aislamiento de datos.
- Generación manual de tareas de cobranza idempotentes.
- Bitácora de eventos para auditoría de operaciones.
- Interfaz responsiva en español con CSS propio.
- Suite RSpec de negocio, acceso y reportes; GitHub Actions.

## Límites deliberados

El MVP no emite DTE ni notas de crédito ante el SII; anular significa anular un registro interno. No valida RUT contra registros oficiales. No mueve dinero, envía correos, concilia bancos ni realiza factoring real. Los identificadores y clientes son ficticios. Las tareas usan Active Job pero se ejecutan al pedirlas desde la interfaz; no existe scheduler persistente. La gestión de usuarios se provisiona con seeds, no mediante un panel. Se necesita añadir reversas de pagos, restablecimiento de contraseña, paginación, límites por usuario, seguridad y pruebas de concurrencia y navegador antes de publicar un servicio real.

## Documentación

- [Escenario, reglas y roadmap](docs/escenario.md)
- [Arquitectura y decisiones técnicas](docs/arquitectura.md)
- [Plan de verificación](docs/verificacion.md)

## Autoría de portafolio

Proyecto para desarrollar y estudiar con Francisca Arredondo. La base fue creada con asistencia de IA; se recomienda realizar las pruebas, revisar el código y documentar personalmente las decisiones antes de presentarlo como experiencia propia.
