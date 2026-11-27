# Base de datos

FocusMood utiliza PostgreSQL. Las migraciones ejecutables se mantienen junto al backend para que Flyway las aplique automáticamente desde:

`backend/src/main/resources/db/migration/`

No se deben duplicar aquí, porque dos copias podrían divergir. La carpeta `backups/` queda reservada para respaldos locales y estos no deben contener información personal real ni subirse al repositorio.

Para iniciar PostgreSQL y el backend desde la raíz del proyecto:

```sh
docker compose --env-file .env -f infrastructure/docker/compose.yml up --build
```

## Datos ficticios de demostración

El archivo `demo/seed-demo.sql` carga directamente en PostgreSQL tres usuarios con 20 días de historial. Incluye perfiles, registros diarios, hábitos y cumplimientos, sesiones Pomodoro, actividades de bienestar, recomendaciones y calificaciones.

La carga es opcional y nunca se ejecuta como parte del arranque normal. Con PostgreSQL iniciado, se aplica desde la raíz mediante:

```sh
docker compose --env-file .env -f infrastructure/docker/compose.yml --profile demo run --rm demo-data
```

El script es repetible: elimina y reconstruye exclusivamente estas cuentas demo:

| Nombre | Correo | Contraseña |
|---|---|---|
| Ana Torres | `ana.demo@focusmood.local` | `Demo1234` |
| Carlos Mendoza | `carlos.demo@focusmood.local` | `Demo1234` |
| Luisa Ramirez | `luisa.demo@focusmood.local` | `Demo1234` |

Estas credenciales son públicas y solo deben usarse en entornos locales o de demostración.
