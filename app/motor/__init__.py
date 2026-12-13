"""Motor del generador de horarios: Python puro, sin base de datos ni interfaz."""

from app.motor.generador import generar_horarios
from app.motor.traslapes import hay_traslape, sesiones_se_traslapan

__all__ = ["generar_horarios", "hay_traslape", "sesiones_se_traslapan"]
