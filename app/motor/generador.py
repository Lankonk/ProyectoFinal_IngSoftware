"""Generación de todas las combinaciones de grupos sin traslapes.

Usa backtracking: va eligiendo un grupo por materia y, en cuanto el grupo nuevo
choca con alguno ya elegido, descarta toda esa rama sin seguir explorándola.
Así no hace falta construir las N^k combinaciones para luego filtrarlas.
"""

from app.modelos import Grupo, Horario
from app.motor.traslapes import hay_traslape


def generar_horarios(
    grupos_por_materia: dict[str, list[Grupo]],
    limite: int | None = None,
) -> list[Horario]:
    """Devuelve todos los horarios válidos: un grupo por materia, sin traslapes.

    - Cada horario es una tupla de grupos en el mismo orden que las materias del
      diccionario de entrada.
    - Si no hay materias, o alguna materia no tiene grupos, devuelve [].
    - `limite` corta la búsqueda al llegar a esa cantidad de horarios (útil
      como protección en la interfaz); por defecto se generan todos.
    """
    if not grupos_por_materia or any(not g for g in grupos_por_materia.values()):
        return []

    claves = list(grupos_por_materia)
    # Explorar primero las materias con menos grupos poda el árbol más pronto.
    orden = sorted(range(len(claves)), key=lambda i: len(grupos_por_materia[claves[i]]))

    resultados: list[Horario] = []
    elegidos: list[Grupo] = []

    def backtrack(nivel: int) -> bool:
        """Devuelve True si ya se alcanzó el límite y hay que detenerse."""
        if nivel == len(orden):
            # Reacomodar al orden original de las materias.
            por_posicion = dict(zip(orden, elegidos))
            resultados.append(tuple(por_posicion[i] for i in range(len(claves))))
            return limite is not None and len(resultados) >= limite

        for grupo in grupos_por_materia[claves[orden[nivel]]]:
            if any(hay_traslape(grupo, otro) for otro in elegidos):
                continue  # poda: esta rama ya no puede dar un horario válido
            elegidos.append(grupo)
            detener = backtrack(nivel + 1)
            elegidos.pop()
            if detener:
                return True
        return False

    if limite is None or limite > 0:
        backtrack(0)
    return resultados
