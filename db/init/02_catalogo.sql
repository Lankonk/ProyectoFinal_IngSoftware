-- =============================================================
-- Catálogo: carreras del ITAM y periodos académicos
-- Datos FICTICIOS para desarrollo. Se ejecuta automáticamente
-- después de 01_schema.sql la primera vez que arranca el
-- contenedor (los scripts corren en orden alfabético).
-- =============================================================

BEGIN;

-- Todas las licenciaturas aparecen en el selector; solo Actuaría,
-- Economía e Ingeniería en Computación tienen plan cargado (03_planes.sql).
INSERT INTO carreras (nombre) VALUES
    ('Actuaría'),
    ('Administración'),
    ('Ciencia de Datos'),
    ('Ciencia Política'),
    ('Contaduría Pública y Estrategia Financiera'),
    ('Derecho'),
    ('Dirección Financiera'),
    ('Economía'),
    ('Ingeniería en Computación'),
    ('Ingeniería en Mecatrónica'),
    ('Ingeniería Industrial'),
    ('Ingeniería en Negocios'),
    ('Matemáticas Aplicadas'),
    ('Mercadotecnia'),
    ('Relaciones Internacionales');

-- Solo el periodo activo tiene oferta de grupos (04_oferta.sql).
INSERT INTO periodos (nombre, fecha_inicio, fecha_fin, activo) VALUES
    ('Otoño 2026', '2026-08-10', '2026-12-12', FALSE),
    ('Primavera 2027', '2027-01-11', '2027-05-22', TRUE);

COMMIT;
