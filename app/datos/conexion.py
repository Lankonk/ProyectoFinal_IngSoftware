"""Conexión a la base de datos Postgres.

Usa las mismas variables que docker-compose (POSTGRES_USER, POSTGRES_PASSWORD,
POSTGRES_DB, POSTGRES_PORT), más POSTGRES_HOST para el servidor. Si existe un
archivo .env en la raíz del proyecto se lee al importar este módulo, sin pisar
las variables que ya estén definidas en el entorno. Si nada está definido se
usan los mismos valores por defecto que docker-compose.
"""

import os
from collections.abc import Iterator
from contextlib import contextmanager
from pathlib import Path

import psycopg

RAIZ_PROYECTO = Path(__file__).resolve().parents[2]


def cargar_env(ruta: Path = RAIZ_PROYECTO / ".env") -> None:
    """Carga variables de un archivo .env sencillo (líneas CLAVE=valor)."""
    if not ruta.is_file():
        return
    for linea in ruta.read_text(encoding="utf-8").splitlines():
        linea = linea.strip()
        if not linea or linea.startswith("#") or "=" not in linea:
            continue
        clave, valor = linea.split("=", 1)
        os.environ.setdefault(clave.strip(), valor.strip().strip("'\""))


def url_conexion() -> str:
    """Arma la URL de conexión a partir de las variables de entorno."""
    usuario = os.environ.get("POSTGRES_USER", "horarios")
    contrasena = os.environ.get("POSTGRES_PASSWORD", "horarios")
    base = os.environ.get("POSTGRES_DB", "horarios")
    host = os.environ.get("POSTGRES_HOST", "localhost")
    puerto = os.environ.get("POSTGRES_PORT", "5432")
    return f"postgresql://{usuario}:{contrasena}@{host}:{puerto}/{base}"


@contextmanager
def conectar() -> Iterator[psycopg.Connection]:
    """Abre una conexión y la cierra al salir del bloque `with`."""
    with psycopg.connect(url_conexion()) as conexion:
        yield conexion


cargar_env()
