"""Prueba de integración del flujo completo (Prueba 3 de la Definición de 3 pruebas).

Carrera y semestre -> materias del plan -> grupos de la base -> generador ->
filtros -> orden. Usa los datos ficticios de db/init, así que necesita la base
levantada (docker compose up -d). Si no hay conexión, se omite en vez de fallar.
"""

import itertools
from datetime import time

import pytest

psycopg = pytest.importorskip("psycopg")

from app.datos import conectar, grupos_de_materias, listar_carreras, materias_del_plan  # noqa: E402
from app.motor import filtrar, generar_horarios, hay_traslape, ordenar  # noqa: E402
from app.motor.filtros import sesiones  # noqa: E402

# Horarios sin traslapes esperados, según el comentario de db/init/04_oferta.sql.
ESPERADOS = {
    ("Actuaría", 1): 700,
    ("Actuaría", 2): 484,
    ("Actuaría", 3): 767,
    ("Actuaría", 4): 393,
    ("Ingeniería en Computación", 1): 502,
    ("Ingeniería en Computación", 2): 332,
    ("Ingeniería en Computación", 3): 449,
    ("Ingeniería en Computación", 4): 279,
    ("Economía", 1): 718,
    ("Economía", 2): 428,
    ("Economía", 3): 443,
    ("Economía", 4): 262,
}


@pytest.fixture(scope="module")
def conexion():
    try:
        with conectar() as con:
            yield con
    except psycopg.OperationalError as error:
        pytest.skip(f"no hay conexión a la base de datos: {error}")


@pytest.fixture(scope="module")
def carreras(conexion):
    return {nombre: id_ for id_, nombre, _ in listar_carreras(conexion)}


def flujo(conexion, carrera_id, semestre):
    """Lo que hace la app cuando un alumno que va a tiempo pide su horario."""
    claves = [m.clave for m in materias_del_plan(carrera_id, conexion) if m.semestre == semestre]
    grupos = grupos_de_materias(claves, conexion)
    return claves, generar_horarios(grupos)


def sin_traslapes(horario):
    return all(not hay_traslape(a, b) for a, b in itertools.combinations(horario, 2))


@pytest.mark.parametrize(("carrera", "semestre"), list(ESPERADOS))
def test_flujo_completo_genera_horarios_validos(conexion, carreras, carrera, semestre):
    claves, horarios = flujo(conexion, carreras[carrera], semestre)

    assert claves, "el semestre debe tener materias en el plan"
    assert len(horarios) == ESPERADOS[(carrera, semestre)]
    for h in horarios:
        assert [g.materia_clave for g in h] == claves  # un grupo por materia, en orden
        assert sin_traslapes(h)


def test_filtrar_y_ordenar_sobre_datos_reales(conexion, carreras):
    _, horarios = flujo(conexion, carreras["Ingeniería en Computación"], 1)

    filtrados = filtrar(horarios, hora_minima=time(8, 30), dias_libres=[5])
    assert 0 < len(filtrados) < len(horarios)
    for h in filtrados:
        assert all(s.hora_inicio >= time(8, 30) and s.dia != 5 for s in sesiones(h))

    ordenados = ordenar(filtrados, "horas_muertas")
    assert sorted(ordenados, key=id) == sorted(filtrados, key=id)  # mismos horarios


def test_carrera_sin_plan_no_genera_horarios(conexion, carreras):
    _, horarios = flujo(conexion, carreras["Derecho"], 1)
    assert horarios == []
