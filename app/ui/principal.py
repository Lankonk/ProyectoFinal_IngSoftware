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
from app.modelos import DIAS, Grupo, Horario, Materia  # noqa: E402
from app.motor import filtrar, generar_horarios, ordenar  # noqa: E402
from app.ui import resultados, seleccion  # noqa: E402

AVISO_SIN_PLAN = "El plan de estudios de esta carrera aún no está disponible."
LIMITE_HORARIOS = 20_000  # protección por si alguien elige muchísimas materias
OPCIONES_A_MOSTRAR = 50


@st.cache_data(show_spinner=False)
def cargar_carreras() -> list[tuple[int, str, bool]]:
    return datos.listar_carreras()


@st.cache_data(show_spinner=False)
def cargar_plan(carrera_id: int) -> list[Materia]:
    return datos.materias_del_plan(carrera_id)


@st.cache_data(show_spinner="Generando horarios...")
def cargar_horarios(claves: tuple[str, ...]) -> tuple[dict[str, list[Grupo]], list[Horario]]:
    """Grupos de las materias y todos sus horarios sin traslapes.

    Se guarda en caché: mover los filtros o el orden no vuelve a generar.
    """
    grupos = datos.grupos_de_materias(list(claves))
    return grupos, generar_horarios(grupos, limite=LIMITE_HORARIOS)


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


def pantalla_resultados(elegidas: list[Materia]) -> None:
    """Genera los horarios de las materias elegidas, los filtra, ordena y muestra."""
    st.header("3. Tus horarios")
    nombres = resultados.nombres_de(elegidas)
    grupos, horarios = cargar_horarios(tuple(m.clave for m in elegidas))

    sin_grupos = resultados.materias_sin_grupos(grupos)
    if sin_grupos:
        st.error(
            "Estas materias no tienen grupos este semestre; quítalas de tu lista: "
            + ", ".join(nombres[c] for c in sin_grupos) + "."
        )
        return
    if not horarios:
        st.error("No hay ninguna combinación de grupos sin traslapes. Prueba quitando una materia.")
        return
    if len(horarios) >= LIMITE_HORARIOS:
        st.caption(f"Se muestran los primeros {LIMITE_HORARIOS:,} horarios encontrados.")

    with st.expander("Filtros", expanded=True):
        col_desde, col_hasta = st.columns(2)
        sin_limite = "Sin límite"
        hora_minima = col_desde.selectbox(
            "Nada antes de las", [None, *resultados.horas_de_inicio(grupos)],
            format_func=lambda t: sin_limite if t is None else f"{t:%H:%M}",
        )
        hora_maxima = col_hasta.selectbox(
            "Nada después de las", [None, *resultados.horas_de_fin(grupos)],
            format_func=lambda t: sin_limite if t is None else f"{t:%H:%M}",
        )
        dias_libres = st.multiselect(
            "Días libres", list(DIAS), format_func=DIAS.get, placeholder="Ninguno",
        )
        evitar = st.multiselect(
            "Evitar profesores", resultados.profesores(grupos), placeholder="Ninguno",
        )
    criterio = st.radio("Ordenar por", list(resultados.CRITERIOS), horizontal=True)

    filtrados = filtrar(
        horarios, hora_minima=hora_minima, hora_maxima=hora_maxima,
        dias_libres=dias_libres, evitar_profesores=evitar,
    )
    if not filtrados:
        st.warning(
            f"Ninguno de los {len(horarios):,} horarios cumple tus filtros. Prueba quitando alguno."
        )
        return
    ordenados = ordenar(filtrados, resultados.CRITERIOS[criterio])

    st.success(f"{len(ordenados):,} de {len(horarios):,} horarios cumplen tus filtros.")
    mostrados = ordenados[:OPCIONES_A_MOSTRAR]
    indice = st.selectbox(
        f"Elige un horario (los {len(mostrados)} mejores según el orden)",
        range(len(mostrados)),
        format_func=lambda i: f"Opción {i + 1} · {resultados.resumen(mostrados[i])}",
    )
    horario = mostrados[indice]
    st.html(resultados.cuadricula_html(horario, nombres))
    st.dataframe(resultados.tabla_grupos(horario, nombres), hide_index=True)
    st.session_state["horario_elegido"] = horario


def main() -> None:
    st.set_page_config(page_title="Generador de horarios ITAM", page_icon="🗓️")
    st.title("Generador de horarios")
    try:
        elegidas = pantalla_seleccion()
        st.session_state["materias_elegidas"] = elegidas or []
        if elegidas:
            pantalla_resultados(elegidas)
    except psycopg.OperationalError:
        st.error(
            "No hay conexión con la base de datos. Levántala con "
            "`docker compose up -d` y recarga la página."
        )


main()
