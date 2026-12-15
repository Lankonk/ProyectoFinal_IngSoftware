# Prácticas de DevOps

Este documento describe las prácticas de DevOps del generador de horarios: las que **ya
usamos** al desarrollar el prototipo y las que **se usarían** si la app estuviera en uso
real en el ITAM. El objetivo de todas es el mismo: que cualquier cambio llegue a los
alumnos rápido, sin romper nada, y que si algo falla nos enteremos antes que ellos.

---

## 1. Lo que ya usamos en el prototipo

### 1.1 Control de versiones: ramas cortas y Pull Requests

- **Nadie trabaja directo en `main`.** `main` siempre debe funcionar.
- **Una rama por cambio**, con nombre descriptivo (`ui-seleccion`, `motor-generador`,
  `luis-capa-datos`). Cada rama sale de `main` actualizado y vive pocos días.
- **Todo entra por Pull Request** y **lo revisa otro integrante** antes del merge. La
  revisión no es un trámite: en el PR de la pantalla de selección, la revisión pidió que
  los avisos de prerrequisitos solo aparecieran si el alumno no va a tiempo, y el cambio
  se hizo antes de integrarlo.
- **Commits pequeños con mensajes claros** que dicen qué capa tocan (`UI: ...`,
  `Motor: ...`), para que el historial sirva para entender por qué cambió algo.

### 1.2 Integración continua (CI) con GitHub Actions

El archivo [`.github/workflows/pruebas.yml`](../.github/workflows/pruebas.yml) corre en
**cada Pull Request** y en **cada push a `main`**:

1. Levanta un **Postgres 16** igual al de desarrollo.
2. Instala las dependencias de `requirements-dev.txt`.
3. Carga el esquema y los datos ficticios de `db/init/` (si un script SQL tiene un error,
   el flujo se detiene).
4. Corre **todas** las pruebas con `pytest`: unitarias del motor y de la interfaz, y de
   integración contra la base.

Si algo falla, el PR se marca con una ❌ y se ve qué prueba falló. Así un error se detecta
**antes** del merge, no cuando un alumno usa la app.

### 1.3 Pruebas automatizadas

| Tipo | Qué cubre | Necesita base |
|---|---|---|
| Unitarias del motor | Traslapes, generador (backtracking), filtros y orden | No |
| Unitarias de la interfaz | Lógica de selección y resultados, y las pantallas de Streamlit con datos simulados | No |
| Integración | Consultas reales a Postgres y el flujo completo: carrera → materias → horarios sin traslapes | Sí |

Las pruebas que necesitan la base se **omiten** en local si no está levantada (para que
nadie quede bloqueado), pero en CI **siempre** corren.

### 1.4 Entorno reproducible con Docker

- La base corre en un contenedor definido en [`docker-compose.yml`](../docker-compose.yml).
  Con `docker compose up -d` cualquier integrante tiene la misma versión de Postgres, el
  mismo esquema y los mismos datos.
- Los scripts de `db/init/` crean el esquema y cargan los datos automáticamente la primera
  vez, y son los mismos que usa CI.
- Las dependencias de Python están fijadas en `requirements.txt` y `requirements-dev.txt`.

### 1.5 Configuración por variables de entorno

- Usuario, contraseña, base y puerto se leen de variables de entorno (`POSTGRES_*`).
- [`.env.example`](../.env.example) documenta cuáles existen; cada quien crea su `.env`.
- **El `.env` nunca se sube al repositorio** (está en `.gitignore`).

---

## 2. Lo que se usaría en producción

En producción, la app se usaría sobre todo en el **periodo de inscripciones**: unas pocas
semanas al semestre con mucho tráfico concentrado y el resto del tiempo casi sin uso. Las
prácticas se eligen para ese patrón.

### 2.1 Entrega continua (CD)

- Al hacer merge a `main`, GitHub Actions **construye una imagen de Docker** de la app y
  la publica en un registro de contenedores, etiquetada con el commit.
- Se despliega automáticamente a un ambiente de **staging** (copia de producción con datos
  de prueba). Pasar a **producción** requiere una aprobación manual.
- **Congelamiento durante inscripciones:** no se despliegan cambios nuevos mientras los
  alumnos están inscribiéndose, salvo correcciones urgentes.
- **Rollback rápido:** como cada versión es una imagen etiquetada, regresar a la anterior
  es volver a desplegar esa etiqueta.

### 2.2 Infraestructura

- La app sigue siendo **un monolito**, pero con **varias réplicas detrás de un
  balanceador** que se escalan antes de inscripciones y se reducen después.
- **Base de datos administrada** (Postgres en la nube) con **respaldos automáticos
  diarios** y recuperación a un punto en el tiempo.
- **Caché de resultados:** los grupos no cambian durante inscripciones, así que los
  horarios de una misma combinación de materias se calculan una vez y se reutilizan.
- La infraestructura se describe como código (por ejemplo, Terraform) para poder recrearla
  igual.

### 2.3 Base de datos: migraciones

En el prototipo, el esquema se crea con scripts SQL al arrancar el contenedor. En
producción no se puede borrar y recrear la base, así que los cambios de esquema se harían
con **migraciones versionadas (Alembic)** que se aplican automáticamente en el despliegue y
se prueban primero en staging.

### 2.4 Secretos y seguridad

- Contraseñas y llaves en un **gestor de secretos** (GitHub Secrets para CI, y el del
  proveedor de nube en producción), nunca en el código.
- **Login con la cuenta institucional del ITAM** antes de usar la app.
- **Dependabot** para avisar de dependencias con vulnerabilidades conocidas.
- Protección de la rama `main` en GitHub: no se puede hacer merge sin una revisión
  aprobada y sin que CI pase.

### 2.5 Monitoreo y alertas

- **Logs centralizados** de la app y de la base.
- **Métricas:** tiempo de respuesta, errores, uso de CPU y memoria, y cuántos horarios se
  generan por consulta.
- **Alertas** (por correo o chat del equipo) si sube el porcentaje de errores, si la app
  tarda demasiado o si la base no responde, sobre todo durante inscripciones.
- Una **página de estado** para que los alumnos sepan si hay un problema conocido.

---

## 3. Resumen

| Práctica | Prototipo | Producción |
|---|---|---|
| Ramas + PR con revisión | ✅ | ✅ y rama `main` protegida |
| CI: pruebas en cada PR | ✅ GitHub Actions | ✅ |
| Pruebas unitarias y de integración | ✅ | ✅ y además en staging |
| Contenedores | ✅ Postgres en Docker | ✅ app y base |
| Configuración por variables de entorno | ✅ `.env` | ✅ gestor de secretos |
| Entrega continua (CD) | — | ✅ staging → producción con aprobación |
| Migraciones de base | — (scripts SQL) | ✅ Alembic |
| Escalado y caché | — | ✅ réplicas + caché en inscripciones |
| Monitoreo, alertas y respaldos | — | ✅ |
