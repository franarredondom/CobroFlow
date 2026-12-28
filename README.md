# CobroFlow

**Sistema B2B de gestión de cuentas por cobrar** · Ruby on Rails · PostgreSQL · Hotwire

CobroFlow es un proyecto de portafolio inspirado en el trabajo de administración de una distribuidora chilena. Permite centralizar facturas emitidas en un sistema externo, registrar pagos parciales, controlar vencimientos y priorizar cobranzas con una bitácora de eventos.

**Estado: V2 con demo pública.** El pipeline de GitHub Actions pasó 47 pruebas sin fallos y validó el arranque en producción. La demo en Render fue verificada el 28 de diciembre de 2026. La actualización V2 conserva las instalaciones locales mediante migraciones no destructivas. No es software certificado ni una integración bancaria o tributaria.

[**Explorar la demo pública**](https://cobroflow-demo-hpbk.onrender.com/) · [Pruebas automatizadas](https://github.com/franarredondom/CobroFlow/actions/runs/52397186313)

La demo utiliza datos ficticios y un rol de consulta, sin acceso a las operaciones de escritura. El plan gratuito puede tardar en despertar; su base de datos actual vence el 27 de enero de 2027.

## Actualizar una instalación existente en Windows

Desde la carpeta del proyecto y con el servidor detenido, ejecuta:

```powershell
git pull --ff-only
bundle install
$env:DEMO_SEED = "true"
bundle exec rails db:migrate
bundle exec rails server
```

La migración V2 agrega tablas sin borrar los registros existentes. Mantén el Gemfile.lock y genera también la plataforma Linux con `bundle lock --add-platform x86_64-linux` antes de volver a versionarlo.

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

El repositorio incluye CI con PostgreSQL para ejecutar la misma suite al subir el proyecto a GitHub. Conserva y versiona el Gemfile.lock generado en tu instalación. Para un proyecto nuevo, genéralo una vez instalado:

```powershell
docker compose run --rm -v "${PWD}:/app" web bundle lock
```

## Sin Docker (alternativa)

Instala Ruby 3.3 y PostgreSQL 16; crea un usuario local `cobroflow` con permiso para crear bases de desarrollo y pruebas y configura las variables DB_HOST, DB_USER, DB_PASSWORD y DEMO_SEED. Luego ejecuta `bundle install`, `bin/rails db:prepare`, `bin/rails db:seed`, `bin/rails server`.

## Funcionalidades implementadas en código

**V2:** [Conciliación bancaria, reversas, compromisos, roles y RUT](docs/v2.md).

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

El MVP no emite DTE ni notas de crédito ante el SII; anular significa anular un registro interno. Valida el dígito verificador de RUT localmente; no consulta registros oficiales. No mueve dinero, envía correos ni realiza factoring real. La conciliación es manual a partir de CSV y no es una integración bancaria. Los identificadores y clientes son ficticios. Las tareas usan Active Job pero se ejecutan al pedirlas desde la interfaz; no existe scheduler persistente. La provisión de cuentas sigue siendo por seeds; la UI permite cambiar roles de miembros existentes. Se necesitan restablecimiento de contraseña, paginación completa, límites por usuario, seguridad y pruebas de concurrencia y navegador antes de publicar un servicio real.

## Demo en Render

El repositorio incorpora un Blueprint de Render que configura la [demo pública de consulta](https://cobroflow-demo-hpbk.onrender.com/) y una base PostgreSQL separada. Consulta [la guía de despliegue](docs/deploy-render.md). No publiques el entorno de desarrollo con su usuario administrador.

## Documentación

- [Escenario, reglas y roadmap](docs/escenario.md)
- [Arquitectura y decisiones técnicas](docs/arquitectura.md)
- [Plan de verificación V1](docs/verificacion.md)
- [Actualización V2 y caso práctico](docs/v2.md)

## Autoría de portafolio

Proyecto para desarrollar y estudiar con Francisca Arredondo. La base fue creada con asistencia de IA; se recomienda realizar las pruebas, revisar el código y documentar personalmente las decisiones antes de presentarlo como experiencia propia.
