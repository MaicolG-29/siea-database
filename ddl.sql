-- Relación "facultad"
CREATE TABLE facultad (
	id_facultad SMALLSERIAL PRIMARY KEY,
	nombre VARCHAR(127) NOT NULL
);

-- Relación "departamento"
CREATE TABLE departamento (
	id_departamento SMALLSERIAL PRIMARY KEY,
	nombre VARCHAR(127) NOT NULL,
	id_facultad SMALLINT NOT NULL,
	CONSTRAINT fk_facultad FOREIGN KEY (id_facultad) REFERENCES facultad (id_facultad)
);

-- Creación de tipo enumerado nivel para el atributo programa.nivel_academico
CREATE TYPE nivel AS ENUM ('Pregrado', 'Maestría', 'Doctorado', 'Especialización', 'Especialización Médica');
-- Relación "programa"
CREATE TABLE programa (
	id_programa SMALLSERIAL PRIMARY KEY,
	nombre VARCHAR(127) NOT NULL,
	nivel_academico nivel NOT NULL,
	duracion SMALLINT NOT NULL,
	id_departamento SMALLINT NOT NULL,
	CONSTRAINT fk_departamento FOREIGN KEY (id_departamento) REFERENCES departamento (id_departamento),
	total_creditos SMALLINT NOT NULL DEFAULT 0
);

-- Relación "plan_estudio"
CREATE TABLE plan_estudio (
	id_plan_estudio SMALLSERIAL PRIMARY KEY,
	nombre VARCHAR(120) NOT NULL,
	vigencia_inicio DATE NOT NULL,
	vigencia_fin DATE,
	id_programa SMALLINT NOT NULL,
	CONSTRAINT fk_programa FOREIGN KEY (id_programa) REFERENCES programa (id_programa)
);

-- Relación "asignatura"
CREATE TABLE asignatura (
	id_asignatura SERIAL PRIMARY KEY,
	nombre VARCHAR(120) NOT NULL,
	creditos SMALLINT NOT NULL,
	descripcion VARCHAR(511) DEFAULT ''
);

ALTER TABLE asignatura ADD CONSTRAINT nombre_unico UNIQUE (nombre);

-- Creación de tipo enumerado tipo para el atributo asignatura_plan_estudio.tipologia
-- B-Fundamentación C-Disciplinar L-Libre elección P-requisitos(Matemáticas básicas, Lectoescritura e Inglés) M-Multiple
-- O-Asignaturas Obligatorias posgrado T-Asignaturas elegibles posgrado
CREATE TYPE tipo AS ENUM ('B', 'C', 'L', 'P', 'M', 'O', 'T');

-- Relación "asignatura_plan_estudio"
CREATE TABLE asignatura_plan_estudio (
	tipologia tipo NOT NULL,
	id_plan_estudio SMALLINT NOT NULL,
	CONSTRAINT fk_plan_estudio FOREIGN KEY (id_plan_estudio) REFERENCES plan_estudio (id_plan_estudio),
	id_asignatura INT NOT NULL,
	CONSTRAINT fk_asignatura FOREIGN KEY (id_asignatura) REFERENCES asignatura (id_asignatura),
	CONSTRAINT pk_asignatura_plan_estudio PRIMARY KEY (id_plan_estudio, id_asignatura),
	semestre_recomendado INT NOT NULL
);

-- Relación "requisito"
CREATE TABLE requisito (
	id_requisito INT NOT NULL,
	CONSTRAINT fk_requisito FOREIGN KEY (id_requisito) REFERENCES asignatura (id_asignatura),
	id_asignatura INT NOT NULL,
	CONSTRAINT fk_asignatura FOREIGN KEY (id_asignatura) REFERENCES asignatura (id_asignatura),
	CONSTRAINT pk_requisito PRIMARY KEY (id_requisito, id_asignatura)
);

ALTER TABLE requisito
ADD CONSTRAINT requisito_valido CHECK (id_requisito != id_asignatura);

--Creación de tipo enumerado identificacion para el atributo usuario.tipo_identificacion
--TI (Tarjeta de Identidad) , CC (Cédula de Ciudadanía), TE (Tarjeta de Extranjería), PA (Pasaporte),
--PPT (Permiso de Protección Temporal) o PEP (Permiso Especial de Permanencia).
CREATE TYPE identificacion AS ENUM ('TI', 'CC', 'TE', 'PA', 'PPT', 'PEP');

-- Relación "usuario"
CREATE TABLE usuario (
	id_usuario SERIAL PRIMARY KEY,
	nombre_usuario VARCHAR(50) UNIQUE NOT NULL,
	contrasena VARCHAR(31) NOT NULL,
	correo_institucional VARCHAR(320) UNIQUE NOT NULL,
	tipo_identificacion identificacion NOT NULL,
	numero_identificacion VARCHAR(10) UNIQUE NOT NULL,
	nombres VARCHAR(75) NOT NULL,
	apellidos VARCHAR(75) NOT NULL,
	telefono VARCHAR(10) NOT NULL
);

-- Relación "cita_inscripcion"
CREATE TABLE cita_inscripcion (
	id_cita_inscripcion SERIAL PRIMARY KEY,
	fecha TIMESTAMP NOT NULL
);

-- Relación "espacio_fisico"
CREATE TABLE espacio_fisico (
	id_espacio_fisico SERIAL PRIMARY KEY,
	edificio VARCHAR(31) NOT NULL,
	salon VARCHAR(15) NOT NULL,
	capacidad SMALLINT NOT NULL
);

-- Creación tipo enumerado dia_habil que define los días hábiles de la semana
CREATE TYPE dia_habil AS ENUM ('Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado');

-- Relación "profesor"
CREATE TABLE profesor (
	id_usuario INT NOT NULL,
	CONSTRAINT pk_profesor PRIMARY KEY (id_usuario),
	CONSTRAINT fk_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario),
	horario_atencion_dia dia_habil NOT NULL,
	horario_atencion_hora_inicio TIME NOT NULL,
	horario_atencion_hora_fin TIME NOT NULL,
	id_espacio_fisico INT NOT NULL,
	CONSTRAINT fk_espacio_fisico FOREIGN KEY (id_espacio_fisico) REFERENCES espacio_fisico (id_espacio_fisico)
);
ALTER TABLE profesor
ADD CONSTRAINT horario_valido CHECK (horario_atencion_hora_inicio < horario_atencion_hora_fin);

-- Relación "estudiante"
CREATE TABLE estudiante (
	id_usuario INT NOT NULL,
	CONSTRAINT pk_estudiante PRIMARY KEY (id_usuario),
	CONSTRAINT fk_usuario FOREIGN KEY (id_usuario) REFERENCES usuario (id_usuario),
	id_cita_inscripcion INT,
	CONSTRAINT fk_cita_inscripcion FOREIGN KEY (id_cita_inscripcion) REFERENCES cita_inscripcion (id_cita_inscripcion),
	tutor INT NOT NULL,
	CONSTRAINT fk_tutor FOREIGN KEY (tutor) REFERENCES profesor (id_usuario),
	id_programa SMALLINT NOT NULL,
	CONSTRAINT fk_programa FOREIGN KEY (id_programa) REFERENCES programa (id_programa)
);


-- Relación "historia_academica"

CREATE TABLE historia_academica (
	id_historia_academica SERIAL UNIQUE NOT NULL,
	id_usuario INT UNIQUE NOT NULL,
	CONSTRAINT pk_historia_academica PRIMARY KEY (id_historia_academica, id_usuario),
	CONSTRAINT fk_estudiante FOREIGN KEY (id_usuario) REFERENCES estudiante (id_usuario),
	pa SMALLINT NOT NULL DEFAULT 0,
	papa SMALLINT NOT NULL DEFAULT 0,
	creditos_restantes SMALLINT,
	creditos_vistos SMALLINT DEFAULT 0,
	creditos_perdidos SMALLINT DEFAULT 0
);

-- Relación "historia_asignatura"

CREATE TABLE historia_asignatura (
	id_historia_academica INT NOT NULL,
	id_usuario INT NOT NULL,
	CONSTRAINT fk_historia_academica FOREIGN KEY (id_historia_academica, id_usuario) REFERENCES historia_academica (id_historia_academica, id_usuario),
	id_asignatura INT NOT NULL,
	CONSTRAINT fk_asignatura FOREIGN KEY (id_asignatura) REFERENCES asignatura (id_asignatura),
	CONSTRAINT pk_historia_asignatura PRIMARY KEY (id_historia_academica, id_usuario, id_asignatura),
	nota NUMERIC(2,1) NOT NULL,
	periodo VARCHAR(6) NOT NULL,
	CONSTRAINT periodo_valido CHECK (periodo ~ '^[0-9]{4}-[12]{1}$')
);

ALTER TABLE historia_asignatura
ADD CONSTRAINT nota_valida CHECK (nota BETWEEN 0.0 AND 5.0);


-- Relación "grupo_asignatura"

CREATE TABLE grupo_asignatura (
	id_grupo_asignatura SERIAL UNIQUE NOT NULL,
	id_asignatura INT NOT NULL,
	CONSTRAINT fk_asignatura FOREIGN KEY (id_asignatura) REFERENCES asignatura (id_asignatura),
	CONSTRAINT pk_grupo_asignatura PRIMARY KEY (id_grupo_asignatura, id_asignatura),
	cupos_totales SMALLINT NOT NULL DEFAULT 50,
	inscritos SMALLINT NOT NULL DEFAULT 0,
	cupos_restantes SMALLINT NOT NULL DEFAULT 0,
	id_usuario INT NOT NULL,
	CONSTRAINT fk_profesor FOREIGN KEY (id_usuario) REFERENCES profesor (id_usuario)
);

ALTER TABLE grupo_asignatura
ADD CONSTRAINT cupos_positivos CHECK (inscritos <= cupos_totales);

-- Relación "horario_grupo_asignatura"

CREATE TABLE horario_grupo_asignatura(
	id_grupo_asignatura INT NOT NULL,
	id_asignatura INT NOT NULL,
	CONSTRAINT fk_grupo_asignatura FOREIGN KEY (id_grupo_asignatura, id_asignatura) REFERENCES grupo_asignatura (id_grupo_asignatura, id_asignatura),
	dia dia_habil NOT NULL,
	CONSTRAINT pk_horario_grupo_asignatura PRIMARY KEY (id_grupo_asignatura, id_asignatura, dia),
	hora_inicio TIME NOT NULL,
	hora_fin TIME NOT NULL,
	id_espacio_fisico INT NOT NULL,
	CONSTRAINT fk_espacio_fisico FOREIGN KEY (id_espacio_fisico) REFERENCES espacio_fisico (id_espacio_fisico)
);

ALTER TABLE horario_grupo_asignatura
ADD CONSTRAINT horario_valido CHECK (hora_inicio < hora_fin);

-- Relación "inscripcion_grupo_asignatura"

CREATE TABLE inscripcion_grupo_asignatura (
	id_usuario INT NOT NULL,
	CONSTRAINT fk_estudiante FOREIGN KEY (id_usuario) REFERENCES estudiante (id_usuario),
	id_grupo_asignatura INT NOT NULL,
	id_asignatura INT NOT NULL,
	CONSTRAINT fk_grupo_asignatura FOREIGN KEY (id_grupo_asignatura, id_asignatura) REFERENCES grupo_asignatura (id_grupo_asignatura, id_asignatura),
	CONSTRAINT pk_inscripcion_grupo_asignatura PRIMARY KEY (id_usuario, id_grupo_asignatura, id_asignatura),
	fecha_inscripcion TIMESTAMP NOT NULL
);

-- Relación "criterio_calificacion"

CREATE TABLE criterio_calificacion (
	id_criterio_calificacion SERIAL UNIQUE NOT NULL,
	id_usuario INT NOT NULL,
	CONSTRAINT fk_profesor FOREIGN KEY (id_usuario) REFERENCES profesor (id_usuario),
	CONSTRAINT pk_criterio_calificacion PRIMARY KEY (id_criterio_calificacion, id_usuario),
	porcentaje NUMERIC(4,2) NOT NULL,
	descripcion VARCHAR(31) NOT NULL,
	id_grupo_asignatura INT NOT NULL,
	id_asignatura INT NOT NULL,
	CONSTRAINT fk_grupo_asignatura FOREIGN KEY (id_grupo_asignatura, id_asignatura) REFERENCES grupo_asignatura (id_grupo_asignatura, id_asignatura)
);

-- Relación "profesor_califica_estudiante"

CREATE TABLE profesor_califica_estudiante (
	id_estudiante INT NOT NULL,
	CONSTRAINT fk_estudiante FOREIGN KEY (id_estudiante) REFERENCES estudiante (id_usuario),
	id_profesor INT NOT NULL,
	id_criterio_calificacion INT NOT NULL,
	CONSTRAINT fk_criterio_calificacion FOREIGN KEY (id_criterio_calificacion, id_profesor) REFERENCES criterio_calificacion (id_criterio_calificacion, id_usuario),
	CONSTRAINT pk_profesor_califica_estudiante PRIMARY KEY (id_estudiante, id_profesor, id_criterio_calificacion),
	nota NUMERIC(4,2) NOT NULL
);

ALTER TABLE profesor_califica_estudiante
ADD CONSTRAINT nota_valida CHECK (nota BETWEEN 0.0 AND 5.0);

-- Relación "estudiante_valora_profesor"

CREATE TABLE estudiante_valora_profesor (
	id_estudiante INT NOT NULL,
	CONSTRAINT fk_estudiante FOREIGN KEY (id_estudiante) REFERENCES estudiante (id_usuario),
	id_profesor INT NOT NULL,
	CONSTRAINT fk_profesor FOREIGN KEY (id_profesor) REFERENCES profesor (id_usuario),
	CONSTRAINT pk_estudiante_valora_profesor PRIMARY KEY (id_estudiante, id_profesor),
	calificacion NUMERIC(4,2) NOT NULL
);

ALTER TABLE estudiante_valora_profesor
ADD CONSTRAINT nota_valida CHECK (calificacion BETWEEN 0.0 AND 5.0);