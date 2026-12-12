-- =============================================================
-- Planes de estudio: Actuaría, Computación y Economía
-- Datos FICTICIOS para desarrollo. Se ejecuta automáticamente
-- después de 01_schema.sql la primera vez que arranca el
-- contenedor (los scripts corren en orden alfabético).
-- =============================================================

BEGIN;

-- Materias. Varias se comparten entre carreras (cálculos, álgebra lineal,
-- probabilidad, Ideas e Instituciones) y no siempre en el mismo semestre.
INSERT INTO materias (clave, nombre, creditos) VALUES
    ('MAT-14100', 'Cálculo Diferencial e Integral I', 6),
    ('MAT-14101', 'Cálculo Diferencial e Integral II', 6),
    ('MAT-24100', 'Cálculo Diferencial e Integral III', 6),
    ('MAT-14200', 'Geometría Analítica', 6),
    ('MAT-14300', 'Álgebra Superior I', 6),
    ('MAT-14301', 'Álgebra Superior II', 6),
    ('MAT-14600', 'Matemáticas Discretas', 6),
    ('MAT-24200', 'Ecuaciones Diferenciales I', 6),
    ('MAT-24400', 'Álgebra Lineal', 6),
    ('EST-10100', 'Estadística Descriptiva', 6),
    ('EST-24100', 'Cálculo de Probabilidades I', 6),
    ('EST-24101', 'Cálculo de Probabilidades II', 6),
    ('EST-24102', 'Inferencia Estadística', 6),
    ('ACT-11300', 'Matemáticas Financieras', 6),
    ('ACT-11301', 'Cálculo Actuarial I', 6),
    ('COM-11101', 'Algoritmos y Programas', 8),
    ('COM-11102', 'Estructuras de Datos', 8),
    ('COM-12101', 'Análisis de Algoritmos', 6),
    ('COM-12102', 'Bases de Datos', 8),
    ('COM-12103', 'Ingeniería de Software', 6),
    ('SDI-11100', 'Organización de Computadoras', 8),
    ('SDI-11101', 'Sistemas Operativos', 8),
    ('CON-10100', 'Contabilidad', 6),
    ('DER-10100', 'Introducción al Derecho', 6),
    ('ECO-10101', 'Introducción a la Economía', 6),
    ('ECO-11101', 'Teoría Microeconómica I', 6),
    ('ECO-11102', 'Teoría Microeconómica II', 6),
    ('ECO-12101', 'Teoría Macroeconómica I', 6),
    ('ECO-12102', 'Teoría Macroeconómica II', 6),
    ('ECO-13101', 'Econometría I', 6),
    ('ECO-14101', 'Historia Económica de México', 6),
    ('HIS-11101', 'Historia Sociopolítica de México', 6),
    ('EGN-17121', 'Ideas e Instituciones Políticas y Sociales I', 6),
    ('EGN-17122', 'Ideas e Instituciones Políticas y Sociales II', 6),
    ('EGN-17123', 'Ideas e Instituciones Políticas y Sociales III', 6),
    ('EGN-17124', 'Problemas de la Civilización Contemporánea I', 6);

-- Plan de Actuaría
INSERT INTO plan_materia (carrera_id, materia_clave, semestre)
SELECT c.id, v.clave, v.semestre
FROM carreras c,
(VALUES
    ('MAT-14100', 1),
    ('MAT-14300', 1),
    ('MAT-14200', 1),
    ('CON-10100', 1),
    ('EGN-17121', 1),
    ('MAT-14101', 2),
    ('MAT-14301', 2),
    ('COM-11101', 2),
    ('ECO-10101', 2),
    ('EGN-17122', 2),
    ('MAT-24100', 3),
    ('MAT-24400', 3),
    ('EST-24100', 3),
    ('ACT-11300', 3),
    ('EGN-17123', 3),
    ('EST-24101', 4),
    ('MAT-24200', 4),
    ('ACT-11301', 4),
    ('ECO-11101', 4),
    ('EGN-17124', 4)
) AS v (clave, semestre)
WHERE c.nombre = 'Actuaría';

-- Plan de Ingeniería en Computación
INSERT INTO plan_materia (carrera_id, materia_clave, semestre)
SELECT c.id, v.clave, v.semestre
FROM carreras c,
(VALUES
    ('MAT-14100', 1),
    ('MAT-14300', 1),
    ('MAT-14200', 1),
    ('COM-11101', 1),
    ('EGN-17121', 1),
    ('MAT-14101', 2),
    ('MAT-14301', 2),
    ('COM-11102', 2),
    ('MAT-14600', 2),
    ('EGN-17122', 2),
    ('MAT-24100', 3),
    ('MAT-24400', 3),
    ('COM-12101', 3),
    ('SDI-11100', 3),
    ('EGN-17123', 3),
    ('EST-24100', 4),
    ('COM-12102', 4),
    ('COM-12103', 4),
    ('SDI-11101', 4),
    ('EGN-17124', 4)
) AS v (clave, semestre)
WHERE c.nombre = 'Ingeniería en Computación';

-- Plan de Economía
INSERT INTO plan_materia (carrera_id, materia_clave, semestre)
SELECT c.id, v.clave, v.semestre
FROM carreras c,
(VALUES
    ('MAT-14100', 1),
    ('ECO-10101', 1),
    ('CON-10100', 1),
    ('DER-10100', 1),
    ('EGN-17121', 1),
    ('MAT-14101', 2),
    ('ECO-11101', 2),
    ('EST-10100', 2),
    ('HIS-11101', 2),
    ('EGN-17122', 2),
    ('MAT-24400', 3),
    ('EST-24100', 3),
    ('ECO-11102', 3),
    ('ECO-12101', 3),
    ('EGN-17123', 3),
    ('EST-24102', 4),
    ('ECO-12102', 4),
    ('ECO-13101', 4),
    ('ECO-14101', 4),
    ('EGN-17124', 4)
) AS v (clave, semestre)
WHERE c.nombre = 'Economía';

-- Prerrequisitos: solo se usan para mostrar un aviso en la app.
INSERT INTO prerrequisitos (materia_clave, requisito_clave) VALUES
    ('MAT-14101', 'MAT-14100'),
    ('MAT-24100', 'MAT-14101'),
    ('MAT-14301', 'MAT-14300'),
    ('MAT-24400', 'MAT-14100'),
    ('MAT-24200', 'MAT-24100'),
    ('EST-24100', 'MAT-14101'),
    ('EST-24101', 'EST-24100'),
    ('EST-24102', 'EST-24100'),
    ('ACT-11301', 'ACT-11300'),
    ('COM-11102', 'COM-11101'),
    ('COM-12101', 'COM-11102'),
    ('COM-12102', 'COM-11102'),
    ('COM-12103', 'COM-11102'),
    ('SDI-11101', 'SDI-11100'),
    ('ECO-11101', 'ECO-10101'),
    ('ECO-11102', 'ECO-11101'),
    ('ECO-12101', 'ECO-10101'),
    ('ECO-12102', 'ECO-12101'),
    ('ECO-13101', 'EST-24100'),
    ('EGN-17122', 'EGN-17121'),
    ('EGN-17123', 'EGN-17122'),
    ('EGN-17124', 'EGN-17123');

COMMIT;
