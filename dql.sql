--	Promedio de notas de un estudiante por periodo:
--	Calcular el promedio de calificaciones de un estudiante específico durante un periodo académico.

SELECT u.nombres || ' ' || u.apellidos AS nombre_estudiante, haa.periodo, AVG(haa.nota) AS promedio_calificacion
FROM usuario u 
JOIN estudiante e ON u.id_usuario = e.id_usuario
JOIN historia_academica ha ON e.id_usuario = ha.id_usuario
JOIN historia_asignatura haa ON ha.id_usuario = haa.id_usuario
WHERE haa.periodo = '2015-1'
GROUP BY (nombre_estudiante, haa.periodo);

-- 	Historial académico de un estudiante: Listar las asignaturas cursadas por un estudiante,
--	junto con sus notas y el periodo correspondiente.

SELECT u.nombres, u.apellidos, a.nombre, haa.nota, haa.periodo
FROM usuario u
JOIN estudiante e ON u.id_usuario = e.id_usuario
JOIN historia_academica ha ON e.id_usuario = ha.id_usuario
JOIN historia_asignatura haa ON ha.id_usuario = haa.id_usuario
JOIN asignatura a ON haa.id_asignatura = a.id_asignatura
ORDER BY nombres;

-- 	Profesores mejor calificados: Identificar los profesores con 
--	las mejores calificaciones según la tabla Estudiante_valora_profesor.

SELECT u.nombres || ' ' || u.apellidos AS nombre_profesor, ROUND(AVG(evp.calificacion), 2) AS calificacion
FROM usuario u 
JOIN profesor p ON u.id_usuario = p.id_usuario
JOIN estudiante_valora_profesor evp ON p.id_usuario = evp.id_profesor
GROUP BY (nombre_profesor) 
ORDER BY calificacion DESC;

-- 	Asignaturas con mayor demanda: 
--	Identificar las asignaturas con más estudiantes inscritos en los grupos.

SELECT a.nombre, COUNT(*) AS inscritos
FROM asignatura a
JOIN grupo_asignatura ga ON a.id_asignatura = ga.id_asignatura
JOIN inscripcion_grupo_asignatura iga ON ga.id_grupo_asignatura = iga.id_grupo_asignatura AND ga.id_asignatura = iga.id_asignatura
GROUP BY a.nombre ORDER BY inscritos DESC;

-- 	Análisis de programas con mayor demanda: 
-- 	Listar los programas académicos con más estudiantes inscritos.

SELECT p.nombre, COUNT(*) AS total_inscritos
FROM programa p
JOIN estudiante e USING(id_programa)
GROUP BY p.nombre ORDER BY total_inscritos DESC;

-- Criterios de calificación más utilizados por profesores: 
-- Analizar qué criterios son más comunes y los porcentajes asignados por los profesores.

SELECT descripcion, porcentaje, DENSE_RANK() OVER (ORDER BY descripcion) AS puesto
FROM criterio_calificacion ORDER BY puesto, porcentaje DESC;

-- Planes antiguos de un programa:
-- Listar los planes de estudio que ya no estén activos para un programa
SELECT p.nombre, pe.nombre, pe.vigencia_fin
FROM programa p
JOIN plan_estudio pe USING(id_programa)
WHERE pe.vigencia_fin < NOW() AND p.nombre = 'Enfermería';

-- Listar los profesores que no son tutores ordenados por su calificación

SELECT u.nombres || ' ' || u.apellidos AS nombre_profesor, ROUND(AVG(evp.calificacion), 2) AS promedio_valoracion
FROM usuario u 
JOIN profesor p ON u.id_usuario = p.id_usuario
LEFT JOIN estudiante e ON p.id_usuario = e.tutor
JOIN estudiante_valora_profesor evp ON p.id_usuario = evp.id_profesor
WHERE e.tutor IS NULL GROUP BY nombre_profesor
ORDER BY promedio_valoracion DESC;

-- Organizar los profesores por cantidad de estudiantes asignados para tutoría y por su promedio de valoración
WITH cte_valoracion AS (
	SELECT p.id_usuario, ROUND(AVG(evp.calificacion), 2) AS promedio
	FROM profesor p
	JOIN estudiante e ON p.id_usuario = e.tutor
	JOIN estudiante_valora_profesor evp ON p.id_usuario = evp.id_profesor
	GROUP BY p.id_usuario
)
SELECT u.nombres || ' ' || u.apellidos AS nombre_profesor, COUNT(*) AS estudiantes_asignados, v.promedio
FROM usuario u
JOIN profesor p ON u.id_usuario = p.id_usuario
JOIN estudiante e ON p.id_usuario = e.tutor
JOIN cte_valoracion v ON p.id_usuario = v.id_usuario
GROUP BY (nombre_profesor, v.promedio) 
ORDER BY estudiantes_asignados DESC, v.promedio DESC;

-- Seleccionar qué asignaturas tiene inscritas un estudiante

SELECT u.nombres || ' ' || u.apellidos AS nombre_estudiante, a.nombre
FROM usuario u 
JOIN estudiante e USING(id_usuario)
JOIN inscripcion_grupo_asignatura USING(id_usuario)
JOIN asignatura a USING(id_asignatura)
ORDER BY nombre_estudiante;


-- Obtener qué días, en qué horario y en qué edificio se ve una asignatura
WITH cte_nombre_edificio AS (
	SELECT DISTINCT ON (hga.id_grupo_asignatura, hga.id_asignatura) hga.id_grupo_asignatura, hga.id_asignatura, ef.edificio AS nombre
	FROM horario_grupo_asignatura hga
	JOIN espacio_fisico ef ON hga.id_espacio_fisico = ef.id_espacio_fisico
),
cte_horarios_asignatura AS (
	SELECT ga.id_asignatura,ne.id_grupo_asignatura, hga.dia, hga.hora_inicio, hga.hora_fin, ne.nombre
	FROM grupo_asignatura ga
	JOIN horario_grupo_asignatura hga ON ga.id_grupo_asignatura = hga.id_grupo_asignatura AND ga.id_asignatura = hga.id_asignatura
	JOIN cte_nombre_edificio AS ne ON hga.id_grupo_asignatura = ne.id_grupo_asignatura AND hga.id_asignatura = ne.id_asignatura
)
SELECT a.nombre, ha.dia, ha.hora_inicio, ha.hora_fin, ha.nombre
FROM asignatura a 
JOIN cte_horarios_asignatura ha ON a.id_asignatura = ha.id_asignatura
ORDER BY a.nombre;

-- Revisar qué oficinas están por encima de la capacidad de ocupacion y qué profesores se encuentran asignados
WITH cte_ocupacion_oficina AS(
	SELECT ef.edificio, ef.salon, ef.id_espacio_fisico, ef.capacidad, COUNT(*) AS ocupacion
	FROM espacio_fisico ef 
	JOIN profesor p USING(id_espacio_fisico) 
	GROUP BY (ef.edificio, ef.salon, ef.id_espacio_fisico) ORDER BY ocupacion DESC
)
SELECT u.nombres, u.apellidos, oo.edificio,  oo.salon
FROM usuario u
JOIN profesor p ON u.id_usuario = p.id_usuario
JOIN cte_ocupacion_oficina oo ON p.id_espacio_fisico = oo.id_espacio_fisico
WHERE oo.ocupacion > oo.capacidad
ORDER BY oo.ocupacion DESC,oo.edificio, oo.salon, u.apellidos;

-- Cantidad de estudiantes por programa académico
SELECT p.nombre AS programa, COUNT(e.id_usuario) AS total_estudiantes
FROM programa p
JOIN estudiante e ON p.id_programa = e.id_programa
GROUP BY p.nombre
ORDER BY total_estudiantes DESC;

-- La asignatura con mas estudiantes inscritos por programa académico
WITH AsignaturasPorPrograma AS (
    SELECT 
        p.nombre AS programa,
        a.nombre AS asignatura, 
        COUNT(haa.id_usuario) AS total_inscritos,
        ROW_NUMBER() OVER (PARTITION BY p.id_programa ORDER BY COUNT(haa.id_usuario) DESC) AS ranking
    FROM programa p
    JOIN plan_estudio pe ON p.id_programa = pe.id_programa
    JOIN asignatura_plan_estudio ape ON pe.id_plan_estudio = ape.id_plan_estudio
    JOIN asignatura a ON ape.id_asignatura = a.id_asignatura
    JOIN historia_asignatura haa ON a.id_asignatura = haa.id_asignatura
    GROUP BY p.nombre, p.id_programa, a.nombre
)
SELECT programa, asignatura, total_inscritos
FROM AsignaturasPorPrograma
WHERE ranking = 1;
