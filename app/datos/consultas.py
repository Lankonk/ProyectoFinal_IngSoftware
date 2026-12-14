"""Consultas a la base de datos que alimentan al motor y a la interfaz.

Cada función abre su propia conexión, salvo que se le pase una con el
parámetro `conexion` (útil para hacer varias consultas seguidas o en pruebas).
Todas devuelven los modelos de `app.modelos`, nunca filas crudas.
"""

from collections.abc import Callable, Sequence
from typing import Any, TypeVar

import psycopg

from app.datos.conexion import conectar
from app.modelos import Grupo, Materia, Sesion

T = TypeVar("T")

SQL_CARRERAS = """
    SELECT c.id,
           c.nombre,
           EXISTS (SELECT 1 FROM plan_materia pm WHERE pm.carrera_id = c.id) AS tiene_plan
    FROM carreras c
    -- Orden alfabético sin distinguir mayúsculas, igual en cualquier servidor
    -- (sin COLLATE el orden depende del idioma configurado en Postgres).
    ORDER BY lower(c.nombre) COLLATE "C"
"""

SQL_MATERIAS_DEL_PLAN = """
    SELECT m.clave,
           m.nombre,
           m.creditos,
           pm.semestre,
           COALESCE(
               array_agg(p.requisito_clave ORDER BY p.requisito_clave)
                   FILTER (WHERE p.requisito_clave IS NOT NULL),
               '{}'
           ) AS prerrequisitos
    FROM plan_materia pm
    JOIN materias m ON m.clave = pm.materia_clave
    LEFT JOIN prerrequisitos p ON p.materia_clave = m.clave
    WHERE pm.carrera_id = %s
    GROUP BY m.clave, m.nombre, m.creditos, pm.semestre
    ORDER BY pm.semestre, m.clave
"""

SQL_GRUPOS_DE_MATERIAS = """
    SELECT g.id, g.materia_clave, g.numero, g.profesor,
           s.dia, s.hora_inicio, s.hora_fin, s.tipo, s.salon
    FROM grupos g
    JOIN periodos p ON p.id = g.periodo_id AND p.activo
    JOIN sesiones s ON s.grupo_id = g.id
    WHERE g.materia_clave = ANY(%s)
    ORDER BY g.materia_clave, g.numero, s.dia, s.hora_inicio
"""


def _ejecutar(
    sql: str,
    parametros: Sequence[Any],
    procesar: Callable[[list[tuple]], T],
    conexion: psycopg.Connection | None,
) -> T:
    """Ejecuta `sql` con la conexión dada (o una nueva) y procesa las filas."""
    if conexion is not None:
        return procesar(conexion.execute(sql, parametros).fetchall())
    with conectar() as nueva:
        return procesar(nueva.execute(sql, parametros).fetchall())


def listar_carreras(conexion: psycopg.Connection | None = None) -> list[tuple[int, str, bool]]:
    """Todas las carreras como (id, nombre, tiene_plan), ordenadas por nombre.

    `tiene_plan` es False para las carreras que aparecen en el selector pero
    todavía no tienen plan de estudios cargado.
    """
    return _ejecutar(SQL_CARRERAS, (), lambda filas: [tuple(f) for f in filas], conexion)


def materias_del_plan(
    carrera_id: int, conexion: psycopg.Connection | None = None
) -> list[Materia]:
    """Materias del plan de una carrera, ordenadas por semestre y clave.

    Devuelve todos los semestres; la interfaz filtra por el semestre del alumno
    (o los usa para que agregue materias). Si la carrera no tiene plan, regresa [].
    """
    def a_materias(filas: list[tuple]) -> list[Materia]:
        return [
            Materia(clave=clave, nombre=nombre, creditos=creditos, semestre=semestre,
                    prerrequisitos=tuple(prerrequisitos))
            for clave, nombre, creditos, semestre, prerrequisitos in filas
        ]

    return _ejecutar(SQL_MATERIAS_DEL_PLAN, (carrera_id,), a_materias, conexion)


def grupos_de_materias(
    claves: Sequence[str], conexion: psycopg.Connection | None = None
) -> dict[str, list[Grupo]]:
    """Grupos del periodo activo de cada materia, con todas sus sesiones.

    El diccionario tiene una entrada por cada clave pedida, en el mismo orden.
    Una materia sin grupos en el periodo activo aparece con una lista vacía,
    para que la interfaz pueda avisarle al alumno.
    """
    claves = list(dict.fromkeys(claves))  # sin repetidos, conservando el orden

    def a_grupos(filas: list[tuple]) -> dict[str, list[Grupo]]:
        datos: dict[int, dict[str, Any]] = {}
        for gid, materia, numero, profesor, dia, inicio, fin, tipo, salon in filas:
            grupo = datos.setdefault(
                gid, {"materia": materia, "numero": numero, "profesor": profesor, "sesiones": []}
            )
            grupo["sesiones"].append(
                Sesion(dia=dia, hora_inicio=inicio, hora_fin=fin, tipo=tipo, salon=salon)
            )

        resultado: dict[str, list[Grupo]] = {clave: [] for clave in claves}
        for gid, g in datos.items():
            resultado[g["materia"]].append(
                Grupo(id=gid, materia_clave=g["materia"], numero=g["numero"],
                      profesor=g["profesor"], sesiones=tuple(g["sesiones"]))
            )
        return resultado

    if not claves:
        return {}
    return _ejecutar(SQL_GRUPOS_DE_MATERIAS, (claves,), a_grupos, conexion)
