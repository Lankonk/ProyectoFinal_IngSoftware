# ProyectoFinal_IngSoftware

Generador automático de horarios de clase para alumnos del ITAM.

## Base de datos (Postgres en Docker)

Requisitos: Docker con Docker Compose.

```bash
cp .env.example .env        # opcional: sin .env se usan los valores por defecto
docker compose up -d        # levanta Postgres y crea las tablas
```

Conexión por defecto: `postgresql://horarios:horarios@localhost:5432/horarios`

El esquema está en [`db/init/01_schema.sql`](db/init/01_schema.sql) y se ejecuta solo la
primera vez que arranca el contenedor. Si cambias el esquema, recrea la base
(se borran los datos):

```bash
docker compose down -v && docker compose up -d
```
