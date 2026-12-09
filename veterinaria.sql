DROP TABLE IF EXISTS consultas, mascotas, veterinarios, duenos CASCADE;

-- Dueños de las mascotas
CREATE TABLE duenos (
    id_dueno   SERIAL PRIMARY KEY,
    nombre     VARCHAR(80)  NOT NULL,
    telefono   VARCHAR(15)  NOT NULL UNIQUE,
    correo     VARCHAR(80)  UNIQUE,
    ciudad     VARCHAR(50)  NOT NULL
);

-- Mascotas (tabla principal)
CREATE TABLE mascotas (
    id_mascota SERIAL PRIMARY KEY,
    nombre     VARCHAR(50)  NOT NULL,
    especie    VARCHAR(30)  NOT NULL,
    raza       VARCHAR(50)  NOT NULL,
    edad       INT          NOT NULL CHECK (edad BETWEEN 0 AND 40),
    id_dueno   INT          NOT NULL REFERENCES duenos(id_dueno)
);

-- Veterinarios
CREATE TABLE veterinarios (
    id_veterinario SERIAL PRIMARY KEY,
    nombre         VARCHAR(80)  NOT NULL,
    especialidad   VARCHAR(50)  NOT NULL,
    licencia       VARCHAR(20)  NOT NULL UNIQUE,
    salario        NUMERIC(10,2) NOT NULL CHECK (salario > 0)
);

-- Consultas: tabla intermedia (muchos a muchos entre mascotas y veterinarios)
CREATE TABLE consultas (
    id_consulta    SERIAL PRIMARY KEY,
    id_mascota     INT  NOT NULL REFERENCES mascotas(id_mascota) ON DELETE CASCADE,
    id_veterinario INT  NOT NULL REFERENCES veterinarios(id_veterinario),
    fecha          DATE NOT NULL,
    motivo         VARCHAR(100) NOT NULL,
    costo          NUMERIC(10,2) NOT NULL CHECK (costo >= 0),
    UNIQUE (id_mascota, id_veterinario, fecha)
);

-- Registros
INSERT INTO duenos (nombre, telefono, correo, ciudad) VALUES
('Ana Pérez',      '809-555-0101', 'ana@correo.com',    'Santo Domingo'),
('Luis Gómez',     '809-555-0102', 'luis@correo.com',   'Santiago'),
('María Rodríguez','829-555-0103', 'maria@correo.com',  'Santo Domingo'),
('Carlos Díaz',    '849-555-0104', 'carlos@correo.com', 'La Vega'),
('Laura Fernández','809-555-0105', 'laura@correo.com',  'Santiago'),
('Pedro Martínez', '829-555-0106', 'pedro@correo.com',  'San Cristóbal'),
('Sofía Reyes',    '849-555-0107', 'sofia@correo.com',  'Santo Domingo'),
('Jorge Castillo', '809-555-0108', NULL,                'La Romana'),
('Elena Núñez',    '829-555-0109', 'elena@correo.com',  'Santo Domingo');

-- Elena (id 9) no tiene mascotas, para probar el LEFT JOIN
INSERT INTO mascotas (nombre, especie, raza, edad, id_dueno) VALUES
('Max',   'Perro',  'Labrador',        5, 1),
('Luna',  'Gato',   'Siamés',          3, 2),
('Rocky', 'Perro',  'Bulldog',         7, 3),
('Michi', 'Gato',   'Persa',           2, 4),
('Toby',  'Perro',  'Poodle',          9, 5),
('Coco',  'Ave',    'Cotorra',         4, 6),
('Nina',  'Conejo', 'Mini Lop',        1, 7),
('Simba', 'Gato',   'Criollo',         6, 8),
('Bruno', 'Perro',  'Pastor Alemán',   4, 1);

INSERT INTO veterinarios (nombre, especialidad, licencia, salario) VALUES
('Dra. Carmen Ruiz',    'Medicina general', 'VET-001', 55000),
('Dr. José Almánzar',   'Cirugía',          'VET-002', 75000),
('Dra. Paola Santos',   'Dermatología',     'VET-003', 62000),
('Dr. Miguel Herrera',  'Medicina general', 'VET-004', 52000),
('Dra. Rosa Jiménez',   'Animales exóticos','VET-005', 68000),
('Dr. Andrés Mejía',    'Odontología',      'VET-006', 58000),
('Dra. Julia Vargas',   'Cardiología',      'VET-007', 80000),
('Dr. Ramón Peña',      'Cirugía',          'VET-008', 72000);

-- Nina (id 7) y el Dr. Peña (id 8) no tienen consultas
INSERT INTO consultas (id_mascota, id_veterinario, fecha, motivo, costo) VALUES
(1, 1, '2026-09-05', 'Vacunación',          1200),
(1, 2, '2026-10-12', 'Cirugía menor',       6500),
(2, 3, '2026-09-18', 'Alergia en la piel',  1800),
(3, 7, '2026-10-02', 'Chequeo del corazón', 3000),
(4, 4, '2026-10-20', 'Desparasitación',      900),
(5, 6, '2026-11-03', 'Limpieza dental',     2500),
(6, 5, '2026-11-10', 'Pérdida de plumas',   1500),
(8, 1, '2026-11-15', 'Chequeo general',     1000),
(9, 1, '2026-11-22', 'Vacunación',          1200),
(3, 1, '2026-12-01', 'Chequeo general',     1000);

-- CONSULTAS SELECT

-- 1. WHERE: perros registrados
SELECT * FROM mascotas WHERE especie = 'Perro';

-- 2. ORDER BY: mascotas de mayor a menor edad
SELECT nombre, especie, edad FROM mascotas ORDER BY edad DESC;

-- 3. WHERE + ORDER BY: consultas de más de RD$1,500
SELECT fecha, motivo, costo FROM consultas WHERE costo > 1500 ORDER BY costo DESC;

-- 4. GROUP BY: cantidad de mascotas por especie
SELECT especie, COUNT(*) AS cantidad FROM mascotas GROUP BY especie;

-- 5. GROUP BY + HAVING: veterinarios con más de 1 consulta
SELECT id_veterinario, COUNT(*) AS total_consultas
FROM consultas
GROUP BY id_veterinario
HAVING COUNT(*) > 1;

-- 6. INNER JOIN: mascotas con su dueño
SELECT m.nombre AS mascota, m.especie, d.nombre AS dueno, d.telefono
FROM mascotas m
INNER JOIN duenos d ON m.id_dueno = d.id_dueno;

-- 7. INNER JOIN de 3 tablas: historial de consultas
SELECT c.fecha, m.nombre AS mascota, v.nombre AS veterinario, c.motivo, c.costo
FROM consultas c
INNER JOIN mascotas m     ON c.id_mascota = m.id_mascota
INNER JOIN veterinarios v ON c.id_veterinario = v.id_veterinario
ORDER BY c.fecha;

-- 8. LEFT JOIN: todos los dueños, tengan o no mascotas
SELECT d.nombre AS dueno, m.nombre AS mascota
FROM duenos d
LEFT JOIN mascotas m ON d.id_dueno = m.id_dueno
ORDER BY d.nombre;

-- 9. LEFT JOIN + GROUP BY: ingresos por veterinario
SELECT v.nombre, COUNT(c.id_consulta) AS consultas, COALESCE(SUM(c.costo), 0) AS ingresos
FROM veterinarios v
LEFT JOIN consultas c ON v.id_veterinario = c.id_veterinario
GROUP BY v.id_veterinario, v.nombre
ORDER BY ingresos DESC;

-- 10. Subconsulta: consultas con costo mayor al promedio
SELECT fecha, motivo, costo
FROM consultas
WHERE costo > (SELECT AVG(costo) FROM consultas);

-- 11. Subconsulta: mascotas sin consultas
SELECT nombre, especie
FROM mascotas
WHERE id_mascota NOT IN (SELECT id_mascota FROM consultas);

-- VISTAS

-- Mascotas con su dueño
CREATE OR REPLACE VIEW vista_mascotas AS
SELECT m.id_mascota, m.nombre, m.especie, m.raza, m.edad, d.nombre AS dueno
FROM mascotas m
INNER JOIN duenos d ON m.id_dueno = d.id_dueno;

-- Historial de consultas
CREATE OR REPLACE VIEW vista_consultas AS
SELECT c.fecha, m.nombre AS mascota, d.nombre AS dueno,
       v.nombre AS veterinario, c.motivo, c.costo
FROM consultas c
INNER JOIN mascotas m     ON c.id_mascota = m.id_mascota
INNER JOIN duenos d       ON m.id_dueno = d.id_dueno
INNER JOIN veterinarios v ON c.id_veterinario = v.id_veterinario;

-- Estadística por veterinario
CREATE OR REPLACE VIEW vista_estadistica AS
SELECT v.nombre AS veterinario, COUNT(c.id_consulta) AS consultas,
       SUM(c.costo) AS total, ROUND(AVG(c.costo), 2) AS promedio
FROM veterinarios v
INNER JOIN consultas c ON v.id_veterinario = c.id_veterinario
GROUP BY v.id_veterinario, v.nombre;

-- PROCEDIMIENTOS ALMACENADOS

-- Agregar mascota
CREATE OR REPLACE PROCEDURE sp_agregar_mascota(
    p_nombre VARCHAR, p_especie VARCHAR, p_raza VARCHAR, p_edad INT, p_id_dueno INT)
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO mascotas (nombre, especie, raza, edad, id_dueno)
    VALUES (p_nombre, p_especie, p_raza, p_edad, p_id_dueno);
END;
$$;

-- Actualizar nombre y edad
CREATE OR REPLACE PROCEDURE sp_actualizar_mascota(p_id INT, p_nombre VARCHAR, p_edad INT)
LANGUAGE plpgsql AS $$
BEGIN
    UPDATE mascotas SET nombre = p_nombre, edad = p_edad WHERE id_mascota = p_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'La mascota % no existe', p_id;
    END IF;
END;
$$;

-- Eliminar mascota (sus consultas se borran en cascada)
CREATE OR REPLACE PROCEDURE sp_eliminar_mascota(p_id INT)
LANGUAGE plpgsql AS $$
BEGIN
    DELETE FROM mascotas WHERE id_mascota = p_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'La mascota % no existe', p_id;
    END IF;
END;
$$;

-- Probar las vistas
SELECT * FROM vista_mascotas ORDER BY id_mascota;
SELECT * FROM vista_consultas ORDER BY fecha;
SELECT * FROM vista_estadistica ORDER BY total DESC;
