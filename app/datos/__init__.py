"""Capa de datos: consultas a Postgres que devuelven los modelos de app.modelos."""

from app.datos.conexion import conectar
from app.datos.consultas import grupos_de_materias, listar_carreras, materias_del_plan

__all__ = ["conectar", "grupos_de_materias", "listar_carreras", "materias_del_plan"]
