# Arquitectura

El generador de horarios es un **monolito en capas escrito en Python**: una sola aplicación con la interfaz en
Streamlit, un motor que arma los horarios y una capa de datos que lee de PostgreSQL. Primero se describe el
prototipo que está en este repositorio y al final la propuesta para producción en el ITAM.

## 1. Vista general del prototipo

```mermaid
flowchart TB
    alumno(["Alumno en el navegador"])

    subgraph app["Aplicación Python"]
        ui["Interfaz: app/ui (Streamlit)"]
        motor["Motor: app/motor (Python puro)"]
        datos["Datos: app/datos (psycopg)"]
        modelos["Modelos compartidos: app/modelos.py"]
    end

    db[("PostgreSQL 16 en Docker")]

    alumno --> ui
    ui --> motor
    ui --> datos
    datos --> db
    motor -.-> modelos
    datos -.-> modelos
    ui -.-> modelos
```

## 2. Capas

| Capa | Carpeta | Qué hace | Depende de |
|---|---|---|---|
| Interfaz | `app/ui` | Pantallas de selección y de resultados. `principal.py` dibuja con Streamlit; `seleccion.py` y `resultados.py` tienen la lógica de cada pantalla como funciones puras. | Motor, datos y modelos |
| Motor | `app/motor` | Detecta traslapes, genera las combinaciones, las filtra y las ordena. | Solo modelos |
| Datos | `app/datos` | Se conecta a PostgreSQL y convierte cada consulta en modelos. | Modelos y psycopg |
| Modelos | `app/modelos.py` | `Sesion`, `Grupo`, `Materia` y `Horario`, compartidos por las tres capas. | Nada |

**Reglas de dependencia**

- El motor no sabe que existe una base de datos ni una interfaz. Por eso sus pruebas corren sin Docker y sin
  Streamlit.
- La capa de datos solo devuelve modelos; nunca filas sueltas de SQL.
- La interfaz es la única que junta las demás capas. Solo importa psycopg para atrapar el error de conexión y
  mostrar un mensaje.

## 3. Motor

| Módulo | Responsabilidad |
|---|---|
| `traslapes.py` | Dice si dos sesiones o dos grupos chocan en día y hora. |
| `generador.py` | Genera todas las combinaciones de un grupo por materia sin traslapes, con backtracking: en cuanto un grupo choca, descarta esa rama completa. Explora primero las materias con menos grupos para podar antes. Acepta un límite de resultados. |
| `filtros.py` | Deja solo los horarios que cumplen hora mínima, hora máxima, días libres y profesores a evitar. Conserva el orden. |
| `orden.py` | Calcula horas muertas, días con clase y hora de salida, y ordena con tres criterios; cada uno desempata con los otros dos. |

## 4. Modelo de datos

7 tablas, creadas por `db/init/01_schema.sql`:

| Tabla | Contenido |
|---|---|
| `carreras` | Todas las carreras de licenciatura del ITAM. |
| `materias` | Clave, nombre y créditos. |
| `plan_materia` | Qué materias tiene cada carrera y en qué semestre. Una carrera sin renglones aquí no tiene plan cargado. |
| `prerrequisitos` | Qué materias pide cada materia. |
| `periodos` | Periodos escolares; solo uno puede estar activo. |
| `grupos` | Oferta de cada materia en un periodo: número de grupo y profesor. |
| `sesiones` | Bloques semanales de cada grupo: día, horas, salón y si es teoría o laboratorio. |

La teoría y el laboratorio de un grupo son sesiones del mismo grupo, así que el motor los trata como una sola
unidad. Los datos del prototipo son ficticios: 3 carreras con plan (Actuaría, Computación y Economía) y la oferta
de un periodo.

## 5. Flujo de una interacción

Streamlit vuelve a ejecutar el script completo cada vez que el alumno mueve algo. Para que eso sea rápido:

1. Las carreras, el plan de cada carrera y los horarios generados se guardan con `st.cache_data`. Los horarios
   se guardan por combinación de materias, así que mover un filtro o el orden no vuelve a consultar ni a generar.
2. En cada interacción solo se filtra y se ordena la lista ya generada.
3. El generador se detiene en 20,000 horarios y la pantalla solo ofrece los 50 mejores.

## 6. Decisiones de diseño

| Decisión | Alternativa descartada | Por qué |
|---|---|---|
| Monolito en Streamlit | Interfaz web separada con una API | Un solo lenguaje y un solo proceso; alcanza para el prototipo y para el volumen estimado. |
| Generar todas las combinaciones y filtrar después | Filtrar durante la generación | El alumno puede mover los filtros sin volver a generar y sin perder combinaciones. |
| Motor en Python puro | Lógica dentro de las pantallas o en SQL | Se prueba solo, sin base de datos ni interfaz. |
| Modelos inmutables (`dataclass(frozen=True)`) | Diccionarios | El motor no puede modificarlos por error y se pueden usar en conjuntos y como llaves de diccionarios. |
| Prerrequisitos solo como aviso | Validarlos | La app no tiene el historial del alumno. |
| Sin inicio de sesión | Cuenta institucional | No se guarda nada del alumno; no hace falta identificarlo. |
| Scripts SQL de inicio | Migraciones | Suficiente para el prototipo; en producción se usarían migraciones con Alembic ([devops.md](devops.md)). |

## 7. Tecnologías

| Pieza | Tecnología |
|---|---|
| Lenguaje | Python 3.11 |
| Interfaz | Streamlit |
| Base de datos | PostgreSQL 16 en Docker (`docker-compose.yml`) |
| Acceso a datos | psycopg 3 |
| Pruebas | pytest, con `AppTest` de Streamlit para las pantallas |
| Integración continua | GitHub Actions ([devops.md](devops.md)) |

## 8. Propuesta para producción

En el ITAM la app se alojaría en sus propios servidores, sin inicio de sesión:

```mermaid
flowchart LR
    alumnos(["Alumnos"])
    lb["Balanceador con sesiones fijas"]
    app1["App: réplica 1"]
    app2["App: réplica 2"]
    db[("PostgreSQL")]
    importador["Importador de la oferta"]
    escolares(["Servicios Escolares y TI"])

    alumnos --> lb
    lb --> app1
    lb --> app2
    app1 --> db
    app2 --> db
    escolares --> importador
    importador --> db
```

- **2 máquinas virtuales para la app** (4 vCPU y 8 GB cada una) y **1 para PostgreSQL** (2 vCPU y 4 GB),
  dimensionadas para el pico de alrededor de 260 sesiones simultáneas del [estimado de usuarios](estimado-usuarios.md).
- **Balanceador con sesiones fijas** (nginx o HAProxy): el estado de cada sesión de Streamlit vive en una sola
  réplica, así que cada alumno debe llegar siempre a la misma.
- **Importador de la oferta:** valida y carga cada periodo el archivo que exporta Servicios Escolares
  (caso de uso [Cargar la oferta del periodo](casos-de-uso.md#cargar-la-oferta-del-periodo-producción)).
- **Caché compartida:** el importador precalcula los horarios de cada carrera y semestre, que son los que piden
  los alumnos que van a tiempo.
- El código de las capas no cambia: lo nuevo es el importador, la caché compartida y el despliegue. Su costo está en
  [costos.md](costos.md).
