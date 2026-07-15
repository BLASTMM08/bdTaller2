# Lecciones Aprendidas — Taller 2: Prototipo, API y Base de Datos

## Separación de capas

Aislar la conexión (`db.py`), la configuración (`config.py`) y las rutas (`routes/`) hace el código mantenible y testeable. Los **Blueprints** de Flask permiten crecer sin un `app.py` gigante.

## Consultas parametrizadas

Usar `%s` en lugar de concatenar strings previene **inyección SQL**, la misma vulnerabilidad estudiada en clase.

## Pool de conexiones

Reutilizar conexiones mejora el rendimiento frente a abrir una por request.

## Coherencia con el modelo

El **borrado lógico** (`activo = FALSE`) en la API respeta la integridad referencial del diseño 3FN; un DELETE físico rompería contrataciones y pagos.

## La BD manda

Las restricciones `UNIQUE`, `CHECK` y `FK` del esquema hacen que la API reciba errores controlados del motor y los devuelva como HTTP 400, sin duplicar validaciones.

## Docker + Flask

El motor vive en el contenedor y la API se conecta por el puerto mapeado; esto reproduce un entorno cliente-servidor real y portable.
