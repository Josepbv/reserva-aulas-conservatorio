-- =====================================================================
-- Datos de prueba para el desarrollo. No son datos reales del centro.
-- =====================================================================

-- Horario de ejemplo (pendiente de ajustar al horario real del centro).
INSERT INTO configuracion_centro (hora_apertura, hora_cierre)
VALUES ('08:00', '22:00');

-- Un usuario de cada rol. Las contraseñas se generarán más adelante con
-- Symfony; de momento el campo lleva un texto provisional.
INSERT INTO usuario (nombre, apellidos, email, contrasena_hash, rol, configuracion_id) VALUES
    ('Ana',   'Prueba Alumna',  'alumna@conservatorio.test',  'PENDIENTE', 'ALUMNO',         NULL),
    ('Pau',   'Prueba Profesor', 'profesor@conservatorio.test', 'PENDIENTE', 'PROFESOR',       NULL),
    ('Marta', 'Prueba Admin',    'admin@conservatorio.test',    'PENDIENTE', 'ADMINISTRACION', 1);

-- Las 5 aulas de estudio del centro de referencia y 3 aulas de clase.
INSERT INTO aula (nombre, tipo) VALUES
    ('Estudio 1', 'ESTUDIO'),
    ('Estudio 2', 'ESTUDIO'),
    ('Estudio 3', 'ESTUDIO'),
    ('Estudio 4', 'ESTUDIO'),
    ('Estudio 5', 'ESTUDIO'),
    ('Aula 101',  'CLASE'),
    ('Aula 102',  'CLASE'),
    ('Aula 201',  'CLASE');

-- Una reserva de ejemplo: la alumna, Estudio 1, mañana de 10:00 a 11:00.
INSERT INTO reserva (usuario_id, aula_id, inicio, fin) VALUES
    (1, 1, (current_date + 1) + time '10:00', (current_date + 1) + time '11:00');

-- Un bloqueo recurrente: el Aula 101 tiene clase los lunes y miércoles
-- de 9:00 a 13:00 durante el segundo trimestre.
INSERT INTO bloqueo (aula_id, creado_por, tipo, motivo, fecha_desde, fecha_hasta, hora_inicio, hora_fin, dias_semana) VALUES
    (6, 3, 'CLASE', 'Clase de piano', '2027-01-08', '2027-03-26', '09:00', '13:00', '1,3');