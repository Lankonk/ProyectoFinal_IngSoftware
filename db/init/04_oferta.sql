-- =============================================================
-- Oferta del periodo activo: grupos y sesiones
-- Datos FICTICIOS para desarrollo. Se ejecuta automáticamente
-- después de 01_schema.sql la primera vez que arranca el
-- contenedor (los scripts corren en orden alfabético).
-- =============================================================

BEGIN;

-- Cada grupo es una unidad: sus sesiones de teoría (lun-mié o mar-jue, 1.5 h)
-- y, si la materia tiene laboratorio, una sesión extra de 1 o 2 horas en otro
-- horario. Ningún profesor ni salón tiene dos sesiones al mismo tiempo, pero
-- los grupos de distintas materias sí pueden traslaparse entre sí: eso es lo
-- que el generador debe descartar.
--
-- Combinaciones por plan (todas / sin traslapes):
--   Actuaría                   sem 1:  1,920 /    700
--   Actuaría                   sem 2:  1,920 /    484
--   Actuaría                   sem 3:  1,800 /    767
--   Actuaría                   sem 4:    648 /    393
--   Ingeniería en Computación  sem 1:  1,920 /    502
--   Ingeniería en Computación  sem 2:  1,080 /    332
--   Ingeniería en Computación  sem 3:  1,080 /    449
--   Ingeniería en Computación  sem 4:    810 /    279
--   Economía                   sem 1:  1,440 /    718
--   Economía                   sem 2:  1,080 /    428
--   Economía                   sem 3:  1,350 /    443
--   Economía                   sem 4:    486 /    262

-- MAT-14100 Cálculo Diferencial e Integral I
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14100', '001', 'Jorge Ríos Cruz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '07:00'::time, '08:30'::time, 'teoria', 'C-201'),
        (3, '07:00'::time, '08:30'::time, 'teoria', 'C-201'),
        (5, '14:30'::time, '15:30'::time, 'laboratorio', 'LAB-4')
) AS v;  -- grupo 001: lun 07:00-08:30, mié 07:00-08:30, vie 14:30-15:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14100', '002', 'Jorge Ríos Cruz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '19:00'::time, '20:30'::time, 'teoria', 'C-202'),
        (4, '19:00'::time, '20:30'::time, 'teoria', 'C-202'),
        (3, '17:30'::time, '19:30'::time, 'laboratorio', 'LAB-2')
) AS v;  -- grupo 002: mar 19:00-20:30, jue 19:00-20:30, mié 17:30-19:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14100', '003', 'Diego Mendoza Mendoza' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '08:30'::time, '10:00'::time, 'teoria', 'A-103'),
        (3, '08:30'::time, '10:00'::time, 'teoria', 'A-103'),
        (4, '13:00'::time, '14:00'::time, 'laboratorio', 'LAB-2')
) AS v;  -- grupo 003: lun 08:30-10:00, mié 08:30-10:00, jue 13:00-14:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14100', '004', 'Diego Mendoza Mendoza' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '16:00'::time, '17:30'::time, 'teoria', 'B-101'),
        (3, '16:00'::time, '17:30'::time, 'teoria', 'B-101'),
        (2, '08:30'::time, '10:30'::time, 'laboratorio', 'LAB-3')
) AS v;  -- grupo 004: lun 16:00-17:30, mié 16:00-17:30, mar 08:30-10:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14100', '005', 'Héctor Pérez Ruiz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '16:00'::time, '17:30'::time, 'teoria', 'B-201'),
        (4, '16:00'::time, '17:30'::time, 'teoria', 'B-201'),
        (5, '10:00'::time, '11:00'::time, 'laboratorio', 'LAB-4')
) AS v;  -- grupo 005: mar 16:00-17:30, jue 16:00-17:30, vie 10:00-11:00

-- MAT-14101 Cálculo Diferencial e Integral II
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14101', '001', 'Óscar González Pérez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '17:30'::time, '19:00'::time, 'teoria', 'A-203'),
        (4, '17:30'::time, '19:00'::time, 'teoria', 'A-203'),
        (5, '08:30'::time, '10:30'::time, 'laboratorio', 'LAB-1')
) AS v;  -- grupo 001: mar 17:30-19:00, jue 17:30-19:00, vie 08:30-10:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14101', '002', 'Roberto Torres González' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '10:00'::time, '11:30'::time, 'teoria', 'C-202'),
        (3, '10:00'::time, '11:30'::time, 'teoria', 'C-202'),
        (5, '14:30'::time, '15:30'::time, 'laboratorio', 'LAB-1')
) AS v;  -- grupo 002: lun 10:00-11:30, mié 10:00-11:30, vie 14:30-15:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14101', '003', 'Claudia Castillo Pérez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '19:00'::time, '20:30'::time, 'teoria', 'A-203'),
        (4, '19:00'::time, '20:30'::time, 'teoria', 'A-203'),
        (5, '07:00'::time, '08:00'::time, 'laboratorio', 'LAB-5')
) AS v;  -- grupo 003: mar 19:00-20:30, jue 19:00-20:30, vie 07:00-08:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14101', '004', 'Claudia Castillo Pérez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '13:00'::time, '14:30'::time, 'teoria', 'B-201'),
        (4, '13:00'::time, '14:30'::time, 'teoria', 'B-201'),
        (1, '19:00'::time, '20:00'::time, 'laboratorio', 'LAB-2')
) AS v;  -- grupo 004: mar 13:00-14:30, jue 13:00-14:30, lun 19:00-20:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14101', '005', 'Jorge Rivera Chávez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '16:00'::time, '17:30'::time, 'teoria', 'C-101'),
        (3, '16:00'::time, '17:30'::time, 'teoria', 'C-101'),
        (5, '16:00'::time, '18:00'::time, 'laboratorio', 'LAB-4')
) AS v;  -- grupo 005: lun 16:00-17:30, mié 16:00-17:30, vie 16:00-18:00

-- MAT-24100 Cálculo Diferencial e Integral III
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-24100', '001', 'Carlos Pérez Ruiz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '11:30'::time, '13:00'::time, 'teoria', 'A-204'),
        (4, '11:30'::time, '13:00'::time, 'teoria', 'A-204'),
        (5, '19:00'::time, '20:00'::time, 'laboratorio', 'LAB-3')
) AS v;  -- grupo 001: mar 11:30-13:00, jue 11:30-13:00, vie 19:00-20:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-24100', '002', 'María Sánchez Herrera' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '11:30'::time, '13:00'::time, 'teoria', 'A-102'),
        (4, '11:30'::time, '13:00'::time, 'teoria', 'A-102'),
        (5, '17:30'::time, '18:30'::time, 'laboratorio', 'LAB-2')
) AS v;  -- grupo 002: mar 11:30-13:00, jue 11:30-13:00, vie 17:30-18:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-24100', '003', 'Miguel Sánchez Mendoza' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '13:00'::time, '14:30'::time, 'teoria', 'C-104'),
        (3, '13:00'::time, '14:30'::time, 'teoria', 'C-104'),
        (5, '08:30'::time, '10:30'::time, 'laboratorio', 'LAB-6')
) AS v;  -- grupo 003: lun 13:00-14:30, mié 13:00-14:30, vie 08:30-10:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-24100', '004', 'Arturo Gutiérrez Gómez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '08:30'::time, '10:00'::time, 'teoria', 'B-201'),
        (3, '08:30'::time, '10:00'::time, 'teoria', 'B-201'),
        (2, '16:00'::time, '18:00'::time, 'laboratorio', 'LAB-1')
) AS v;  -- grupo 004: lun 08:30-10:00, mié 08:30-10:00, mar 16:00-18:00

-- MAT-14200 Geometría Analítica
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14200', '001', 'Roberto Navarro Navarro' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '14:30'::time, '16:00'::time, 'teoria', 'A-204'),
        (4, '14:30'::time, '16:00'::time, 'teoria', 'A-204')
) AS v;  -- grupo 001: mar 14:30-16:00, jue 14:30-16:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14200', '002', 'Roberto Navarro Navarro' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '07:00'::time, '08:30'::time, 'teoria', 'A-203'),
        (4, '07:00'::time, '08:30'::time, 'teoria', 'A-203')
) AS v;  -- grupo 002: mar 07:00-08:30, jue 07:00-08:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14200', '003', 'Gabriela García Morales' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '19:00'::time, '20:30'::time, 'teoria', 'A-204'),
        (4, '19:00'::time, '20:30'::time, 'teoria', 'A-204')
) AS v;  -- grupo 003: mar 19:00-20:30, jue 19:00-20:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14200', '004', 'Valeria Cruz Castillo' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '08:30'::time, '10:00'::time, 'teoria', 'B-204'),
        (4, '08:30'::time, '10:00'::time, 'teoria', 'B-204')
) AS v;  -- grupo 004: mar 08:30-10:00, jue 08:30-10:00

-- MAT-14300 Álgebra Superior I
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14300', '001', 'Laura Rodríguez Castillo' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '11:30'::time, '13:00'::time, 'teoria', 'B-201'),
        (3, '11:30'::time, '13:00'::time, 'teoria', 'B-201')
) AS v;  -- grupo 001: lun 11:30-13:00, mié 11:30-13:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14300', '002', 'Diego Chávez Castillo' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '16:00'::time, '17:30'::time, 'teoria', 'B-101'),
        (4, '16:00'::time, '17:30'::time, 'teoria', 'B-101')
) AS v;  -- grupo 002: mar 16:00-17:30, jue 16:00-17:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14300', '003', 'Andrés Ramírez Vargas' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '19:00'::time, '20:30'::time, 'teoria', 'C-102'),
        (4, '19:00'::time, '20:30'::time, 'teoria', 'C-102')
) AS v;  -- grupo 003: mar 19:00-20:30, jue 19:00-20:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14300', '004', 'Laura Reyes Chávez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '08:30'::time, '10:00'::time, 'teoria', 'C-202'),
        (3, '08:30'::time, '10:00'::time, 'teoria', 'C-202')
) AS v;  -- grupo 004: lun 08:30-10:00, mié 08:30-10:00

-- MAT-14301 Álgebra Superior II
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14301', '001', 'Héctor Navarro Rivera' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '17:30'::time, '19:00'::time, 'teoria', 'C-204'),
        (4, '17:30'::time, '19:00'::time, 'teoria', 'C-204')
) AS v;  -- grupo 001: mar 17:30-19:00, jue 17:30-19:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14301', '002', 'Emilio Flores Torres' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '13:00'::time, '14:30'::time, 'teoria', 'C-101'),
        (3, '13:00'::time, '14:30'::time, 'teoria', 'C-101')
) AS v;  -- grupo 002: lun 13:00-14:30, mié 13:00-14:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14301', '003', 'Patricia Navarro Díaz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '13:00'::time, '14:30'::time, 'teoria', 'C-202'),
        (4, '13:00'::time, '14:30'::time, 'teoria', 'C-202')
) AS v;  -- grupo 003: mar 13:00-14:30, jue 13:00-14:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14301', '004', 'Jorge Martínez Reyes' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '10:00'::time, '11:30'::time, 'teoria', 'B-103'),
        (3, '10:00'::time, '11:30'::time, 'teoria', 'B-103')
) AS v;  -- grupo 004: lun 10:00-11:30, mié 10:00-11:30

-- MAT-14600 Matemáticas Discretas
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14600', '001', 'Carlos Ríos Torres' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '11:30'::time, '13:00'::time, 'teoria', 'A-103'),
        (3, '11:30'::time, '13:00'::time, 'teoria', 'A-103')
) AS v;  -- grupo 001: lun 11:30-13:00, mié 11:30-13:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14600', '002', 'Arturo Hernández Vargas' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '16:00'::time, '17:30'::time, 'teoria', 'B-103'),
        (3, '16:00'::time, '17:30'::time, 'teoria', 'B-103')
) AS v;  -- grupo 002: lun 16:00-17:30, mié 16:00-17:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-14600', '003', 'Arturo Hernández Vargas' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '17:30'::time, '19:00'::time, 'teoria', 'B-102'),
        (3, '17:30'::time, '19:00'::time, 'teoria', 'B-102')
) AS v;  -- grupo 003: lun 17:30-19:00, mié 17:30-19:00

-- MAT-24200 Ecuaciones Diferenciales I
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-24200', '001', 'Elena López Chávez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '14:30'::time, '16:00'::time, 'teoria', 'B-104'),
        (4, '14:30'::time, '16:00'::time, 'teoria', 'B-104')
) AS v;  -- grupo 001: mar 14:30-16:00, jue 14:30-16:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-24200', '002', 'Elena López Chávez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '16:00'::time, '17:30'::time, 'teoria', 'A-103'),
        (3, '16:00'::time, '17:30'::time, 'teoria', 'A-103')
) AS v;  -- grupo 002: lun 16:00-17:30, mié 16:00-17:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-24200', '003', 'Andrés Ruiz Díaz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '07:00'::time, '08:30'::time, 'teoria', 'C-204'),
        (3, '07:00'::time, '08:30'::time, 'teoria', 'C-204')
) AS v;  -- grupo 003: lun 07:00-08:30, mié 07:00-08:30

-- MAT-24400 Álgebra Lineal
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-24400', '001', 'Andrés Herrera Reyes' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '11:30'::time, '13:00'::time, 'teoria', 'C-204'),
        (3, '11:30'::time, '13:00'::time, 'teoria', 'C-204')
) AS v;  -- grupo 001: lun 11:30-13:00, mié 11:30-13:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-24400', '002', 'Andrés Herrera Reyes' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '16:00'::time, '17:30'::time, 'teoria', 'A-102'),
        (3, '16:00'::time, '17:30'::time, 'teoria', 'A-102')
) AS v;  -- grupo 002: lun 16:00-17:30, mié 16:00-17:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-24400', '003', 'Elena Ramírez García' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '14:30'::time, '16:00'::time, 'teoria', 'C-102'),
        (4, '14:30'::time, '16:00'::time, 'teoria', 'C-102')
) AS v;  -- grupo 003: mar 14:30-16:00, jue 14:30-16:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-24400', '004', 'Lucía Ramírez Aguilar' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '10:00'::time, '11:30'::time, 'teoria', 'B-204'),
        (3, '10:00'::time, '11:30'::time, 'teoria', 'B-204')
) AS v;  -- grupo 004: lun 10:00-11:30, mié 10:00-11:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'MAT-24400', '005', 'Lucía Ramírez Aguilar' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '19:00'::time, '20:30'::time, 'teoria', 'C-104'),
        (3, '19:00'::time, '20:30'::time, 'teoria', 'C-104')
) AS v;  -- grupo 005: lun 19:00-20:30, mié 19:00-20:30

-- EST-10100 Estadística Descriptiva
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EST-10100', '001', 'Ana Rivera Reyes' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '16:00'::time, '17:30'::time, 'teoria', 'B-201'),
        (3, '16:00'::time, '17:30'::time, 'teoria', 'B-201'),
        (5, '11:30'::time, '12:30'::time, 'laboratorio', 'LAB-4')
) AS v;  -- grupo 001: lun 16:00-17:30, mié 16:00-17:30, vie 11:30-12:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EST-10100', '002', 'Ana Rivera Reyes' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '17:30'::time, '19:00'::time, 'teoria', 'C-101'),
        (3, '17:30'::time, '19:00'::time, 'teoria', 'C-101'),
        (4, '13:00'::time, '15:00'::time, 'laboratorio', 'LAB-1')
) AS v;  -- grupo 002: lun 17:30-19:00, mié 17:30-19:00, jue 13:00-15:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EST-10100', '003', 'Laura López Cruz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '14:30'::time, '16:00'::time, 'teoria', 'C-102'),
        (3, '14:30'::time, '16:00'::time, 'teoria', 'C-102'),
        (4, '07:00'::time, '08:00'::time, 'laboratorio', 'LAB-3')
) AS v;  -- grupo 003: lun 14:30-16:00, mié 14:30-16:00, jue 07:00-08:00

-- EST-24100 Cálculo de Probabilidades I
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EST-24100', '001', 'Jorge Gómez Ortiz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '11:30'::time, '13:00'::time, 'teoria', 'C-202'),
        (3, '11:30'::time, '13:00'::time, 'teoria', 'C-202')
) AS v;  -- grupo 001: lun 11:30-13:00, mié 11:30-13:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EST-24100', '002', 'Jorge Gómez Ortiz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '08:30'::time, '10:00'::time, 'teoria', 'C-103'),
        (3, '08:30'::time, '10:00'::time, 'teoria', 'C-103')
) AS v;  -- grupo 002: lun 08:30-10:00, mié 08:30-10:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EST-24100', '003', 'Valeria Navarro Martínez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '08:30'::time, '10:00'::time, 'teoria', 'B-102'),
        (3, '08:30'::time, '10:00'::time, 'teoria', 'B-102')
) AS v;  -- grupo 003: lun 08:30-10:00, mié 08:30-10:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EST-24100', '004', 'Óscar Ramírez Castillo' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '10:00'::time, '11:30'::time, 'teoria', 'C-102'),
        (4, '10:00'::time, '11:30'::time, 'teoria', 'C-102')
) AS v;  -- grupo 004: mar 10:00-11:30, jue 10:00-11:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EST-24100', '005', 'Tomás Morales Ortiz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '17:30'::time, '19:00'::time, 'teoria', 'C-104'),
        (4, '17:30'::time, '19:00'::time, 'teoria', 'C-104')
) AS v;  -- grupo 005: mar 17:30-19:00, jue 17:30-19:00

-- EST-24101 Cálculo de Probabilidades II
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EST-24101', '001', 'Elena Medina Gutiérrez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '10:00'::time, '11:30'::time, 'teoria', 'B-204'),
        (4, '10:00'::time, '11:30'::time, 'teoria', 'B-204')
) AS v;  -- grupo 001: mar 10:00-11:30, jue 10:00-11:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EST-24101', '002', 'Paula Sánchez Ramírez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '11:30'::time, '13:00'::time, 'teoria', 'B-204'),
        (4, '11:30'::time, '13:00'::time, 'teoria', 'B-204')
) AS v;  -- grupo 002: mar 11:30-13:00, jue 11:30-13:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EST-24101', '003', 'Paula Sánchez Ramírez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '17:30'::time, '19:00'::time, 'teoria', 'B-201'),
        (3, '17:30'::time, '19:00'::time, 'teoria', 'B-201')
) AS v;  -- grupo 003: lun 17:30-19:00, mié 17:30-19:00

-- EST-24102 Inferencia Estadística
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EST-24102', '001', 'Miguel Hernández Romero' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '16:00'::time, '17:30'::time, 'teoria', 'B-203'),
        (4, '16:00'::time, '17:30'::time, 'teoria', 'B-203'),
        (5, '16:00'::time, '18:00'::time, 'laboratorio', 'LAB-3')
) AS v;  -- grupo 001: mar 16:00-17:30, jue 16:00-17:30, vie 16:00-18:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EST-24102', '002', 'María Vargas López' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '11:30'::time, '13:00'::time, 'teoria', 'C-104'),
        (3, '11:30'::time, '13:00'::time, 'teoria', 'C-104'),
        (5, '10:00'::time, '11:00'::time, 'laboratorio', 'LAB-5')
) AS v;  -- grupo 002: lun 11:30-13:00, mié 11:30-13:00, vie 10:00-11:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EST-24102', '003', 'Paula Morales Cruz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '17:30'::time, '19:00'::time, 'teoria', 'C-202'),
        (3, '17:30'::time, '19:00'::time, 'teoria', 'C-202'),
        (5, '08:30'::time, '10:30'::time, 'laboratorio', 'LAB-3')
) AS v;  -- grupo 003: lun 17:30-19:00, mié 17:30-19:00, vie 08:30-10:30

-- ACT-11300 Matemáticas Financieras
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ACT-11300', '001', 'Héctor Sánchez Flores' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '13:00'::time, '14:30'::time, 'teoria', 'B-101'),
        (4, '13:00'::time, '14:30'::time, 'teoria', 'B-101')
) AS v;  -- grupo 001: mar 13:00-14:30, jue 13:00-14:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ACT-11300', '002', 'Elena Chávez Hernández' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '11:30'::time, '13:00'::time, 'teoria', 'A-201'),
        (4, '11:30'::time, '13:00'::time, 'teoria', 'A-201')
) AS v;  -- grupo 002: mar 11:30-13:00, jue 11:30-13:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ACT-11300', '003', 'Lucía Torres Herrera' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '17:30'::time, '19:00'::time, 'teoria', 'A-101'),
        (4, '17:30'::time, '19:00'::time, 'teoria', 'A-101')
) AS v;  -- grupo 003: mar 17:30-19:00, jue 17:30-19:00

-- ACT-11301 Cálculo Actuarial I
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ACT-11301', '001', 'Gabriela Díaz Rivera' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '14:30'::time, '16:00'::time, 'teoria', 'A-204'),
        (3, '14:30'::time, '16:00'::time, 'teoria', 'A-204')
) AS v;  -- grupo 001: lun 14:30-16:00, mié 14:30-16:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ACT-11301', '002', 'Gabriela Díaz Rivera' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '16:00'::time, '17:30'::time, 'teoria', 'C-203'),
        (4, '16:00'::time, '17:30'::time, 'teoria', 'C-203')
) AS v;  -- grupo 002: mar 16:00-17:30, jue 16:00-17:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ACT-11301', '003', 'Sofía Rodríguez Ortiz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '13:00'::time, '14:30'::time, 'teoria', 'A-102'),
        (3, '13:00'::time, '14:30'::time, 'teoria', 'A-102')
) AS v;  -- grupo 003: lun 13:00-14:30, mié 13:00-14:30

-- COM-11101 Algoritmos y Programas
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'COM-11101', '001', 'María López Medina' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '17:30'::time, '19:00'::time, 'teoria', 'A-202'),
        (4, '17:30'::time, '19:00'::time, 'teoria', 'A-202'),
        (1, '11:30'::time, '12:30'::time, 'laboratorio', 'LAB-3')
) AS v;  -- grupo 001: mar 17:30-19:00, jue 17:30-19:00, lun 11:30-12:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'COM-11101', '002', 'María López Medina' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '07:00'::time, '08:30'::time, 'teoria', 'C-204'),
        (4, '07:00'::time, '08:30'::time, 'teoria', 'C-204'),
        (5, '13:00'::time, '15:00'::time, 'laboratorio', 'LAB-6')
) AS v;  -- grupo 002: mar 07:00-08:30, jue 07:00-08:30, vie 13:00-15:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'COM-11101', '003', 'Emilio Rodríguez Ramírez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '11:30'::time, '13:00'::time, 'teoria', 'A-103'),
        (4, '11:30'::time, '13:00'::time, 'teoria', 'A-103'),
        (3, '10:00'::time, '12:00'::time, 'laboratorio', 'LAB-6')
) AS v;  -- grupo 003: mar 11:30-13:00, jue 11:30-13:00, mié 10:00-12:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'COM-11101', '004', 'Valeria Cruz Reyes' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '07:00'::time, '08:30'::time, 'teoria', 'A-202'),
        (3, '07:00'::time, '08:30'::time, 'teoria', 'A-202'),
        (2, '14:30'::time, '15:30'::time, 'laboratorio', 'LAB-1')
) AS v;  -- grupo 004: lun 07:00-08:30, mié 07:00-08:30, mar 14:30-15:30

-- COM-11102 Estructuras de Datos
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'COM-11102', '001', 'Arturo Morales Ramírez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '14:30'::time, '16:00'::time, 'teoria', 'C-101'),
        (3, '14:30'::time, '16:00'::time, 'teoria', 'C-101'),
        (2, '16:00'::time, '18:00'::time, 'laboratorio', 'LAB-6')
) AS v;  -- grupo 001: lun 14:30-16:00, mié 14:30-16:00, mar 16:00-18:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'COM-11102', '002', 'Roberto López Aguilar' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '17:30'::time, '19:00'::time, 'teoria', 'A-201'),
        (4, '17:30'::time, '19:00'::time, 'teoria', 'A-201'),
        (1, '19:00'::time, '20:00'::time, 'laboratorio', 'LAB-4')
) AS v;  -- grupo 002: mar 17:30-19:00, jue 17:30-19:00, lun 19:00-20:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'COM-11102', '003', 'Roberto López Aguilar' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '11:30'::time, '13:00'::time, 'teoria', 'A-101'),
        (4, '11:30'::time, '13:00'::time, 'teoria', 'A-101'),
        (5, '19:00'::time, '20:00'::time, 'laboratorio', 'LAB-4')
) AS v;  -- grupo 003: mar 11:30-13:00, jue 11:30-13:00, vie 19:00-20:00

-- COM-12101 Análisis de Algoritmos
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'COM-12101', '001', 'Andrés Romero Ruiz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '07:00'::time, '08:30'::time, 'teoria', 'A-204'),
        (4, '07:00'::time, '08:30'::time, 'teoria', 'A-204')
) AS v;  -- grupo 001: mar 07:00-08:30, jue 07:00-08:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'COM-12101', '002', 'Andrés Romero Ruiz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '10:00'::time, '11:30'::time, 'teoria', 'A-104'),
        (4, '10:00'::time, '11:30'::time, 'teoria', 'A-104')
) AS v;  -- grupo 002: mar 10:00-11:30, jue 10:00-11:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'COM-12101', '003', 'Fernanda Sánchez Martínez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '11:30'::time, '13:00'::time, 'teoria', 'C-202'),
        (4, '11:30'::time, '13:00'::time, 'teoria', 'C-202')
) AS v;  -- grupo 003: mar 11:30-13:00, jue 11:30-13:00

-- COM-12102 Bases de Datos
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'COM-12102', '001', 'Elena Morales Flores' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '16:00'::time, '17:30'::time, 'teoria', 'A-203'),
        (3, '16:00'::time, '17:30'::time, 'teoria', 'A-203'),
        (2, '08:30'::time, '10:30'::time, 'laboratorio', 'LAB-6')
) AS v;  -- grupo 001: lun 16:00-17:30, mié 16:00-17:30, mar 08:30-10:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'COM-12102', '002', 'Emilio Morales Sánchez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '07:00'::time, '08:30'::time, 'teoria', 'C-203'),
        (3, '07:00'::time, '08:30'::time, 'teoria', 'C-203'),
        (4, '07:00'::time, '08:00'::time, 'laboratorio', 'LAB-1')
) AS v;  -- grupo 002: lun 07:00-08:30, mié 07:00-08:30, jue 07:00-08:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'COM-12102', '003', 'Emilio Morales Sánchez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '08:30'::time, '10:00'::time, 'teoria', 'B-203'),
        (4, '08:30'::time, '10:00'::time, 'teoria', 'B-203'),
        (5, '19:00'::time, '20:00'::time, 'laboratorio', 'LAB-2')
) AS v;  -- grupo 003: mar 08:30-10:00, jue 08:30-10:00, vie 19:00-20:00

-- COM-12103 Ingeniería de Software
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'COM-12103', '001', 'María Chávez García' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '16:00'::time, '17:30'::time, 'teoria', 'A-104'),
        (3, '16:00'::time, '17:30'::time, 'teoria', 'A-104')
) AS v;  -- grupo 001: lun 16:00-17:30, mié 16:00-17:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'COM-12103', '002', 'Miguel Ruiz Romero' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '08:30'::time, '10:00'::time, 'teoria', 'B-203'),
        (3, '08:30'::time, '10:00'::time, 'teoria', 'B-203')
) AS v;  -- grupo 002: lun 08:30-10:00, mié 08:30-10:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'COM-12103', '003', 'Luis Torres Pérez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '10:00'::time, '11:30'::time, 'teoria', 'B-202'),
        (4, '10:00'::time, '11:30'::time, 'teoria', 'B-202')
) AS v;  -- grupo 003: mar 10:00-11:30, jue 10:00-11:30

-- SDI-11100 Organización de Computadoras
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'SDI-11100', '001', 'Javier Ramírez Medina' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '19:00'::time, '20:30'::time, 'teoria', 'B-103'),
        (3, '19:00'::time, '20:30'::time, 'teoria', 'B-103'),
        (5, '19:00'::time, '21:00'::time, 'laboratorio', 'LAB-1')
) AS v;  -- grupo 001: lun 19:00-20:30, mié 19:00-20:30, vie 19:00-21:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'SDI-11100', '002', 'Javier Ramírez Medina' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '14:30'::time, '16:00'::time, 'teoria', 'B-202'),
        (4, '14:30'::time, '16:00'::time, 'teoria', 'B-202'),
        (5, '07:00'::time, '08:00'::time, 'laboratorio', 'LAB-1')
) AS v;  -- grupo 002: mar 14:30-16:00, jue 14:30-16:00, vie 07:00-08:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'SDI-11100', '003', 'Claudia Sánchez Flores' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '13:00'::time, '14:30'::time, 'teoria', 'A-102'),
        (4, '13:00'::time, '14:30'::time, 'teoria', 'A-102'),
        (5, '10:00'::time, '11:00'::time, 'laboratorio', 'LAB-2')
) AS v;  -- grupo 003: mar 13:00-14:30, jue 13:00-14:30, vie 10:00-11:00

-- SDI-11101 Sistemas Operativos
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'SDI-11101', '001', 'Óscar López Cruz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '14:30'::time, '16:00'::time, 'teoria', 'A-102'),
        (4, '14:30'::time, '16:00'::time, 'teoria', 'A-102'),
        (1, '17:30'::time, '18:30'::time, 'laboratorio', 'LAB-1')
) AS v;  -- grupo 001: mar 14:30-16:00, jue 14:30-16:00, lun 17:30-18:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'SDI-11101', '002', 'Patricia González Ramírez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '08:30'::time, '10:00'::time, 'teoria', 'A-204'),
        (4, '08:30'::time, '10:00'::time, 'teoria', 'A-204'),
        (5, '08:30'::time, '09:30'::time, 'laboratorio', 'LAB-5')
) AS v;  -- grupo 002: mar 08:30-10:00, jue 08:30-10:00, vie 08:30-09:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'SDI-11101', '003', 'Patricia González Ramírez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '17:30'::time, '19:00'::time, 'teoria', 'A-102'),
        (3, '17:30'::time, '19:00'::time, 'teoria', 'A-102'),
        (4, '19:00'::time, '21:00'::time, 'laboratorio', 'LAB-5')
) AS v;  -- grupo 003: lun 17:30-19:00, mié 17:30-19:00, jue 19:00-21:00

-- CON-10100 Contabilidad
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'CON-10100', '001', 'Óscar Ruiz Hernández' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '08:30'::time, '10:00'::time, 'teoria', 'C-202'),
        (4, '08:30'::time, '10:00'::time, 'teoria', 'C-202')
) AS v;  -- grupo 001: mar 08:30-10:00, jue 08:30-10:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'CON-10100', '002', 'Tomás Flores González' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '14:30'::time, '16:00'::time, 'teoria', 'B-203'),
        (3, '14:30'::time, '16:00'::time, 'teoria', 'B-203')
) AS v;  -- grupo 002: lun 14:30-16:00, mié 14:30-16:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'CON-10100', '003', 'Roberto Martínez Flores' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '16:00'::time, '17:30'::time, 'teoria', 'B-102'),
        (4, '16:00'::time, '17:30'::time, 'teoria', 'B-102')
) AS v;  -- grupo 003: mar 16:00-17:30, jue 16:00-17:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'CON-10100', '004', 'Roberto Martínez Flores' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '17:30'::time, '19:00'::time, 'teoria', 'C-201'),
        (3, '17:30'::time, '19:00'::time, 'teoria', 'C-201')
) AS v;  -- grupo 004: lun 17:30-19:00, mié 17:30-19:00

-- DER-10100 Introducción al Derecho
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'DER-10100', '001', 'Javier Rivera Ortiz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '07:00'::time, '08:30'::time, 'teoria', 'A-103'),
        (3, '07:00'::time, '08:30'::time, 'teoria', 'A-103')
) AS v;  -- grupo 001: lun 07:00-08:30, mié 07:00-08:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'DER-10100', '002', 'Carlos Ruiz Díaz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '08:30'::time, '10:00'::time, 'teoria', 'C-204'),
        (3, '08:30'::time, '10:00'::time, 'teoria', 'C-204')
) AS v;  -- grupo 002: lun 08:30-10:00, mié 08:30-10:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'DER-10100', '003', 'Óscar Ruiz Navarro' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '14:30'::time, '16:00'::time, 'teoria', 'C-202'),
        (3, '14:30'::time, '16:00'::time, 'teoria', 'C-202')
) AS v;  -- grupo 003: lun 14:30-16:00, mié 14:30-16:00

-- ECO-10101 Introducción a la Economía
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-10101', '001', 'Lucía Ruiz Navarro' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '13:00'::time, '14:30'::time, 'teoria', 'C-204'),
        (3, '13:00'::time, '14:30'::time, 'teoria', 'C-204')
) AS v;  -- grupo 001: lun 13:00-14:30, mié 13:00-14:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-10101', '002', 'Lucía Ruiz Navarro' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '10:00'::time, '11:30'::time, 'teoria', 'A-202'),
        (3, '10:00'::time, '11:30'::time, 'teoria', 'A-202')
) AS v;  -- grupo 002: lun 10:00-11:30, mié 10:00-11:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-10101', '003', 'Arturo Reyes Navarro' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '07:00'::time, '08:30'::time, 'teoria', 'B-102'),
        (4, '07:00'::time, '08:30'::time, 'teoria', 'B-102')
) AS v;  -- grupo 003: mar 07:00-08:30, jue 07:00-08:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-10101', '004', 'Patricia Cruz García' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '13:00'::time, '14:30'::time, 'teoria', 'A-204'),
        (3, '13:00'::time, '14:30'::time, 'teoria', 'A-204')
) AS v;  -- grupo 004: lun 13:00-14:30, mié 13:00-14:30

-- ECO-11101 Teoría Microeconómica I
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-11101', '001', 'Ana González Mendoza' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '14:30'::time, '16:00'::time, 'teoria', 'B-104'),
        (3, '14:30'::time, '16:00'::time, 'teoria', 'B-104')
) AS v;  -- grupo 001: lun 14:30-16:00, mié 14:30-16:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-11101', '002', 'Claudia Hernández Ortiz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '08:30'::time, '10:00'::time, 'teoria', 'A-203'),
        (4, '08:30'::time, '10:00'::time, 'teoria', 'A-203')
) AS v;  -- grupo 002: mar 08:30-10:00, jue 08:30-10:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-11101', '003', 'Luis Aguilar Flores' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '14:30'::time, '16:00'::time, 'teoria', 'C-201'),
        (3, '14:30'::time, '16:00'::time, 'teoria', 'C-201')
) AS v;  -- grupo 003: lun 14:30-16:00, mié 14:30-16:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-11101', '004', 'Javier Mendoza López' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '19:00'::time, '20:30'::time, 'teoria', 'A-101'),
        (3, '19:00'::time, '20:30'::time, 'teoria', 'A-101')
) AS v;  -- grupo 004: lun 19:00-20:30, mié 19:00-20:30

-- ECO-11102 Teoría Microeconómica II
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-11102', '001', 'Gabriela Rodríguez Herrera' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '19:00'::time, '20:30'::time, 'teoria', 'A-203'),
        (3, '19:00'::time, '20:30'::time, 'teoria', 'A-203')
) AS v;  -- grupo 001: lun 19:00-20:30, mié 19:00-20:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-11102', '002', 'Claudia Ramírez Castillo' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '19:00'::time, '20:30'::time, 'teoria', 'B-101'),
        (3, '19:00'::time, '20:30'::time, 'teoria', 'B-101')
) AS v;  -- grupo 002: lun 19:00-20:30, mié 19:00-20:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-11102', '003', 'Ricardo Castillo Martínez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '08:30'::time, '10:00'::time, 'teoria', 'C-101'),
        (3, '08:30'::time, '10:00'::time, 'teoria', 'C-101')
) AS v;  -- grupo 003: lun 08:30-10:00, mié 08:30-10:00

-- ECO-12101 Teoría Macroeconómica I
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-12101', '001', 'Carlos Martínez González' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '14:30'::time, '16:00'::time, 'teoria', 'B-203'),
        (4, '14:30'::time, '16:00'::time, 'teoria', 'B-203')
) AS v;  -- grupo 001: mar 14:30-16:00, jue 14:30-16:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-12101', '002', 'Tomás Rivera Herrera' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '08:30'::time, '10:00'::time, 'teoria', 'C-104'),
        (4, '08:30'::time, '10:00'::time, 'teoria', 'C-104')
) AS v;  -- grupo 002: mar 08:30-10:00, jue 08:30-10:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-12101', '003', 'Gabriela Morales Romero' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '10:00'::time, '11:30'::time, 'teoria', 'B-101'),
        (3, '10:00'::time, '11:30'::time, 'teoria', 'B-101')
) AS v;  -- grupo 003: lun 10:00-11:30, mié 10:00-11:30

-- ECO-12102 Teoría Macroeconómica II
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-12102', '001', 'Paula González Castillo' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '13:00'::time, '14:30'::time, 'teoria', 'C-203'),
        (3, '13:00'::time, '14:30'::time, 'teoria', 'C-203')
) AS v;  -- grupo 001: lun 13:00-14:30, mié 13:00-14:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-12102', '002', 'Óscar Medina Chávez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '19:00'::time, '20:30'::time, 'teoria', 'C-203'),
        (3, '19:00'::time, '20:30'::time, 'teoria', 'C-203')
) AS v;  -- grupo 002: lun 19:00-20:30, mié 19:00-20:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-12102', '003', 'Ricardo Castillo Ríos' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '07:00'::time, '08:30'::time, 'teoria', 'A-104'),
        (3, '07:00'::time, '08:30'::time, 'teoria', 'A-104')
) AS v;  -- grupo 003: lun 07:00-08:30, mié 07:00-08:30

-- ECO-13101 Econometría I
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-13101', '001', 'Óscar García Ríos' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '08:30'::time, '10:00'::time, 'teoria', 'A-202'),
        (3, '08:30'::time, '10:00'::time, 'teoria', 'A-202'),
        (5, '14:30'::time, '16:30'::time, 'laboratorio', 'LAB-2')
) AS v;  -- grupo 001: lun 08:30-10:00, mié 08:30-10:00, vie 14:30-16:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-13101', '002', 'Óscar García Ríos' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '11:30'::time, '13:00'::time, 'teoria', 'B-104'),
        (4, '11:30'::time, '13:00'::time, 'teoria', 'B-104'),
        (5, '19:00'::time, '21:00'::time, 'laboratorio', 'LAB-5')
) AS v;  -- grupo 002: mar 11:30-13:00, jue 11:30-13:00, vie 19:00-21:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-13101', '003', 'Óscar Morales Rivera' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '07:00'::time, '08:30'::time, 'teoria', 'C-104'),
        (4, '07:00'::time, '08:30'::time, 'teoria', 'C-104'),
        (5, '07:00'::time, '09:00'::time, 'laboratorio', 'LAB-4')
) AS v;  -- grupo 003: mar 07:00-08:30, jue 07:00-08:30, vie 07:00-09:00

-- ECO-14101 Historia Económica de México
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-14101', '001', 'Paula López Aguilar' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '14:30'::time, '16:00'::time, 'teoria', 'B-204'),
        (4, '14:30'::time, '16:00'::time, 'teoria', 'B-204')
) AS v;  -- grupo 001: mar 14:30-16:00, jue 14:30-16:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-14101', '002', 'Tomás Aguilar Romero' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '16:00'::time, '17:30'::time, 'teoria', 'B-103'),
        (4, '16:00'::time, '17:30'::time, 'teoria', 'B-103')
) AS v;  -- grupo 002: mar 16:00-17:30, jue 16:00-17:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'ECO-14101', '003', 'Tomás Ortiz Rodríguez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '10:00'::time, '11:30'::time, 'teoria', 'A-104'),
        (3, '10:00'::time, '11:30'::time, 'teoria', 'A-104')
) AS v;  -- grupo 003: lun 10:00-11:30, mié 10:00-11:30

-- HIS-11101 Historia Sociopolítica de México
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'HIS-11101', '001', 'Fernanda Reyes Gutiérrez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '13:00'::time, '14:30'::time, 'teoria', 'C-103'),
        (4, '13:00'::time, '14:30'::time, 'teoria', 'C-103')
) AS v;  -- grupo 001: mar 13:00-14:30, jue 13:00-14:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'HIS-11101', '002', 'Jorge Castillo Ríos' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '11:30'::time, '13:00'::time, 'teoria', 'B-201'),
        (4, '11:30'::time, '13:00'::time, 'teoria', 'B-201')
) AS v;  -- grupo 002: mar 11:30-13:00, jue 11:30-13:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'HIS-11101', '003', 'Mariana Mendoza Ramírez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '16:00'::time, '17:30'::time, 'teoria', 'A-202'),
        (4, '16:00'::time, '17:30'::time, 'teoria', 'A-202')
) AS v;  -- grupo 003: mar 16:00-17:30, jue 16:00-17:30

-- EGN-17121 Ideas e Instituciones Políticas y Sociales I
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17121', '001', 'María Herrera Ortiz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '19:00'::time, '20:30'::time, 'teoria', 'C-101'),
        (3, '19:00'::time, '20:30'::time, 'teoria', 'C-101')
) AS v;  -- grupo 001: lun 19:00-20:30, mié 19:00-20:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17121', '002', 'Sofía Ortiz Ríos' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '07:00'::time, '08:30'::time, 'teoria', 'A-102'),
        (4, '07:00'::time, '08:30'::time, 'teoria', 'A-102')
) AS v;  -- grupo 002: mar 07:00-08:30, jue 07:00-08:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17121', '003', 'Héctor Ruiz Rivera' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '13:00'::time, '14:30'::time, 'teoria', 'B-203'),
        (4, '13:00'::time, '14:30'::time, 'teoria', 'B-203')
) AS v;  -- grupo 003: mar 13:00-14:30, jue 13:00-14:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17121', '004', 'Héctor Ruiz Rivera' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '16:00'::time, '17:30'::time, 'teoria', 'B-203'),
        (3, '16:00'::time, '17:30'::time, 'teoria', 'B-203')
) AS v;  -- grupo 004: lun 16:00-17:30, mié 16:00-17:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17121', '005', 'Diego Rivera Chávez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '19:00'::time, '20:30'::time, 'teoria', 'B-202'),
        (4, '19:00'::time, '20:30'::time, 'teoria', 'B-202')
) AS v;  -- grupo 005: mar 19:00-20:30, jue 19:00-20:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17121', '006', 'Miguel Vargas Navarro' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '19:00'::time, '20:30'::time, 'teoria', 'A-202'),
        (4, '19:00'::time, '20:30'::time, 'teoria', 'A-202')
) AS v;  -- grupo 006: mar 19:00-20:30, jue 19:00-20:30

-- EGN-17122 Ideas e Instituciones Políticas y Sociales II
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17122', '001', 'Daniela González González' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '16:00'::time, '17:30'::time, 'teoria', 'C-201'),
        (3, '16:00'::time, '17:30'::time, 'teoria', 'C-201')
) AS v;  -- grupo 001: lun 16:00-17:30, mié 16:00-17:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17122', '002', 'Daniela González González' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '17:30'::time, '19:00'::time, 'teoria', 'C-201'),
        (4, '17:30'::time, '19:00'::time, 'teoria', 'C-201')
) AS v;  -- grupo 002: mar 17:30-19:00, jue 17:30-19:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17122', '003', 'María Ríos Pérez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '11:30'::time, '13:00'::time, 'teoria', 'C-103'),
        (3, '11:30'::time, '13:00'::time, 'teoria', 'C-103')
) AS v;  -- grupo 003: lun 11:30-13:00, mié 11:30-13:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17122', '004', 'Luis Díaz Romero' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '19:00'::time, '20:30'::time, 'teoria', 'C-101'),
        (4, '19:00'::time, '20:30'::time, 'teoria', 'C-101')
) AS v;  -- grupo 004: mar 19:00-20:30, jue 19:00-20:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17122', '005', 'Luis Díaz Romero' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '14:30'::time, '16:00'::time, 'teoria', 'B-202'),
        (3, '14:30'::time, '16:00'::time, 'teoria', 'B-202')
) AS v;  -- grupo 005: lun 14:30-16:00, mié 14:30-16:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17122', '006', 'Héctor Ortiz Romero' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '13:00'::time, '14:30'::time, 'teoria', 'C-202'),
        (3, '13:00'::time, '14:30'::time, 'teoria', 'C-202')
) AS v;  -- grupo 006: lun 13:00-14:30, mié 13:00-14:30

-- EGN-17123 Ideas e Instituciones Políticas y Sociales III
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17123', '001', 'Patricia Medina Díaz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '08:30'::time, '10:00'::time, 'teoria', 'B-204'),
        (3, '08:30'::time, '10:00'::time, 'teoria', 'B-204')
) AS v;  -- grupo 001: lun 08:30-10:00, mié 08:30-10:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17123', '002', 'Mariana Castillo Romero' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '19:00'::time, '20:30'::time, 'teoria', 'B-104'),
        (4, '19:00'::time, '20:30'::time, 'teoria', 'B-104')
) AS v;  -- grupo 002: mar 19:00-20:30, jue 19:00-20:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17123', '003', 'Mariana Castillo Romero' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '14:30'::time, '16:00'::time, 'teoria', 'C-203'),
        (4, '14:30'::time, '16:00'::time, 'teoria', 'C-203')
) AS v;  -- grupo 003: mar 14:30-16:00, jue 14:30-16:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17123', '004', 'Laura Martínez Romero' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '11:30'::time, '13:00'::time, 'teoria', 'A-102'),
        (3, '11:30'::time, '13:00'::time, 'teoria', 'A-102')
) AS v;  -- grupo 004: lun 11:30-13:00, mié 11:30-13:00

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17123', '005', 'Gabriela Pérez Ortiz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '16:00'::time, '17:30'::time, 'teoria', 'A-101'),
        (3, '16:00'::time, '17:30'::time, 'teoria', 'A-101')
) AS v;  -- grupo 005: lun 16:00-17:30, mié 16:00-17:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17123', '006', 'Mariana Martínez Mendoza' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '19:00'::time, '20:30'::time, 'teoria', 'A-204'),
        (3, '19:00'::time, '20:30'::time, 'teoria', 'A-204')
) AS v;  -- grupo 006: lun 19:00-20:30, mié 19:00-20:30

-- EGN-17124 Problemas de la Civilización Contemporánea I
WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17124', '001', 'Emilio González Sánchez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '07:00'::time, '08:30'::time, 'teoria', 'C-202'),
        (4, '07:00'::time, '08:30'::time, 'teoria', 'C-202')
) AS v;  -- grupo 001: mar 07:00-08:30, jue 07:00-08:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17124', '002', 'Emilio González Sánchez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '16:00'::time, '17:30'::time, 'teoria', 'C-202'),
        (3, '16:00'::time, '17:30'::time, 'teoria', 'C-202')
) AS v;  -- grupo 002: lun 16:00-17:30, mié 16:00-17:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17124', '003', 'Patricia Romero Cruz' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '16:00'::time, '17:30'::time, 'teoria', 'C-101'),
        (4, '16:00'::time, '17:30'::time, 'teoria', 'C-101')
) AS v;  -- grupo 003: mar 16:00-17:30, jue 16:00-17:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17124', '004', 'Carlos Herrera Pérez' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '19:00'::time, '20:30'::time, 'teoria', 'C-103'),
        (3, '19:00'::time, '20:30'::time, 'teoria', 'C-103')
) AS v;  -- grupo 004: lun 19:00-20:30, mié 19:00-20:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17124', '005', 'Paula Navarro Flores' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (1, '19:00'::time, '20:30'::time, 'teoria', 'A-102'),
        (3, '19:00'::time, '20:30'::time, 'teoria', 'A-102')
) AS v;  -- grupo 005: lun 19:00-20:30, mié 19:00-20:30

WITH g AS (
    INSERT INTO grupos (periodo_id, materia_clave, numero, profesor)
    SELECT id, 'EGN-17124', '006', 'Paula Navarro Flores' FROM periodos WHERE activo
    RETURNING id
)
INSERT INTO sesiones (grupo_id, dia, hora_inicio, hora_fin, tipo, salon)
SELECT g.id, v.* FROM g, (VALUES
        (2, '08:30'::time, '10:00'::time, 'teoria', 'C-201'),
        (4, '08:30'::time, '10:00'::time, 'teoria', 'C-201')
) AS v;  -- grupo 006: mar 08:30-10:00, jue 08:30-10:00

COMMIT;
