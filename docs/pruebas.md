# Definición de 3 pruebas

Las tres pruebas cubren, de abajo hacia arriba, lo que hace que la app sea confiable: que detecte bien los
traslapes, que genere exactamente los horarios correctos y que el flujo completo funcione con la base de datos.
Las tres están automatizadas con pytest y corren en cada Pull Request con GitHub Actions ([devops.md](devops.md)).

| # | Prueba | Tipo | Qué protege | Archivo |
|---|---|---|---|---|
| 1 | Detección de traslapes | Unitaria | `hay_traslape` y `sesiones_se_traslapan` | [`tests/test_traslapes.py`](../tests/test_traslapes.py) |
| 2 | Generación de horarios | Unitaria, con datos conocidos y aleatorios | `generar_horarios` | [`tests/test_generador.py`](../tests/test_generador.py) |
| 3 | Flujo completo | Integración, contra PostgreSQL | Datos → generador → filtros → orden | [`tests/test_integracion.py`](../tests/test_integracion.py) |

---

## Prueba 1: Detección de traslapes

**Objetivo:** comprobar que la app sabe cuándo dos grupos chocan. Es la base de todo: si falla, la app
mostraría horarios imposibles o descartaría horarios válidos.

**Qué se prueba:** `sesiones_se_traslapan` (dos bloques de clase) y `hay_traslape` (dos grupos, con todas sus
sesiones de teoría y laboratorio).

| Caso | Entrada | Resultado esperado |
|---|---|---|
| Se cruzan el mismo día | Lunes 8:30–10:00 y lunes 9:00–11:00 | Traslape |
| Días distintos | Lunes y martes a la misma hora | Sin traslape |
| Contiguas | Una termina a las 10:00 y la otra empieza a las 10:00 | Sin traslape |
| Una dentro de otra | 7:00–12:00 y 9:00–10:00 | Traslape |
| Idénticas | La misma sesión dos veces | Traslape |
| Simetría | A contra B y B contra A | Mismo resultado |
| Choque solo con el laboratorio | Las teorías no chocan, pero el laboratorio de un grupo sí | Traslape |
| Teoría y laboratorio en días distintos | Dos grupos que nunca coinciden | Sin traslape |
| Grupo sin sesiones | Un grupo vacío contra otro | Sin traslape |
| Datos inválidos | Día 0 o 7, fin antes del inicio, tipo "taller" | Error al crear la sesión |

**Criterio de aceptación:** los 15 casos pasan.

## Prueba 2: Generación de horarios

**Objetivo:** comprobar que el generador devuelve **exactamente** todos los horarios válidos: ni uno de más (con
traslapes o repetidos) ni uno de menos.

**Qué se prueba:** `generar_horarios`, que arma las combinaciones con backtracking.

**Datos conocidos.** 3 materias con 3, 2 y 2 grupos dan 12 combinaciones posibles. Hay 3 choques a propósito
(uno de ellos con un laboratorio), así que solo 5 son válidas:

| Materia | Grupos |
|---|---|
| Cálculo | 1: lunes 7:00 · 2: lunes 8:30 · 3: lunes 10:00 |
| Álgebra | 4: lunes 8:30 · 5: martes 7:00 |
| Programación | 6: lunes 7:00 + laboratorio el viernes · 7: martes 7:00 |

Resultado esperado: exactamente los horarios (1, 4, 7), (2, 5, 6), (3, 4, 6), (3, 4, 7) y (3, 5, 6).

**Otros casos**

| Caso | Resultado esperado |
|---|---|
| Ningún horario generado tiene traslapes | Se cumple en todos |
| Cada horario tiene un grupo por materia, en el orden pedido | Se cumple en todos |
| Horarios repetidos | Ninguno |
| Una sola materia | Un horario por grupo |
| Sin materias, o una materia sin grupos | Lista vacía |
| Todos los grupos chocan | Lista vacía |
| Límite de 2, de 0 y de 100 | 2, 0 y 5 horarios |
| 30 ofertas aleatorias de 2 a 5 materias | El mismo resultado que probar todas las combinaciones por fuerza bruta |
| 6 materias de 5 grupos que nunca chocan | 15,625 horarios (5⁶) |

**Criterio de aceptación:** los 11 casos pasan. La comparación con fuerza bruta usa una semilla fija, así que
siempre prueba las mismas 30 ofertas.

## Prueba 3: Flujo completo con la base de datos

**Objetivo:** comprobar que las capas funcionan juntas con los datos reales del prototipo, tal como lo hace la
app cuando un alumno que va a tiempo pide su horario.

**Qué se prueba:** carrera y semestre → materias del plan → grupos del periodo activo en PostgreSQL →
generador → filtros → orden.

**Precondición:** PostgreSQL levantado con los scripts de `db/init/` (`docker compose up -d`). Sin base, la
prueba se marca como omitida en lugar de fallar; en GitHub Actions siempre hay base.

| Caso | Entrada | Resultado esperado |
|---|---|---|
| 3 carreras × 4 semestres | Las materias del semestre según el plan | El número exacto de horarios que dan los datos ficticios (por ejemplo, 700 para Actuaría en 1.er semestre y 262 para Economía en 4.º). Cada horario tiene un grupo por materia y ningún traslape |
| Filtrar y ordenar | Computación, 1.er semestre, nada antes de las 8:30 y viernes libre | Quedan menos horarios que el total, pero más de 0. Ninguno empieza antes de las 8:30 ni tiene clase el viernes. Ordenar no agrega ni quita horarios |
| Carrera sin plan | Derecho, 1.er semestre | Ningún horario |

**Criterio de aceptación:** los 14 casos pasan (12 combinaciones de carrera y semestre, más 2).

## Cómo se corren

```bash
docker compose up -d
pip install -r requirements-dev.txt
pytest tests/test_traslapes.py tests/test_generador.py tests/test_integracion.py
```

Además de estas tres, el repositorio tiene pruebas de la capa de datos, de los filtros y el orden, y de las dos
pantallas de la interfaz. GitHub Actions corre todas en cada Pull Request y en cada push a `main`.
