"""Modelos compartidos entre las capas de datos, motor e interfaz.

Son dataclasses inmutables (frozen) para que se puedan usar como llaves de
diccionarios y dentro de sets, y para que el motor no las modifique por error.
"""

from dataclasses import dataclass
from datetime import time

DIAS = {1: "Lunes", 2: "Martes", 3: "Miércoles", 4: "Jueves", 5: "Viernes", 6: "Sábado"}
TIPOS_SESION = ("teoria", "laboratorio")


@dataclass(frozen=True)
class Sesion:
    """Un bloque semanal de clase de un grupo."""

    dia: int  # 1 = lunes ... 6 = sábado
    hora_inicio: time
    hora_fin: time
    tipo: str = "teoria"  # "teoria" | "laboratorio"
    salon: str = ""

    def __post_init__(self) -> None:
        if self.dia not in DIAS:
            raise ValueError(f"día inválido: {self.dia} (debe ser 1-6)")
        if self.hora_fin <= self.hora_inicio:
            raise ValueError("la hora de fin debe ser posterior a la de inicio")
        if self.tipo not in TIPOS_SESION:
            raise ValueError(f"tipo de sesión inválido: {self.tipo!r}")


@dataclass(frozen=True)
class Grupo:
    """Una oferta concreta de una materia: teoría y laboratorio van juntos."""

    id: int
    materia_clave: str
    numero: str
    profesor: str
    sesiones: tuple[Sesion, ...]


@dataclass(frozen=True)
class Materia:
    """Una materia dentro del plan de estudios de una carrera."""

    clave: str
    nombre: str
    creditos: int
    semestre: int  # semestre en el plan de la carrera consultada
    prerrequisitos: tuple[str, ...] = ()


# Un horario es una combinación de grupos, uno por materia, sin traslapes.
Horario = tuple[Grupo, ...]
