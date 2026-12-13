"""Pruebas de generar_horarios (Prueba 2 de la Definición de 3 pruebas).

Con datos conocidos, el generador debe producir exactamente N horarios válidos.
"""

import itertools
import random
from datetime import time

from app.modelos import Grupo, Sesion
from app.motor import generar_horarios, hay_traslape


def s(dia, inicio, fin, tipo="teoria"):
    return Sesion(dia=dia, hora_inicio=time(*inicio), hora_fin=time(*fin), tipo=tipo, salon="A1")


def g(id_, materia, *sesiones):
    return Grupo(id=id_, materia_clave=materia, numero=f"{id_:03}", profesor=f"Prof {id_}", sesiones=sesiones)


def ids(horarios):
    return {tuple(grupo.id for grupo in h) for h in horarios}


def sin_traslapes(horario):
    return all(not hay_traslape(a, b) for a, b in itertools.combinations(horario, 2))


# Datos conocidos: 3 x 2 x 2 = 12 combinaciones posibles, de las cuales 5 son válidas.
#   Choques: 1-6 (lunes 7:00), 2-4 (lunes 8:30), 5-7 (martes 7:00).
CALCULO = [
    g(1, "CAL", s(1, (7, 0), (8, 30))),
    g(2, "CAL", s(1, (8, 30), (10, 0))),
    g(3, "CAL", s(1, (10, 0), (11, 30))),
]
ALGEBRA = [
    g(4, "ALG", s(1, (8, 30), (10, 0))),
    g(5, "ALG", s(2, (7, 0), (8, 30))),
]
PROGRAMACION = [
    g(6, "PRO", s(1, (7, 0), (8, 30)), s(5, (9, 0), (11, 0), tipo="laboratorio")),
    g(7, "PRO", s(2, (7, 0), (8, 30))),
]
DATOS = {"CAL": CALCULO, "ALG": ALGEBRA, "PRO": PROGRAMACION}
ESPERADOS = {(1, 4, 7), (2, 5, 6), (3, 4, 6), (3, 4, 7), (3, 5, 6)}


def test_datos_conocidos_dan_exactamente_los_horarios_esperados():
    horarios = generar_horarios(DATOS)
    assert len(horarios) == 5
    assert ids(horarios) == ESPERADOS


def test_ningun_horario_tiene_traslapes():
    assert all(sin_traslapes(h) for h in generar_horarios(DATOS))


def test_horarios_respetan_el_orden_de_las_materias():
    for h in generar_horarios(DATOS):
        assert [grupo.materia_clave for grupo in h] == ["CAL", "ALG", "PRO"]


def test_no_hay_horarios_repetidos():
    horarios = generar_horarios(DATOS)
    assert len(horarios) == len(set(horarios))


def test_una_materia_devuelve_todos_sus_grupos():
    assert ids(generar_horarios({"CAL": CALCULO})) == {(1,), (2,), (3,)}


def test_sin_materias_devuelve_lista_vacia():
    assert generar_horarios({}) == []


def test_materia_sin_grupos_devuelve_lista_vacia():
    assert generar_horarios({"CAL": CALCULO, "ALG": []}) == []


def test_todos_chocan_devuelve_lista_vacia():
    a = g(1, "A", s(3, (9, 0), (10, 0)))
    b = g(2, "B", s(3, (9, 30), (11, 0)))
    assert generar_horarios({"A": [a], "B": [b]}) == []


def test_limite_corta_la_busqueda():
    assert len(generar_horarios(DATOS, limite=2)) == 2
    assert generar_horarios(DATOS, limite=0) == []
    assert len(generar_horarios(DATOS, limite=100)) == 5


def test_coincide_con_fuerza_bruta_en_datos_aleatorios():
    """El backtracking debe encontrar lo mismo que probar todas las combinaciones."""
    rng = random.Random(2026)
    siguiente_id = itertools.count(1)
    for _ in range(30):
        datos = {}
        for m in range(rng.randint(2, 5)):
            grupos = []
            for _ in range(rng.randint(1, 4)):
                sesiones = []
                for _ in range(rng.randint(1, 3)):
                    inicio = rng.randint(7, 19)
                    sesiones.append(s(rng.randint(1, 6), (inicio, 0), (inicio + rng.choice([1, 2]), 0)))
                grupos.append(g(next(siguiente_id), f"M{m}", *sesiones))
            datos[f"M{m}"] = grupos

        esperados = {c for c in itertools.product(*datos.values()) if sin_traslapes(c)}
        assert set(generar_horarios(datos)) == esperados


def test_caso_grande_del_readme():
    """6 materias x 5 grupos = 15,625 combinaciones sin traslapes posibles."""
    datos = {}
    siguiente_id = itertools.count(1)
    for dia in range(1, 7):  # cada materia en su propio día: nunca chocan
        datos[f"M{dia}"] = [
            g(next(siguiente_id), f"M{dia}", s(dia, (7 + 2 * k, 0), (8 + 2 * k, 30))) for k in range(5)
        ]
    assert len(generar_horarios(datos)) == 5**6
