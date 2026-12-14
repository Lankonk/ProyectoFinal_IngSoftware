"""Filtros que se aplican DESPUÉS de generar los horarios.

Se filtra al final (y no durante la generación) para que el alumno pueda mover
los filtros sin volver a generar y sin perder combinaciones.
"""

from collections.abc import Iterable
from datetime import time

from app.modelos import Horario, Sesion


def sesiones(horario: Horario) -> list[Sesion]:
    """Todas las sesiones de un horario (teoría y laboratorio de cada grupo)."""
    return [s for grupo in horario for s in grupo.sesiones]


def _normalizar(nombre: str) -> str:
    return " ".join(nombre.split()).casefold()


def filtrar(
    horarios: Iterable[Horario],
    *,
    hora_minima: time | None = None,
    hora_maxima: time | None = None,
    dias_libres: Iterable[int] = (),
    evitar_profesores: Iterable[str] = (),
) -> list[Horario]:
    """Deja solo los horarios que cumplen todas las condiciones dadas.

    - hora_minima: ninguna clase empieza antes de esa hora (ej. "nada antes de las 9").
    - hora_maxima: ninguna clase termina después de esa hora.
    - dias_libres: días sin ninguna clase (1 = lunes ... 6 = sábado).
    - evitar_profesores: ningún grupo con esos profesores (sin importar
      mayúsculas ni espacios de más).

    Los filtros que no se pasan no se aplican. Conserva el orden de entrada.
    """
    libres = set(dias_libres)
    evitar = {_normalizar(p) for p in evitar_profesores}

    def cumple(horario: Horario) -> bool:
        if evitar and any(_normalizar(g.profesor) in evitar for g in horario):
            return False
        for s in sesiones(horario):
            if hora_minima is not None and s.hora_inicio < hora_minima:
                return False
            if hora_maxima is not None and s.hora_fin > hora_maxima:
                return False
            if s.dia in libres:
                return False
        return True

    return [h for h in horarios if cumple(h)]
