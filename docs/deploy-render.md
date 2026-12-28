# CobroFlow · Demo pública en Render

## Arquitectura

Render Web Service (Ruby) + Render PostgreSQL administrado, en la misma región.
El Blueprint crea ambos recursos gratuitos: no es un sistema de producción real.
El plan gratuito de PostgreSQL vence aproximadamente a los 30 días; para mantener
la demo a largo plazo, usar una base permanente o migrarla antes de la expiración.
El servidor gratuito se suspende tras inactividad y el primer acceso puede demorar.

## Despliegue

1. En Render, abre New > Blueprint e importa franarredondom/CobroFlow, rama main.
2. Revisa que web y base de datos estén ambos en Free; no apruebes si muestra cargos.
3. Render genera SECRET_KEY_BASE y enlaza DATABASE_URL desde su base de datos.
4. El script de build instala dependencias, precompila assets, migra y carga solo los datos ficticios de consulta.
5. Abre la URL que Render asigna y prueba "Explorar demostración".
6. Confirma que la sesión pública no tenga permisos para crear, modificar o anular.

No publiques contraseñas, tokens, archivos .env, ni un dump de datos reales.
No usar DEMO_PUBLIC en una base de datos real: el servicio está pensado para una demo dedicada.
Para administración y funcionalidades de escritura utiliza la instalación local de desarrollo.

## Seguridad y alcance

- DEMO_PUBLIC=true solo funciona en producción. En ese modo se deshabilita el inicio
  de sesión por contraseña: la única sesión permitida es la cuenta de consulta generada.
- El usuario interno que registra datos ficticios no tiene acceso al workspace.
- No se crea el administrador de desarrollo ni se publican sus credenciales.
- PostgreSQL tiene acceso externo deshabilitado por Blueprint.
- Solo datos demostrativos, no hay conexión a bancos ni emisores DTE.
- /up es una ruta de salud; no devuelve información financiera.

Documentación oficial: https://render.com/docs/deploy-rails-8
