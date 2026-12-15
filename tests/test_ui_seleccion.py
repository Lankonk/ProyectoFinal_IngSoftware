"""Pruebas de la pantalla de selección: la lógica pura y la pantalla en Streamlit.

La pantalla se prueba con datos simulados, así que no necesita la base.
"""

from unittest.mock import patch

import pytest

from app.modelos import Materia
from app.ui import seleccion

PLAN = [
    Materia("MAT-14100", "Cálculo I", 6, 1),
    Materia("COM-11101", "Algoritmos y Programas", 8, 1),
    Materia("MAT-14101", "Cálculo II", 6, 2, ("MAT-14100",)),
    Materia("COM-11102", "Estructuras de Datos", 8, 2, ("COM-11101", "XXX-00000")),
]
CARRERAS = [(1, "Actuaría", False), (2, "Ingeniería en Computación", True)]


# --- lógica ------------------------------------------------------------------

def test_semestres_del_plan_sin_repetir_y_ordenados():
    assert seleccion.semestres_del_plan(reversed(PLAN)) == [1, 2]


def test_si_va_a_tiempo_se_cargan_las_materias_de_su_semestre():
    assert seleccion.seleccion_inicial(PLAN, 2, a_tiempo=True) == ["MAT-14101", "COM-11102"]


def test_si_no_va_a_tiempo_la_lista_empieza_vacia():
    assert seleccion.seleccion_inicial(PLAN, 2, a_tiempo=False) == []


def test_total_creditos():
    assert seleccion.total_creditos(PLAN[:2]) == 14


def test_avisos_de_prerrequisitos():
    avisos = seleccion.avisos_prerrequisitos(PLAN, PLAN)
    assert avisos == [
        "Cálculo II requiere haber aprobado: Cálculo I (MAT-14100).",
        # Un requisito fuera del plan se muestra solo con su clave.
        "Estructuras de Datos requiere haber aprobado: "
        "Algoritmos y Programas (COM-11101), XXX-00000.",
    ]


def test_sin_prerrequisitos_no_hay_avisos():
    assert seleccion.avisos_prerrequisitos(PLAN[:2], PLAN) == []


# --- pantalla ----------------------------------------------------------------

AppTest = pytest.importorskip("streamlit.testing.v1").AppTest


@pytest.fixture(autouse=True)
def sin_cache():
    """Streamlit guarda las consultas en caché; cada prueba arranca de cero."""
    import streamlit as st

    st.cache_data.clear()


@pytest.fixture
def app():
    with patch("app.datos.listar_carreras", return_value=CARRERAS), \
         patch("app.datos.materias_del_plan", return_value=PLAN), \
         patch("app.datos.grupos_de_materias", return_value={}):
        prueba = AppTest.from_file("../app/ui/principal.py")
        prueba.run()
        yield prueba


def test_carrera_sin_plan_muestra_aviso(app):
    app.selectbox[0].select(CARRERAS[0]).run()
    assert app.info[0].value.startswith("El plan de estudios de esta carrera")
    assert not app.multiselect


def test_a_tiempo_carga_materias_del_semestre(app):
    app.selectbox[0].select(CARRERAS[1]).run()
    app.selectbox[1].select(2).run()
    assert app.multiselect[0].value == ["MAT-14101", "COM-11102"]
    assert not app.warning  # si va a tiempo no se muestran prerrequisitos
    assert app.session_state["materias_elegidas"] == PLAN[2:]


def test_sin_ir_a_tiempo_arma_su_lista(app):
    app.selectbox[0].select(CARRERAS[1]).run()
    app.radio[0].set_value("No").run()
    assert app.multiselect[0].value == []
    assert "Sugerencia" in app.caption[0].value
    app.multiselect[0].select("MAT-14101").run()
    assert app.session_state["materias_elegidas"] == [PLAN[2]]
    assert app.warning[0].value.startswith("Cálculo II requiere")
    assert app.metric[0].value == "6"


def test_sin_base_de_datos_muestra_error():
    import psycopg

    with patch("app.datos.listar_carreras", side_effect=psycopg.OperationalError):
        prueba = AppTest.from_file("../app/ui/principal.py")
        prueba.run()
    assert "No hay conexión" in prueba.error[0].value
