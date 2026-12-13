# ProyectoFinal_IngSoftware

Generador automático de horarios de clase para alumnos del ITAM.

## Base de datos (Postgres en Docker)

Requisitos: Docker con Docker Compose.

```bash
cp .env.example .env        # opcional: sin .env se usan los valores por defecto
docker compose up -d        # levanta Postgres, crea las tablas y carga los datos
```

Conexión por defecto: `postgresql://horarios:horarios@localhost:5432/horarios`

Los scripts de [`db/init/`](db/init/) se ejecutan en orden **solo la primera vez** que
arranca el contenedor (con la base vacía):

| Script | Contenido |
|---|---|
| `01_schema.sql` | Tablas y restricciones |
| `02_catalogo.sql` | Las 15 carreras del ITAM y los periodos (Primavera 2027 es el activo) |
| `03_planes.sql` | 36 materias, planes de semestres 1-4 de Actuaría, Economía e Ingeniería en Computación, y prerrequisitos |
| `04_oferta.sql` | 136 grupos y 311 sesiones (teoría y laboratorio) del periodo activo |

Todos los datos son **ficticios**. Si cambias algún script o ya tenías la base creada,
recréala para que se vuelvan a ejecutar (se borran los datos):

```bash
docker compose down -v && docker compose up -d
```
