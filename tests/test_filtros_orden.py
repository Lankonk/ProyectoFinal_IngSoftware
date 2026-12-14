"""Pruebas unitarias de filtrar, ordenar y las métricas de un horario."""

from datetime import time

import pytest

from app.modelos import Grupo, Sesion
from app.motor import dias_con_clase, filtrar, hora_salida, horas_muertas, ordenar


def s(dia, inicio, fin, tipo="teoria"):
    return Sesion(dia=dia, hora_inicio=time(*inicio), hora_fin=time(*fin), tipo=tipo, salon="A1")


def g(id_, profesor, *sesiones):
    return Grupo(id=id_, materia_clave=f"M{id_}", numero="001", profesor=profesor, sesiones=sesiones)


# Tres horarios de dos grupos cada uno, con características distintas.
#   TEMPRANO: lun/mié 7:00-10:00 seguidas, 2 días, 0 horas muertas, sale 10:00.
#   HUECOS:   lun 9:00-10:30 y 13:00-14:30, vie 9:00-10:30; 2 días, 150 min muertos, sale 14:30.
#   TARDE:    mar/jue 16:00-19:00 seguidas + lab sáb 9-11; 3 días, 0 muertas, sale 19:00.
TEMPRANO = (
    g(1, "Ana López", s(1, (7, 0), (8, 30)), s(3, (7, 0), (8, 30))),
    g(2, "Beto Ruiz", s(1, (8, 30), (10, 0)), s(3, (8, 30), (10, 0))),
)
HUECOS = (
    g(3, "Carla Díaz", s(1, (9, 0), (10, 30)), s(5, (9, 0), (10, 30))),
    g(4, "Beto Ruiz", s(1, (13, 0), (14, 30))),
)
TARDE = (
    g(5, "Dante Sol", s(2, (16, 0), (17, 30)), s(4, (16, 0), (17, 30))),
    g(6, "Ana López", s(2, (17, 30), (19, 0)), s(4, (17, 30), (19, 0)), s(6, (9, 0), (11, 0), "laboratorio")),
)
TODOS = [TEMPRANO, HUECOS, TARDE]


# --- métricas ----------------------------------------------------------------

def test_metricas_de_cada_horario():
    assert (horas_muertas(TEMPRANO), dias_con_clase(TEMPRANO), hora_salida(TEMPRANO)) == (0, 2, 600)
    assert (horas_muertas(HUECOS), dias_con_clase(HUECOS), hora_salida(HUECOS)) == (150, 2, 870)
    assert (horas_muertas(TARDE), dias_con_clase(TARDE), hora_salida(TARDE)) == (0, 3, 1140)


def test_horario_vacio():
    assert (horas_muertas(()), dias_con_clase(()), hora_salida(())) == (0, 0, 0)


# --- filtrar -----------------------------------------------------------------

def test_sin_filtros_deja_todo_igual():
    assert filtrar(TODOS) == TODOS


def test_nada_antes_de_las_9():
    assert filtrar(TODOS, hora_minima=time(9, 0)) == [HUECOS, TARDE]


def test_salir_antes_de_las_15():
    assert filtrar(TODOS, hora_maxima=time(15, 0)) == [TEMPRANO, HUECOS]


def test_limite_exacto_se_permite():
    # Empezar justo a las 9:00 o salir justo a las 10:00 cumple el filtro.
    assert filtrar([HUECOS], hora_minima=time(9, 0)) == [HUECOS]
    assert filtrar([TEMPRANO], hora_maxima=time(10, 0)) == [TEMPRANO]


def test_viernes_libre():
    assert filtrar(TODOS, dias_libres=[5]) == [TEMPRANO, TARDE]


def test_dia_libre_cuenta_el_laboratorio():
    # TARDE solo tiene el sábado por el laboratorio.
    assert filtrar(TODOS, dias_libres=[6]) == [TEMPRANO, HUECOS]


def test_evitar_profesor_sin_importar_mayusculas_ni_espacios():
    assert filtrar(TODOS, evitar_profesores=["  beto   RUIZ "]) == [TARDE]


def test_filtros_combinados():
    assert filtrar(TODOS, hora_minima=time(9, 0), dias_libres=[5]) == [TARDE]


def test_filtros_que_nadie_cumple():
    assert filtrar(TODOS, evitar_profesores=["Ana López", "Beto Ruiz"]) == []


def test_filtrar_acepta_un_generador():
    assert filtrar(h for h in TODOS) == TODOS


# --- ordenar -----------------------------------------------------------------

def test_ordenar_por_horas_muertas():
    # Empate en 0 entre TEMPRANO y TARDE: gana TEMPRANO por tener menos días.
    assert ordenar(TODOS, "horas_muertas") == [TEMPRANO, TARDE, HUECOS]


def test_ordenar_por_dias():
    # Empate en 2 días entre TEMPRANO y HUECOS: gana TEMPRANO por no tener horas muertas.
    assert ordenar(TODOS, "dias") == [TEMPRANO, HUECOS, TARDE]


def test_ordenar_por_salida_temprano():
    assert ordenar([TARDE, HUECOS, TEMPRANO], "salida_temprano") == [TEMPRANO, HUECOS, TARDE]


def test_ordenar_no_depende_del_orden_de_entrada():
    for criterio in ("horas_muertas", "dias", "salida_temprano"):
        assert ordenar(TODOS, criterio) == ordenar(list(reversed(TODOS)), criterio)


def test_ordenar_no_modifica_la_lista_original():
    copia = list(TODOS)
    ordenar(TODOS, "dias")
    assert TODOS == copia


def test_criterio_desconocido():
    with pytest.raises(ValueError, match="criterio desconocido"):
        ordenar(TODOS, "profesor_favorito")
