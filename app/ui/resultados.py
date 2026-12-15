"""Lógica de la pantalla de resultados: opciones de filtros, resúmenes y cuadrícula.

Igual que `seleccion.py`, son funciones puras (sin Streamlit ni base de datos)
para poder probarlas por separado.
"""

from collections.abc import Iterable, Mapping
from datetime import time
from html import escape

from app.modelos import DIAS, Grupo, Horario
from app.motor import dias_con_clase, hora_salida, horas_muertas

# Texto que ve el alumno -> criterio del motor.
CRITERIOS = {
    "Menos horas muertas": "horas_muertas",
    "Menos días en el ITAM": "dias",
    "Salir más temprano": "salida_temprano",
}

DIAS_CORTOS = {1: "Lun", 2: "Mar", 3: "Mié", 4: "Jue", 5: "Vie", 6: "Sáb"}


def materias_sin_grupos(grupos_por_materia: Mapping[str, list[Grupo]]) -> list[str]:
    """Claves de las materias que no tienen grupos en el periodo activo."""
    return [clave for clave, grupos in grupos_por_materia.items() if not grupos]


def profesores(grupos_por_materia: Mapping[str, list[Grupo]]) -> list[str]:
    """Los profesores de todos los grupos, sin repetir y en orden alfabético."""
    nombres = {g.profesor for grupos in grupos_por_materia.values() for g in grupos}
    return sorted(nombres, key=lambda n: (n.casefold(), n))


def horas_de_inicio(grupos_por_materia: Mapping[str, list[Grupo]]) -> list[time]:
    """Horas a las que empieza alguna clase (opciones para "nada antes de...")."""
    return sorted({s.hora_inicio for gs in grupos_por_materia.values() for g in gs
                   for s in g.sesiones})


def horas_de_fin(grupos_por_materia: Mapping[str, list[Grupo]]) -> list[time]:
    """Horas a las que termina alguna clase (opciones para "nada después de...")."""
    return sorted({s.hora_fin for gs in grupos_por_materia.values() for g in gs
                   for s in g.sesiones})


def formato_hora(minutos: int) -> str:
    """540 -> "9:00"."""
    return f"{minutos // 60}:{minutos % 60:02d}"


def formato_duracion(minutos: int) -> str:
    """90 -> "1 h 30 min", 60 -> "1 h", 0 -> "0 min"."""
    horas, resto = divmod(minutos, 60)
    if horas and resto:
        return f"{horas} h {resto} min"
    return f"{horas} h" if horas else f"{resto} min"


def resumen(horario: Horario) -> str:
    """Una línea con las métricas que usan los criterios de orden."""
    dias = dias_con_clase(horario)
    return (
        f"{dias} {'día' if dias == 1 else 'días'} · "
        f"{formato_duracion(horas_muertas(horario))} de horas muertas · "
        f"sales a más tardar a las {formato_hora(hora_salida(horario))}"
    )


def tabla_grupos(horario: Horario, nombres: Mapping[str, str]) -> list[dict[str, str]]:
    """Una fila por grupo del horario, para mostrarla como tabla."""
    filas = []
    for grupo in horario:
        sesiones = ", ".join(
            f"{DIAS_CORTOS[s.dia]} {s.hora_inicio:%H:%M}-{s.hora_fin:%H:%M}"
            f"{' (lab)' if s.tipo == 'laboratorio' else ''}"
            for s in sorted(grupo.sesiones, key=lambda s: (s.dia, s.hora_inicio))
        )
        filas.append({
            "Materia": nombres.get(grupo.materia_clave, grupo.materia_clave),
            "Clave": grupo.materia_clave,
            "Grupo": grupo.numero,
            "Profesor": grupo.profesor,
            "Sesiones": sesiones,
        })
    return filas


# --- cuadrícula semanal ------------------------------------------------------

MINUTOS_POR_FILA = 30


def _minutos(t: time) -> int:
    return t.hour * 60 + t.minute


def cuadricula_html(horario: Horario, nombres: Mapping[str, str]) -> str:
    """Tabla semanal en HTML: una columna por día y un bloque por sesión.

    Usa CSS grid: cada fila son 30 minutos y cada sesión ocupa las filas de
    su duración. El sábado solo aparece si hay alguna clase ese día. Los
    colores son semitransparentes para que se lean en tema claro y oscuro.
    """
    sesiones = [(g, s) for g in horario for s in g.sesiones]
    if not sesiones:
        return ""

    inicio = min(_minutos(s.hora_inicio) for _, s in sesiones) // 60 * 60
    fin = -(-max(_minutos(s.hora_fin) for _, s in sesiones) // 60) * 60  # redondeo arriba
    filas = (fin - inicio) // MINUTOS_POR_FILA
    dias = [d for d in DIAS if d <= 5 or any(s.dia == d for _, s in sesiones)]
    columna = {dia: i + 2 for i, dia in enumerate(dias)}  # la columna 1 es la hora
    colores = {clave: i * 360 // len(horario) for i, clave in
               enumerate(g.materia_clave for g in horario)}

    celdas = [
        f'<div style="grid-column:{columna[d]};grid-row:1;{_ENCABEZADO}">{DIAS[d]}</div>'
        for d in dias
    ]
    for minuto in range(inicio, fin, 60):
        fila = (minuto - inicio) // MINUTOS_POR_FILA + 2
        celdas.append(
            f'<div style="grid-column:1;grid-row:{fila} / span 2;{_HORA}">'
            f"{formato_hora(minuto)}</div>"
        )
        celdas.append(
            f'<div style="grid-column:2 / -1;grid-row:{fila};{_LINEA}"></div>'
        )

    for grupo, s in sesiones:
        desde = (_minutos(s.hora_inicio) - inicio) // MINUTOS_POR_FILA + 2
        hasta = -(-(_minutos(s.hora_fin) - inicio) // MINUTOS_POR_FILA) + 2
        tono = colores[grupo.materia_clave]
        nombre = escape(nombres.get(grupo.materia_clave, grupo.materia_clave))
        detalle = escape(
            f"{s.hora_inicio:%H:%M}-{s.hora_fin:%H:%M} · Gpo {grupo.numero}"
            f"{' · Lab' if s.tipo == 'laboratorio' else ''} · {s.salon}"
        )
        celdas.append(
            f'<div title="{escape(grupo.profesor)}" style="grid-column:{columna[s.dia]};'
            f"grid-row:{desde} / {hasta};background:hsla({tono},70%,50%,.18);"
            f'border-left:4px solid hsl({tono},65%,45%);{_BLOQUE}">'
            f'<strong style="{_NOMBRE}">{nombre}</strong>{detalle}</div>'
        )

    return (
        f'<div style="display:grid;grid-template-columns:3.2rem repeat({len(dias)},1fr);'
        f"grid-template-rows:auto repeat({filas},1.9rem);column-gap:4px;"
        f'font-size:.75rem;line-height:1.2;overflow-x:auto;min-width:0">'
        + "".join(celdas)
        + "</div>"
    )


_ENCABEZADO = "font-weight:600;text-align:center;padding:.25rem 0"
_HORA = "opacity:.6;text-align:right;padding-right:.4rem;transform:translateY(-.5em)"
_LINEA = "border-top:1px solid rgba(128,128,128,.25)"
_BLOQUE = "border-radius:4px;padding:2px 4px;overflow:hidden;margin:1px 0"
_NOMBRE = (
    "display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden"
)


def nombres_de(materias: Iterable) -> dict[str, str]:
    """Clave -> nombre, para mostrar nombres en lugar de claves."""
    return {m.clave: m.nombre for m in materias}
