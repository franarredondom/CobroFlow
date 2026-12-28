# Verificación pendiente de ejecución

El entorno de generación no dispuso de Ruby, Bundler, Docker ni PostgreSQL. No se pudo arrancar Rails, compilar vistas, resolver gemas ni ejecutar RSpec. La revisión estática y la integridad del archivo se realizan por separado.

## Checklist local

- [ ] Ejecutar contenedores y observar migraciones sin errores.
- [ ] Iniciar sesión como administrador, analista y consulta.
- [ ] Confirmar que las dos empresas muestran datos distintos.
- [ ] Registrar una factura nueva; validar fechas y monto.
- [ ] Registrar un abono parcial y verificar saldo y auditoría.
- [ ] Intentar registrar un monto mayor al saldo y una referencia duplicada.
- [ ] Completar pago y comprobar estado pagada.
- [ ] Intentar anular factura con pagos y anular una factura sin abonos.
- [ ] Importar CSV correcto y otro con fila inválida; verificar rollback.
- [ ] Exportar resultado con filtro y abrirlo en un lector CSV.
- [ ] Generar tareas dos veces en la misma fecha; comprobar que no se duplican.
- [ ] Revisar dashboard y las vistas en móvil.
- [ ] Ejecutar RSpec y resolver cualquier falla.
- [ ] Generar y versionar Gemfile.lock.
- [ ] Capturar pantallas reales y actualizar portafolio después de comprobar todo.

## Muestra de CSV

```csv
folio,rut_cliente,emision,vencimiento,total_clp,descripcion
FE-1060,DEMO-CLI-01,2026-12-01,2026-12-31,180000,Insumos
```

> Documento de la primera versión. Los cambios y límites vigentes de V2 están en [docs/v2.md](v2.md).
