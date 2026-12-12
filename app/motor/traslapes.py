"""Detección de traslapes entre sesiones y entre grupos."""

from app.modelos import Grupo, Sesion


def sesiones_se_traslapan(a: Sesion, b: Sesion) -> bool:
    """True si dos sesiones ocurren el mismo día y sus horas se cruzan.

    Los intervalos son semiabiertos [inicio, fin): una clase que termina a las
    10:00 y otra que empieza a las 10:00 NO se traslapan.
    """
    return a.dia == b.dia and a.hora_inicio < b.hora_fin and b.hora_inicio < a.hora_fin


def hay_traslape(a: Grupo, b: Grupo) -> bool:
    """True si alguna sesión del grupo `a` se traslapa con alguna del grupo `b`.

    Se comparan todas las sesiones (teoría y laboratorio) porque un grupo es una
    sola unidad: elegirlo implica asistir a todas sus sesiones.
    """
    return any(sesiones_se_traslapan(sa, sb) for sa in a.sesiones for sb in b.sesiones)
