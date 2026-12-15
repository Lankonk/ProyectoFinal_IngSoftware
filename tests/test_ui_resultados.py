"""Pruebas de la pantalla de resultados: la lógica pura y la pantalla en Streamlit.

La pantalla se prueba con datos simulados, así que no necesita la base.
"""

from datetime import time
from unittest.mock import patch

import pytest

from app.modelos import Grupo, Materia, Sesion
from app.ui import resultados


def sesion(dia, inicio, fin, tipo="teoria"):
    return Sesion(dia, time(*inicio), time(*fin), tipo, "A-101")


PLAN = [Materia("AAA-100", "Álgebra", 6, 1), Materia("BBB-100", "Biología <b>", 8, 1)]
A1 = Grupo(1, "AAA-100", "001", "Ana", (sesion(1, (7, 0), (8, 30)),))
A2 = Grupo(2, "AAA-100", "002", "Beto", (sesion(2, (10, 0), (11, 30)),))
B1 = Grupo(3, "BBB-100", "001", "Carla", (sesion(1, (7, 0), (8, 30)),))  # choca con A1
B2 = Grupo(4, "BBB-100", "002", "ana", (
    sesion(3, (13, 0), (14, 30)),
    sesion(5, (16, 0), (17, 30), "laboratorio"),
))
GRUPOS = {"AAA-100": [A1, A2], "BBB-100": [B1, B2]}
NOMBRES = resultados.nombres_de(PLAN)


# --- lógica ------------------------------------------------------------------

def test_materias_sin_grupos():
    assert resultados.materias_sin_grupos({"AAA-100": [A1], "BBB-100": []}) == ["BBB-100"]


def test_profesores_sin_repetir_y_en_orden():
    assert resultados.profesores(GRUPOS) == ["Ana", "ana", "Beto", "Carla"]


def test_horas_de_inicio_y_fin():
    assert resultados.horas_de_inicio(GRUPOS) == [time(7), time(10), time(13), time(16)]
    assert resultados.horas_de_fin(GRUPOS)[-1] == time(17, 30)


@pytest.mark.parametrize("minutos, texto", [(0, "0 min"), (45, "45 min"), (60, "1 h"),
                                             (90, "1 h 30 min")])
def test_formato_duracion(minutos, texto):
    assert resultados.formato_duracion(minutos) == texto


def test_resumen():
    assert resultados.resumen((A2, B2)) == (
        "3 días · 0 min de horas muertas · sales a más tardar a las 17:30"
    )


def test_tabla_grupos_marca_laboratorio():
    fila = resultados.tabla_grupos((B2,), NOMBRES)[0]
    assert fila["Profesor"] == "ana"
    assert fila["Sesiones"] == "Mié 13:00-14:30, Vie 16:00-17:30 (lab)"


def test_cuadricula_tiene_un_bloque_por_sesion():
    html = resultados.cuadricula_html((A2, B2), NOMBRES)
    assert html.count("border-left") == 3
    assert "Sábado" not in html  # sin clases en sábado no se muestra esa columna
    assert "Biología &lt;b&gt;" in html  # los nombres se escapan


def test_cuadricula_muestra_sabado_si_hay_clase():
    sabado = Grupo(5, "AAA-100", "003", "Ana", (sesion(6, (8, 30), (10, 0)),))
    assert "Sábado" in resultados.cuadricula_html((sabado,), NOMBRES)


# --- pantalla ----------------------------------------------------------------

AppTest = pytest.importorskip("streamlit.testing.v1").AppTest


@pytest.fixture(autouse=True)
def sin_cache():
    import streamlit as st

    st.cache_data.clear()


def abrir_app(grupos=GRUPOS):
    """Abre la app con datos simulados y elige la carrera (va a tiempo, semestre 1)."""
    with patch("app.datos.listar_carreras", return_value=[(1, "Computación", True)]), \
         patch("app.datos.materias_del_plan", return_value=PLAN), \
         patch("app.datos.grupos_de_materias", return_value=grupos):
        app = AppTest.from_file("../app/ui/principal.py", default_timeout=10)
        app.run()
        app.selectbox[0].select((1, "Computación", True)).run()
        yield app


@pytest.fixture
def app():
    yield from abrir_app()


def test_genera_y_muestra_el_mejor_horario(app):
    assert app.success[0].value == "3 de 3 horarios cumplen tus filtros."
    assert app.session_state["horario_elegido"] in {(A1, B2), (A2, B1), (A2, B2)}
    assert len(app.dataframe) == 1


def test_filtro_de_hora_minima(app):
    app.selectbox[2].set_value(time(10)).run()
    assert app.success[0].value == "1 de 3 horarios cumplen tus filtros."
    assert app.session_state["horario_elegido"] == (A2, B2)


def test_dia_libre_y_evitar_profesor(app):
    app.multiselect[1].set_value([1]).run()  # lunes libre
    assert app.session_state["horario_elegido"] == (A2, B2)
    app.multiselect[2].set_value(["ana"]).run()
    assert "Ninguno de los 3 horarios" in app.warning[0].value


def test_orden_por_dias(app):
    app.radio[1].set_value("Menos días en el ITAM").run()
    assert app.session_state["horario_elegido"] == (A2, B1)  # martes y lunes: 2 días


def test_materia_sin_grupos():
    app = next(abrir_app({"AAA-100": [A1], "BBB-100": []}))
    assert "Biología <b>" in app.error[0].value


def test_sin_combinaciones_posibles():
    app = next(abrir_app({"AAA-100": [A1], "BBB-100": [B1]}))
    assert "No hay ninguna combinación" in app.error[0].value
