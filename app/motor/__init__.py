"""Motor del generador de horarios: Python puro, sin base de datos ni interfaz."""

from app.motor.traslapes import hay_traslape, sesiones_se_traslapan

__all__ = ["hay_traslape", "sesiones_se_traslapan"]
