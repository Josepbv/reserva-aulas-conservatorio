-- =====================================================================
-- Esquema de la base de datos: reserva de aulas de estudio
-- Se ejecuta automáticamente la primera vez que arranca el contenedor.
-- Corresponde al modelo relacional del apartado 3.2.3 de la memoria.
-- =====================================================================

-- Extensión necesaria para combinar "aula igual" y "periodo solapado"
-- en la misma restricción de exclusión (probada en la PoC, 3.1.2).
CREATE EXTENSION IF NOT EXISTS btree_gist;

-- Parámetros del centro (una sola fila).
CREATE TABLE configuracion_centro (
    id                     SERIAL PRIMARY KEY,
    hora_apertura          TIME    NOT NULL,
    hora_cierre            TIME    NOT NULL,
    duracion_franja_min    INTEGER NOT NULL DEFAULT 15,
    duracion_maxima_min    INTEGER NOT NULL DEFAULT 120,
    antelacion_maxima_dias INTEGER NOT NULL DEFAULT 7,
    CONSTRAINT ck_config_horario CHECK (hora_apertura < hora_cierre)
);

-- Usuarios: alumnado, profesorado y administración.
-- configuracion_id solo se rellena en los usuarios de administración.
CREATE TABLE usuario (
    id               SERIAL PRIMARY KEY,
    nombre           VARCHAR(100) NOT NULL,
    apellidos        VARCHAR(150) NOT NULL,
    email            VARCHAR(180) NOT NULL,
    contrasena_hash  VARCHAR(255) NOT NULL,
    rol              VARCHAR(20)  NOT NULL,
    activo           BOOLEAN      NOT NULL DEFAULT TRUE,
    configuracion_id INTEGER REFERENCES configuracion_centro (id),
    CONSTRAINT uq_usuario_email UNIQUE (email),
    CONSTRAINT ck_usuario_rol CHECK (rol IN ('ALUMNO', 'PROFESOR', 'ADMINISTRACION'))
);

-- Aulas: de estudio o de clase (estas se usan para estudiar cuando están libres).
CREATE TABLE aula (
    id     SERIAL PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    tipo   VARCHAR(20) NOT NULL,
    activa BOOLEAN     NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_aula_nombre UNIQUE (nombre),
    CONSTRAINT ck_aula_tipo CHECK (tipo IN ('ESTUDIO', 'CLASE'))
);

-- Reservas. La restricción de exclusión impide que dos reservas ACTIVAS
-- de la misma aula se solapen en el tiempo. Las canceladas no cuentan,
-- así que su franja vuelve a quedar libre.
-- El rango [inicio, fin) es semiabierto: una reserva puede empezar
-- justo cuando termina otra.
CREATE TABLE reserva (
    id         SERIAL PRIMARY KEY,
    usuario_id INTEGER     NOT NULL REFERENCES usuario (id),
    aula_id    INTEGER     NOT NULL REFERENCES aula (id),
    inicio     TIMESTAMPTZ NOT NULL,
    fin        TIMESTAMPTZ NOT NULL,
    estado     VARCHAR(20) NOT NULL DEFAULT 'ACTIVA',
    creada_en  TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT ck_reserva_fechas CHECK (inicio < fin),
    CONSTRAINT ck_reserva_estado CHECK (estado IN ('ACTIVA', 'CANCELADA_USUARIO', 'CANCELADA_CENTRO')),
    CONSTRAINT ex_reserva_sin_solapes EXCLUDE USING gist (
        aula_id WITH =,
        (tstzrange(inicio, fin)) WITH &&
    ) WHERE (estado = 'ACTIVA')
);

-- Bloqueos de aulas por clase, mantenimiento u otro motivo.
-- Puntual: fecha_desde = fecha_hasta y dias_semana vacío.
-- Recurrente: un rango de fechas y los días de la semana (1 = lunes ... 7 = domingo),
-- por ejemplo '1,3' para lunes y miércoles.
CREATE TABLE bloqueo (
    id          SERIAL PRIMARY KEY,
    aula_id     INTEGER     NOT NULL REFERENCES aula (id),
    creado_por  INTEGER     NOT NULL REFERENCES usuario (id),
    tipo        VARCHAR(20) NOT NULL,
    motivo      VARCHAR(255),
    fecha_desde DATE        NOT NULL,
    fecha_hasta DATE        NOT NULL,
    hora_inicio TIME        NOT NULL,
    hora_fin    TIME        NOT NULL,
    dias_semana VARCHAR(20),
    CONSTRAINT ck_bloqueo_tipo CHECK (tipo IN ('CLASE', 'MANTENIMIENTO', 'OTRO')),
    CONSTRAINT ck_bloqueo_fechas CHECK (fecha_desde <= fecha_hasta),
    CONSTRAINT ck_bloqueo_horas CHECK (hora_inicio < hora_fin)
);