"""Pantalla principal en Streamlit.

Ejecutar desde la raíz del proyecto (con la base levantada):

    streamlit run app/ui/principal.py
"""

import sys
from pathlib import Path

# Streamlit ejecuta este archivo como script: se agrega la raíz del proyecto
# al path para poder importar el paquete `app`.
RAIZ = Path(__file__).resolve().parents[2]
if str(RAIZ) not in sys.path:
    sys.path.insert(0, str(RAIZ))

import psycopg  # noqa: E402
import streamlit as st  # noqa: E402

from app import datos  # noqa: E402
from app.modelos import Materia  # noqa: E402
from app.ui import seleccion  # noqa: E402

AVISO_SIN_PLAN = "El plan de estudios de esta carrera aún no está disponible."


@st.cache_data(show_spinner=False)
def cargar_carreras() -> list[tuple[int, str, bool]]:
    return datos.listar_carreras()


@st.cache_data(show_spinner=False)
def cargar_plan(carrera_id: int) -> list[Materia]:
    return datos.materias_del_plan(carrera_id)


def pantalla_seleccion() -> list[Materia] | None:
    """Carrera, semestre, ¿vas a tiempo? y lista de materias editable.

    Devuelve las materias elegidas, o None si todavía no se puede elegir.
    """
    st.header("1. Tus datos")

    carreras = cargar_carreras()
    carrera_id, _, tiene_plan = st.selectbox(
        "Carrera",
        carreras,
        index=None,
        placeholder="Elige tu carrera",
        format_func=lambda c: c[1],
    ) or (None, None, False)
    if carrera_id is None:
        return None
    if not tiene_plan:
        st.info(AVISO_SIN_PLAN)
        return None

    plan = cargar_plan(carrera_id)
    col_semestre, col_tiempo = st.columns(2)
    semestre = col_semestre.selectbox("Semestre", seleccion.semestres_del_plan(plan))
    a_tiempo = col_tiempo.radio("¿Vas a tiempo?", ("Sí", "No"), horizontal=True) == "Sí"

    st.header("2. Tus materias")
    sugeridas = seleccion.materias_del_semestre(plan, semestre)
    if not a_tiempo:
        st.caption(
            "Sugerencia, según tu plan para el semestre "
            f"{semestre}: " + ", ".join(m.nombre for m in sugeridas) + "."
        )

    por_clave = {m.clave: m for m in plan}
    claves = st.multiselect(
        "Materias que vas a inscribir (solo de tu plan)",
        options=list(por_clave),
        default=seleccion.seleccion_inicial(plan, semestre, a_tiempo),
        format_func=lambda clave: seleccion.etiqueta(por_clave[clave]),
        placeholder="Agrega materias",
        # La lista se reinicia cuando cambia la carrera, el semestre o la respuesta.
        key=f"materias-{carrera_id}-{semestre}-{a_tiempo}",
    )
    elegidas = [por_clave[c] for c in claves]

    # Si va a tiempo, ya aprobó lo de semestres anteriores: los avisos sobran.
    if not a_tiempo:
        for aviso in seleccion.avisos_prerrequisitos(elegidas, plan):
            st.warning(aviso, icon="⚠️")

    if elegidas:
        st.metric("Créditos", seleccion.total_creditos(elegidas))
    else:
        st.caption("Todavía no has elegido materias.")
    return elegidas


def main() -> None:
    st.set_page_config(page_title="Generador de horarios ITAM", page_icon="🗓️")
    st.title("Generador de horarios")
    try:
        elegidas = pantalla_seleccion()
    except psycopg.OperationalError:
        st.error(
            "No hay conexión con la base de datos. Levántala con "
            "`docker compose up -d` y recarga la página."
        )
        return
    st.session_state["materias_elegidas"] = elegidas or []


main()
