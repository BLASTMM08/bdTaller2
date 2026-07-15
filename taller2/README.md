# Taller 2 — API REST servicios_digitales

API REST en **Python + Flask** conectada a **MariaDB** mediante `mysql-connector-python`. Expone operaciones CRUD en formato JSON sobre el esquema normalizado `servicios_digitales` (Parcial #1).

## Estructura

```
servicios_api/
├── app.py                # Punto de entrada (app factory + blueprints)
├── config.py             # Carga de variables de entorno
├── db.py                 # Pool de conexiones al motor
├── requirements.txt      # Dependencias
├── .env.example          # Plantilla de credenciales
├── schema.sql            # Esquema de la BD (7 tablas + datos de prueba)
├── LECCIONES_APRENDIDAS.md
├── docker/setup.sh       # Script para contenedor MariaDB (Docker)
├── routes/
│   ├── usuarios.py       # CRUD de usuario
│   ├── servicios.py      # CRUD de servicio
│   └── contrataciones.py # Relación N:M usuario-servicio
└── evidencias/           # Capturas y pruebas
```

## Ejecución

```bash
# 1) Levantar MariaDB (Docker)
bash docker/setup.sh

# 2) O con MariaDB local en puerto 3306
mariadb -u dba_parcial -p'Dba123*' < schema.sql

# 3) Instalar dependencias y correr la API
python -m venv venv && source venv/bin/activate
pip install -r requirements.txt
cp .env.example .env   # ajustar puerto si es necesario
python app.py
```

API disponible en `http://localhost:5000`

## Endpoints

| Método | Ruta | Acción |
|--------|------|--------|
| GET | `/api/health` | Verifica que la API responde |
| GET | `/api/usuarios` | Lista todos los usuarios |
| GET | `/api/usuarios/<id>` | Obtiene un usuario |
| POST | `/api/usuarios` | Crea un usuario |
| PUT | `/api/usuarios/<id>` | Actualiza un usuario |
| DELETE | `/api/usuarios/<id>` | Borrado lógico |
| GET | `/api/servicios` | Lista servicios activos |
| POST | `/api/servicios` | Crea un servicio |
| GET | `/api/contrataciones` | Lista contrataciones |
| POST | `/api/contrataciones` | Crea una contratación |

## Pruebas

Abrir `test_ui.html` en el navegador (con un servidor HTTP local) para probar los endpoints de forma interactiva.
