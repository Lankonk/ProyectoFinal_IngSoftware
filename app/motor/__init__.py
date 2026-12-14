"""Motor del generador de horarios: Python puro, sin base de datos ni interfaz."""

from app.motor.filtros import filtrar
from app.motor.generador import generar_horarios
from app.motor.orden import (
    CRITERIOS,
    dias_con_clase,
    hora_salida,
    horas_muertas,
    ordenar,
    salida_promedio,
)
from app.motor.traslapes import hay_traslape, sesiones_se_traslapan

__all__ = [
    "CRITERIOS",
    "dias_con_clase",
    "filtrar",
    "generar_horarios",
    "hay_traslape",
    "hora_salida",
    "horas_muertas",
    "ordenar",
    "salida_promedio",
    "sesiones_se_traslapan",
]
