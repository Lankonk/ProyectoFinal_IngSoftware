-- =============================================================
-- Esquema de la base de datos del generador de horarios ITAM
-- Se ejecuta automáticamente la primera vez que arranca el
-- contenedor de Postgres (cuando el volumen está vacío).
-- =============================================================

BEGIN;

-- -------------------------------------------------------------
-- Carreras: catálogo de todas las licenciaturas del ITAM.
-- Solo algunas tendrán plan de estudios cargado; el resto
-- aparece en el selector con el aviso "plan no disponible".
-- -------------------------------------------------------------
CREATE TABLE carreras (
    id      SERIAL       PRIMARY KEY,
    nombre  VARCHAR(100) NOT NULL UNIQUE
);

-- -------------------------------------------------------------
-- Periodos: semestres académicos (ej. "Primavera 2027").
-- Solo puede haber un periodo activo a la vez.
-- -------------------------------------------------------------
CREATE TABLE periodos (
    id            SERIAL      PRIMARY KEY,
    nombre        VARCHAR(50) NOT NULL UNIQUE,
    fecha_inicio  DATE        NOT NULL,
    fecha_fin     DATE        NOT NULL,
    activo        BOOLEAN     NOT NULL DEFAULT FALSE,
    CONSTRAINT periodos_fechas_validas CHECK (fecha_fin > fecha_inicio)
);

-- Garantiza un único periodo activo.
CREATE UNIQUE INDEX periodos_un_solo_activo
    ON periodos (activo)
    WHERE activo;

-- -------------------------------------------------------------
-- Materias: una fila por materia, identificada por su clave ITAM
-- (ej. MAT-14100). Una misma materia puede pertenecer a varios
-- planes de estudio.
-- -------------------------------------------------------------
CREATE TABLE materias (
    clave     VARCHAR(20)  PRIMARY KEY,
    nombre    VARCHAR(150) NOT NULL,
    creditos  SMALLINT     NOT NULL,
    CONSTRAINT materias_creditos_positivos CHECK (creditos > 0)
);

-- -------------------------------------------------------------
-- Plan de estudios: qué materia (obligatoria) va en qué semestre
-- de qué carrera. Las optativas quedan fuera del alcance.
-- -------------------------------------------------------------
CREATE TABLE plan_materia (
    carrera_id     INTEGER     NOT NULL REFERENCES carreras (id) ON DELETE CASCADE,
    materia_clave  VARCHAR(20) NOT NULL REFERENCES materias (clave) ON DELETE CASCADE,
    semestre       SMALLINT    NOT NULL,
    PRIMARY KEY (carrera_id, materia_clave),
    CONSTRAINT plan_materia_semestre_valido CHECK (semestre BETWEEN 1 AND 12)
);

-- Consulta principal: materias de una carrera en un semestre.
CREATE INDEX plan_materia_carrera_semestre
    ON plan_materia (carrera_id, semestre);

-- -------------------------------------------------------------
-- Prerrequisitos: solo se usan para mostrar un aviso, no se
-- validan contra el historial del alumno.
-- -------------------------------------------------------------
CREATE TABLE prerrequisitos (
    materia_clave    VARCHAR(20) NOT NULL REFERENCES materias (clave) ON DELETE CASCADE,
    requisito_clave  VARCHAR(20) NOT NULL REFERENCES materias (clave) ON DELETE CASCADE,
    PRIMARY KEY (materia_clave, requisito_clave),
    CONSTRAINT prerrequisitos_no_autorreferencia CHECK (materia_clave <> requisito_clave)
);

-- -------------------------------------------------------------
-- Grupos: cada oferta concreta de una materia en un periodo.
-- Teoría y laboratorio forman una sola unidad (un grupo), con
-- sesiones de horarios distintos.
-- -------------------------------------------------------------
CREATE TABLE grupos (
    id             SERIAL       PRIMARY KEY,
    periodo_id     INTEGER      NOT NULL REFERENCES periodos (id) ON DELETE CASCADE,
    materia_clave  VARCHAR(20)  NOT NULL REFERENCES materias (clave) ON DELETE CASCADE,
    numero         VARCHAR(5)   NOT NULL,   -- ej. '001'
    profesor       VARCHAR(150) NOT NULL,
    CONSTRAINT grupos_unicos UNIQUE (periodo_id, materia_clave, numero)
);

-- -------------------------------------------------------------
-- Sesiones: bloques semanales de un grupo (teoría o laboratorio).
-- dia: 1 = lunes ... 6 = sábado.
-- -------------------------------------------------------------
CREATE TABLE sesiones (
    id           SERIAL      PRIMARY KEY,
    grupo_id     INTEGER     NOT NULL REFERENCES grupos (id) ON DELETE CASCADE,
    dia          SMALLINT    NOT NULL,
    hora_inicio  TIME        NOT NULL,
    hora_fin     TIME        NOT NULL,
    tipo         VARCHAR(12) NOT NULL DEFAULT 'teoria',
    salon        VARCHAR(30) NOT NULL,
    CONSTRAINT sesiones_dia_valido   CHECK (dia BETWEEN 1 AND 6),
    CONSTRAINT sesiones_horas_validas CHECK (hora_fin > hora_inicio),
    CONSTRAINT sesiones_tipo_valido  CHECK (tipo IN ('teoria', 'laboratorio'))
);

CREATE INDEX sesiones_grupo ON sesiones (grupo_id);

COMMIT;
