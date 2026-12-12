"""Pruebas unitarias de hay_traslape (Prueba 1 de la Definición de 3 pruebas)."""

from datetime import time

import pytest

from app.modelos import Grupo, Sesion
from app.motor import hay_traslape, sesiones_se_traslapan


def sesion(dia, inicio, fin, tipo="teoria"):
    return Sesion(dia=dia, hora_inicio=time(*inicio), hora_fin=time(*fin), tipo=tipo, salon="A1")


def grupo(id_, *sesiones):
    return Grupo(id=id_, materia_clave=f"MAT-{id_}", numero="001", profesor="Prof", sesiones=sesiones)


# --- sesiones_se_traslapan ---------------------------------------------------

def test_sesiones_mismo_dia_que_se_cruzan():
    assert sesiones_se_traslapan(sesion(1, (8, 30), (10, 0)), sesion(1, (9, 0), (11, 0)))


def test_sesiones_en_dias_distintos_no_se_traslapan():
    assert not sesiones_se_traslapan(sesion(1, (8, 30), (10, 0)), sesion(2, (8, 30), (10, 0)))


def test_sesiones_contiguas_no_se_traslapan():
    # Una termina a las 10:00 y la otra empieza a las 10:00.
    assert not sesiones_se_traslapan(sesion(3, (8, 30), (10, 0)), sesion(3, (10, 0), (11, 30)))


def test_sesion_contenida_en_otra_se_traslapa():
    assert sesiones_se_traslapan(sesion(4, (7, 0), (12, 0)), sesion(4, (9, 0), (10, 0)))


def test_sesiones_identicas_se_traslapan():
    s = sesion(5, (13, 0), (14, 30))
    assert sesiones_se_traslapan(s, s)


def test_traslape_es_simetrico():
    a, b = sesion(1, (8, 0), (9, 30)), sesion(1, (9, 0), (10, 0))
    assert sesiones_se_traslapan(a, b) == sesiones_se_traslapan(b, a)


# --- hay_traslape entre grupos ----------------------------------------------

def test_grupos_sin_traslape():
    a = grupo(1, sesion(1, (8, 30), (10, 0)), sesion(3, (8, 30), (10, 0)))
    b = grupo(2, sesion(1, (10, 0), (11, 30)), sesion(3, (10, 0), (11, 30)))
    assert not hay_traslape(a, b)


def test_grupos_con_traslape_en_teoria():
    a = grupo(1, sesion(2, (10, 0), (11, 30)), sesion(4, (10, 0), (11, 30)))
    b = grupo(2, sesion(4, (11, 0), (12, 30)))
    assert hay_traslape(a, b)


def test_traslape_solo_con_el_laboratorio():
    # Las teorías no chocan, pero el laboratorio de `a` choca con la teoría de `b`.
    a = grupo(1, sesion(1, (8, 30), (10, 0)), sesion(5, (16, 0), (18, 0), tipo="laboratorio"))
    b = grupo(2, sesion(1, (10, 0), (11, 30)), sesion(5, (17, 0), (18, 30)))
    assert hay_traslape(a, b)


def test_sesiones_asimetricas_sin_traslape():
    # Teoría y laboratorio en días y horas distintas (no simétricas).
    a = grupo(1, sesion(1, (7, 0), (8, 30)), sesion(6, (9, 0), (11, 0), tipo="laboratorio"))
    b = grupo(2, sesion(2, (7, 0), (8, 30)), sesion(6, (11, 0), (13, 0), tipo="laboratorio"))
    assert not hay_traslape(a, b)


def test_grupo_sin_sesiones_no_se_traslapa():
    assert not hay_traslape(grupo(1), grupo(2, sesion(1, (8, 0), (9, 0))))


# --- validaciones del modelo ------------------------------------------------

@pytest.mark.parametrize("dia", [0, 7])
def test_sesion_rechaza_dia_invalido(dia):
    with pytest.raises(ValueError):
        sesion(dia, (8, 0), (9, 0))


def test_sesion_rechaza_fin_antes_de_inicio():
    with pytest.raises(ValueError):
        sesion(1, (10, 0), (9, 0))


def test_sesion_rechaza_tipo_invalido():
    with pytest.raises(ValueError):
        sesion(1, (8, 0), (9, 0), tipo="taller")
