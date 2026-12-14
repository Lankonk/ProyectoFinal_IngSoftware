"""Lógica de la pantalla de selección de materias.

Son funciones puras (sin Streamlit ni base de datos) para poder probarlas
por separado; la pantalla en `app/ui/principal.py` solo las llama y dibuja.
"""

from collections.abc import Iterable, Sequence

from app.modelos import Materia


def semestres_del_plan(plan: Iterable[Materia]) -> list[int]:
    """Los semestres que tiene el plan, de menor a mayor."""
    return sorted({m.semestre for m in plan})


def materias_del_semestre(plan: Iterable[Materia], semestre: int) -> list[Materia]:
    """Las materias que el plan marca para ese semestre."""
    return [m for m in plan if m.semestre == semestre]


def seleccion_inicial(plan: Sequence[Materia], semestre: int, a_tiempo: bool) -> list[str]:
    """Claves con las que arranca la lista de materias del alumno.

    Si va a tiempo se cargan las materias de su semestre. Si no, la lista
    empieza vacía y esas materias solo se le muestran como sugerencia.
    """
    if not a_tiempo:
        return []
    return [m.clave for m in materias_del_semestre(plan, semestre)]


def etiqueta(materia: Materia) -> str:
    """Texto con el que se muestra una materia en la lista."""
    return f"{materia.clave} · {materia.nombre} (sem. {materia.semestre})"


def total_creditos(materias: Iterable[Materia]) -> int:
    return sum(m.creditos for m in materias)


def avisos_prerrequisitos(elegidas: Iterable[Materia], plan: Iterable[Materia]) -> list[str]:
    """Un aviso por cada materia elegida que tiene prerrequisitos.

    Solo informa: no se valida contra el historial del alumno.
    """
    nombres = {m.clave: m.nombre for m in plan}
    avisos = []
    for materia in elegidas:
        if not materia.prerrequisitos:
            continue
        requisitos = ", ".join(
            f"{nombres[clave]} ({clave})" if clave in nombres else clave
            for clave in materia.prerrequisitos
        )
        avisos.append(f"{materia.nombre} requiere haber aprobado: {requisitos}.")
    return avisos
