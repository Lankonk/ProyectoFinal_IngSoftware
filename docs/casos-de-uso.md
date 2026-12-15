# Casos de uso

El generador de horarios ayuda a los alumnos de licenciatura del ITAM a armar su horario antes de la inscripción:
elige sus materias y la app le muestra todas las combinaciones de grupos sin traslapes, para que las filtre, las
ordene y escoja la que más le conviene. No sustituye a la inscripción ni pide inicio de sesión.

## Actores

| Actor | Descripción |
|---|---|
| **Alumno** | Alumno de licenciatura que planea su horario en los días previos a su inscripción. |
| **Servicios Escolares** | Exporta cada periodo la oferta de grupos del sistema del ITAM. |
| **TI del ITAM** | Valida y carga la oferta y los planes de estudio, y opera los servidores. |

## Diagrama

```mermaid
flowchart LR
    alumno(["Alumno"])
    escolares(["Servicios Escolares"])
    ti(["TI del ITAM"])

    subgraph app["Generador de horarios"]
        carrera("Indicar carrera y semestre")
        materias("Armar la lista de materias")
        generar("Generar horarios")
        filtrar("Filtrar horarios")
        ordenar("Ordenar horarios")
        consultar("Consultar un horario")
        oferta("Cargar la oferta del periodo")
        planes("Actualizar planes de estudio")
    end

    alumno --> carrera
    alumno --> materias
    alumno --> filtrar
    alumno --> ordenar
    alumno --> consultar
    materias -. incluye .-> generar
    escolares --> oferta
    ti --> oferta
    ti --> planes
```

## Resumen

| Caso de uso | Actor | En el prototipo |
|---|---|---|
| Indicar carrera y semestre | Alumno | Sí |
| Armar la lista de materias | Alumno | Sí |
| Generar horarios | Alumno (automático) | Sí |
| Filtrar horarios | Alumno | Sí |
| Ordenar horarios | Alumno | Sí |
| Consultar un horario | Alumno | Sí |
| Cargar la oferta del periodo | Servicios Escolares y TI | No: en el prototipo la oferta se carga con los scripts de `db/init/` |
| Actualizar planes de estudio | TI | No: en el prototipo los planes se cargan con los scripts de `db/init/` |

---

## Indicar carrera y semestre

**Actor:** Alumno.
**Precondición:** la base de datos está disponible y hay un periodo activo.

**Flujo principal**

1. El alumno abre la app.
2. La app muestra la lista de todas las carreras de licenciatura del ITAM.
3. El alumno elige su carrera.
4. La app muestra los semestres del plan de esa carrera y la pregunta "¿Vas a tiempo?".
5. El alumno elige su semestre y responde si va a tiempo con su plan.
6. Continúa en [Armar la lista de materias](#armar-la-lista-de-materias).

**Flujos alternos**

- **3a. La carrera no tiene plan cargado:** la app muestra "El plan de estudios de esta carrera aún no está
  disponible." y no deja continuar.
- **1a. No hay conexión con la base de datos:** la app muestra un mensaje de error y pide recargar la página.

**Postcondición:** la app conoce la carrera, el semestre y si el alumno va a tiempo.

## Armar la lista de materias

**Actor:** Alumno.
**Precondición:** terminó [Indicar carrera y semestre](#indicar-carrera-y-semestre).

**Flujo principal (el alumno va a tiempo)**

1. La app precarga en la lista las materias que el plan marca para su semestre.
2. El alumno agrega o quita materias. Solo puede elegir materias de su propio plan.
3. La app muestra el total de créditos de la lista.
4. En cuanto la lista tiene al menos una materia, se ejecuta [Generar horarios](#generar-horarios).

**Flujos alternos**

- **1a. El alumno no va a tiempo:** la lista empieza vacía y la app le muestra como sugerencia las materias de su
  semestre. El alumno arma la lista a mano.
- **2a. El alumno no va a tiempo y elige una materia con prerrequisitos:** la app muestra un aviso con los
  prerrequisitos de esa materia. Es solo informativo: no se valida contra su historial.
- **2b. El alumno cambia de carrera, semestre o respuesta:** la lista se reinicia.

**Postcondición:** hay una lista de materias elegidas.

## Generar horarios

**Actor:** Alumno (se ejecuta solo, al cambiar la lista de materias).
**Precondición:** la lista de [Armar la lista de materias](#armar-la-lista-de-materias) tiene al menos una materia.

**Flujo principal**

1. La app consulta los grupos del periodo activo de las materias elegidas. Cada grupo incluye su teoría y su
   laboratorio, que se toman como una sola unidad.
2. La app genera todas las combinaciones de un grupo por materia sin traslapes.
3. La app guarda el resultado en caché: si el alumno solo mueve filtros u orden, no se vuelve a generar.
4. Continúa en [Filtrar horarios](#filtrar-horarios), [Ordenar horarios](#ordenar-horarios) y [Consultar un horario](#consultar-un-horario).

**Flujos alternos**

- **1a. Alguna materia no tiene grupos en el periodo:** la app indica cuáles son y pide quitarlas de la lista.
- **2a. No existe ninguna combinación sin traslapes:** la app pide quitar una materia.
- **2b. Hay más de 20,000 combinaciones:** la app se detiene en las primeras 20,000 y avisa que solo muestra esas.

**Postcondición:** existe la lista de horarios posibles de esas materias.

## Filtrar horarios

**Actor:** Alumno.
**Precondición:** [Generar horarios](#generar-horarios) dio al menos un horario.

**Flujo principal**

1. La app muestra los filtros, todos vacíos al inicio:
   - **Nada antes de las:** hora mínima de entrada.
   - **Nada después de las:** hora máxima de salida.
   - **Días libres:** días sin ninguna clase.
   - **Evitar profesores:** grupos que no quiere.
2. El alumno ajusta los filtros que quiera.
3. La app deja solo los horarios que cumplen todos los filtros y muestra cuántos quedan del total.

**Flujos alternos**

- **3a. Ningún horario cumple los filtros:** la app lo indica y sugiere quitar alguno.

**Postcondición:** queda la lista de horarios que cumplen los filtros.

## Ordenar horarios

**Actor:** Alumno.
**Precondición:** [Filtrar horarios](#filtrar-horarios) dejó al menos un horario.

**Flujo principal**

1. El alumno elige un criterio:
   - **Menos horas muertas:** menos tiempo libre entre clases.
   - **Menos días en el ITAM.**
   - **Salir más temprano:** la salida más tardía de la semana es la más temprana posible.
2. La app ordena los horarios del mejor al peor. Los empates se resuelven con los otros dos criterios.

**Postcondición:** los horarios quedan ordenados.

## Consultar un horario

**Actor:** Alumno.
**Precondición:** terminó [Ordenar horarios](#ordenar-horarios).

**Flujo principal**

1. La app muestra los 50 mejores horarios según el orden, cada uno con un resumen (días, horas muertas y hora de
   salida).
2. El alumno elige uno.
3. La app lo muestra de dos formas:
   - Una cuadrícula semanal con un color por materia; cada bloque dice la hora, el grupo, si es laboratorio y el
     salón.
   - Una tabla con la materia, su clave, el grupo, el profesor y sus sesiones.
4. El alumno puede elegir otro, o volver a [Armar la lista de materias](#armar-la-lista-de-materias), [Filtrar horarios](#filtrar-horarios) u [Ordenar horarios](#ordenar-horarios) para cambiar materias, filtros u orden.

**Postcondición:** el alumno llega a la inscripción sabiendo qué grupos le convienen.

## Cargar la oferta del periodo (producción)

**Actores:** Servicios Escolares y TI del ITAM.
**Precondición:** el ITAM publicó la oferta de grupos del periodo.

**Flujo principal**

1. Servicios Escolares exporta la oferta de grupos del sistema del ITAM a un archivo.
2. TI carga el archivo en el importador.
3. El importador valida el archivo: horarios bien formados, materias existentes y un solo periodo activo.
4. El importador guarda los grupos y sus sesiones y marca el periodo como activo.
5. El importador precalcula los horarios de cada carrera y semestre para que la app responda rápido el día pico.

**Flujos alternos**

- **3a. El archivo tiene errores:** el importador no carga nada y lista los renglones con problemas para
  corregirlos.

**Postcondición:** los alumnos ven la oferta del periodo nuevo.

## Actualizar planes de estudio (producción)

**Actor:** TI del ITAM.
**Precondición:** un plan de estudios cambió o se agregó una carrera.

**Flujo principal**

1. TI actualiza las materias, su semestre en el plan y sus prerrequisitos.
2. La carrera aparece con su plan en [Indicar carrera y semestre](#indicar-carrera-y-semestre).

**Postcondición:** la app usa el plan vigente de cada carrera.
