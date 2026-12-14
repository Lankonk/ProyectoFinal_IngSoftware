"""Métricas de un horario y criterios para ordenarlos."""

from collections import defaultdict
from collections.abc import Callable, Iterable
from datetime import time

from app.modelos import Horario
from app.motor.filtros import sesiones


def _minutos(t: time) -> int:
    return t.hour * 60 + t.minute


def _bloques_por_dia(horario: Horario) -> dict[int, list[tuple[int, int]]]:
    """Para cada día con clase, sus bloques (inicio, fin) en minutos, ordenados."""
    dias: dict[int, list[tuple[int, int]]] = defaultdict(list)
    for s in sesiones(horario):
        dias[s.dia].append((_minutos(s.hora_inicio), _minutos(s.hora_fin)))
    return {dia: sorted(bloques) for dia, bloques in dias.items()}


def horas_muertas(horario: Horario) -> int:
    """Minutos libres entre clases del mismo día, sumados en toda la semana."""
    total = 0
    for bloques in _bloques_por_dia(horario).values():
        fin_anterior = bloques[0][1]
        for inicio, fin in bloques[1:]:
            total += max(0, inicio - fin_anterior)
            fin_anterior = max(fin_anterior, fin)
    return total


def dias_con_clase(horario: Horario) -> int:
    """Cuántos días de la semana hay que ir al ITAM."""
    return len(_bloques_por_dia(horario))


def hora_salida(horario: Horario) -> int:
    """La hora más tardía de salida en la semana, en minutos desde medianoche."""
    return max((fin for bloques in _bloques_por_dia(horario).values() for _, fin in bloques), default=0)


def salida_promedio(horario: Horario) -> float:
    """Promedio de la hora de salida de cada día con clase, en minutos."""
    dias = _bloques_por_dia(horario)
    if not dias:
        return 0.0
    return sum(max(fin for _, fin in bloques) for bloques in dias.values()) / len(dias)


# Cada criterio ordena por su métrica principal y desempata con las demás,
# para que el resultado no dependa del orden en que salieron del generador.
CRITERIOS: dict[str, Callable[[Horario], tuple]] = {
    "horas_muertas": lambda h: (horas_muertas(h), dias_con_clase(h), hora_salida(h)),
    "dias": lambda h: (dias_con_clase(h), horas_muertas(h), hora_salida(h)),
    "salida_temprano": lambda h: (hora_salida(h), salida_promedio(h), horas_muertas(h)),
}


def ordenar(horarios: Iterable[Horario], criterio: str) -> list[Horario]:
    """Ordena los horarios del mejor al peor según el criterio.

    Criterios: "horas_muertas" (menos tiempo libre entre clases), "dias" (menos
    días en el ITAM) y "salida_temprano" (la salida más tardía de la semana es
    la más temprana posible). El orden es estable.
    """
    if criterio not in CRITERIOS:
        opciones = ", ".join(CRITERIOS)
        raise ValueError(f"criterio desconocido: {criterio!r} (opciones: {opciones})")
    return sorted(horarios, key=CRITERIOS[criterio])
