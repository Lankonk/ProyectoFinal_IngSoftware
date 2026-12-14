"""Pruebas de integración de la capa de datos contra la base con datos ficticios.

Necesitan la base levantada (docker compose up -d) con los scripts de db/init.
Si no hay conexión, se marcan como omitidas en vez de fallar.
"""

from datetime import time

import pytest

psycopg = pytest.importorskip("psycopg")

from app.datos import conectar, grupos_de_materias, listar_carreras, materias_del_plan  # noqa: E402
from app.modelos import Grupo, Materia  # noqa: E402


@pytest.fixture(scope="module")
def conexion():
    try:
        with conectar() as con:
            yield con
    except psycopg.OperationalError as error:
        pytest.skip(f"no hay conexión a la base de datos: {error}")


@pytest.fixture(scope="module")
def carreras(conexion):
    return {nombre: (id_, tiene_plan) for id_, nombre, tiene_plan in listar_carreras(conexion)}


# --- listar_carreras ---------------------------------------------------------

def test_lista_todas_las_carreras(carreras):
    assert len(carreras) == 15


def test_solo_tres_carreras_tienen_plan(carreras):
    con_plan = {nombre for nombre, (_, tiene_plan) in carreras.items() if tiene_plan}
    assert con_plan == {"Actuaría", "Economía", "Ingeniería en Computación"}


def test_carreras_ordenadas_por_nombre(conexion):
    nombres = [nombre for _, nombre, _ in listar_carreras(conexion)]
    assert nombres == sorted(nombres, key=str.lower)


# --- materias_del_plan -------------------------------------------------------

def test_plan_de_actuaria(conexion, carreras):
    materias = materias_del_plan(carreras["Actuaría"][0], conexion)
    assert len(materias) == 20
    assert all(isinstance(m, Materia) for m in materias)
    assert [m.semestre for m in materias] == sorted(m.semestre for m in materias)

    tercero = {m.clave for m in materias if m.semestre == 3}
    assert tercero == {"MAT-24100", "MAT-24400", "EST-24100", "ACT-11300", "EGN-17123"}


def test_materia_trae_sus_prerrequisitos(conexion, carreras):
    materias = {m.clave: m for m in materias_del_plan(carreras["Actuaría"][0], conexion)}
    assert materias["MAT-24100"].prerrequisitos == ("MAT-14101",)
    assert materias["MAT-14100"].prerrequisitos == ()


def test_misma_materia_en_distinto_semestre_segun_carrera(conexion, carreras):
    actuaria = {m.clave: m.semestre for m in materias_del_plan(carreras["Actuaría"][0], conexion)}
    computacion = {
        m.clave: m.semestre
        for m in materias_del_plan(carreras["Ingeniería en Computación"][0], conexion)
    }
    assert actuaria["COM-11101"] == 2
    assert computacion["COM-11101"] == 1


def test_carrera_sin_plan_regresa_lista_vacia(conexion, carreras):
    assert materias_del_plan(carreras["Derecho"][0], conexion) == []


# --- grupos_de_materias ------------------------------------------------------

def test_grupos_respetan_las_claves_pedidas(conexion):
    claves = ["MAT-24100", "EGN-17123", "ACT-11300"]
    grupos = grupos_de_materias(claves, conexion)
    assert list(grupos) == claves
    for clave, lista in grupos.items():
        assert lista, f"{clave} no tiene grupos"
        assert all(isinstance(g, Grupo) and g.materia_clave == clave for g in lista)


def test_todos_los_grupos_tienen_sesiones(conexion):
    grupos = grupos_de_materias(["MAT-14100", "COM-11101", "ECO-10101"], conexion)
    assert all(g.sesiones for lista in grupos.values() for g in lista)


def test_grupo_con_laboratorio_trae_teoria_y_laboratorio(conexion):
    grupos = grupos_de_materias(["MAT-14100"], conexion)["MAT-14100"]
    tipos = {s.tipo for s in grupos[0].sesiones}
    assert tipos == {"teoria", "laboratorio"}
    assert all(isinstance(s.hora_inicio, time) for s in grupos[0].sesiones)


def test_materia_sin_grupos_aparece_vacia(conexion):
    assert grupos_de_materias(["NO-EXISTE"], conexion) == {"NO-EXISTE": []}


def test_sin_claves_regresa_diccionario_vacio(conexion):
    assert grupos_de_materias([], conexion) == {}


def test_funciona_sin_pasar_conexion():
    """Cada función también puede abrir su propia conexión."""
    try:
        assert len(listar_carreras()) == 15
    except psycopg.OperationalError as error:
        pytest.skip(f"no hay conexión a la base de datos: {error}")
