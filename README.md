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

## App en Python

```bash
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements-dev.txt     # psycopg (Postgres), Streamlit y pytest
pytest                                  # las pruebas de la base se omiten si no está levantada
streamlit run app/ui/principal.py       # abre la interfaz en http://localhost:8501
```

La interfaz ([`app/ui/`](app/ui/)) necesita la base levantada. Primero el alumno elige su
carrera, su semestre y si va a tiempo, después ajusta su lista de materias y al final ve
todos sus horarios sin traslapes en una cuadrícula semanal, con filtros y orden.

La capa de datos ([`app/datos/`](app/datos/)) se conecta con las mismas variables del `.env`
(o los valores por defecto), más `POSTGRES_HOST` (por defecto `localhost`):

```python
from app.datos import listar_carreras, materias_del_plan, grupos_de_materias
from app.motor import generar_horarios

carreras = listar_carreras()                    # [(id, nombre, tiene_plan), ...]
materias = materias_del_plan(carreras[0][0])     # list[Materia], todos los semestres
grupos = grupos_de_materias([m.clave for m in materias if m.semestre == 3])
horarios = generar_horarios(grupos)
```

## Integración continua

Cada Pull Request y cada push a `main` corren todas las pruebas en GitHub Actions
([`.github/workflows/pruebas.yml`](.github/workflows/pruebas.yml)), con un Postgres que carga
los mismos scripts de `db/init/`. Si alguna prueba falla, el PR se marca con una ❌.

## Documentación

- [Prácticas de DevOps](docs/devops.md)
- [Costos](docs/costos.md)
- [Estimado de usuarios](docs/estimado-usuarios.md)
- [Casos de uso](docs/casos-de-uso.md)
- [Arquitectura](docs/arquitectura.md)
- [Definición de 3 pruebas](docs/pruebas.md)
