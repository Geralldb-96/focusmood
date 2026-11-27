-- Datos ficticios para demostraciones locales de FocusMood.
-- Este script elimina y reconstruye UNICAMENTE las tres cuentas listadas abajo.
-- No debe ejecutarse contra una base de datos que use esos correos para datos reales.

BEGIN;

SET LOCAL TIME ZONE 'America/Bogota';

CREATE EXTENSION IF NOT EXISTS pgcrypto;

DELETE FROM usuario
WHERE correo IN (
    'ana.demo@focusmood.local',
    'carlos.demo@focusmood.local',
    'luisa.demo@focusmood.local'
);

INSERT INTO usuario (nombre, correo, contrasena_hash, fecha_registro, activo, version)
VALUES
    ('Ana Torres', 'ana.demo@focusmood.local', crypt('Demo1234', gen_salt('bf', 10)), CURRENT_TIMESTAMP - INTERVAL '45 days', TRUE, 0),
    ('Carlos Mendoza', 'carlos.demo@focusmood.local', crypt('Demo1234', gen_salt('bf', 10)), CURRENT_TIMESTAMP - INTERVAL '40 days', TRUE, 0),
    ('Luisa Ramirez', 'luisa.demo@focusmood.local', crypt('Demo1234', gen_salt('bf', 10)), CURRENT_TIMESTAMP - INTERVAL '35 days', TRUE, 0);

INSERT INTO perfil (id_usuario, carrera, semestre, preferencias, foto_perfil, version)
SELECT id_usuario,
       CASE correo
           WHEN 'ana.demo@focusmood.local' THEN 'Ingenieria de Sistemas'
           WHEN 'carlos.demo@focusmood.local' THEN 'Administracion de Empresas'
           ELSE 'Psicologia'
       END,
       CASE correo
           WHEN 'ana.demo@focusmood.local' THEN 6
           WHEN 'carlos.demo@focusmood.local' THEN 4
           ELSE 7
       END,
       CASE correo
           WHEN 'ana.demo@focusmood.local' THEN 'Pomodoro, estudio matutino y pausas activas'
           WHEN 'carlos.demo@focusmood.local' THEN 'Bloques cortos, listas de tareas y respiracion'
           ELSE 'Lectura profunda, descanso visual y meditacion'
       END,
       NULL,
       0
FROM usuario
WHERE correo IN (
    'ana.demo@focusmood.local',
    'carlos.demo@focusmood.local',
    'luisa.demo@focusmood.local'
);

WITH demo_users AS (
    SELECT id_usuario,
           CASE correo
               WHEN 'ana.demo@focusmood.local' THEN 0
               WHEN 'carlos.demo@focusmood.local' THEN 1
               ELSE 2
           END AS profile_index
    FROM usuario
    WHERE correo IN (
        'ana.demo@focusmood.local',
        'carlos.demo@focusmood.local',
        'luisa.demo@focusmood.local'
    )
)
INSERT INTO registro_diario (
    id_usuario, fecha, fecha_hora, estado_animo,
    nivel_energia, nivel_concentracion, observacion, version
)
SELECT u.id_usuario,
       CURRENT_DATE - d.day_offset,
       (CURRENT_DATE - d.day_offset)::timestamp + TIME '18:00' + (u.profile_index * INTERVAL '17 minutes'),
       (ARRAY['CALMADO', 'MOTIVADO', 'FELIZ', 'NEUTRAL', 'CANSADO', 'ANSIOSO', 'CALMADO', 'MOTIVADO'])[
           1 + MOD(d.day_offset + (u.profile_index * 2), 8)
       ],
       1 + MOD(23 - d.day_offset + u.profile_index, 5),
       1 + MOD(21 - d.day_offset + (u.profile_index * 2), 5),
       CASE MOD(d.day_offset + u.profile_index, 4)
           WHEN 0 THEN 'Avance constante en las actividades del dia.'
           WHEN 1 THEN 'Jornada exigente; una pausa breve ayudo a recuperar el enfoque.'
           WHEN 2 THEN 'Buena organizacion y energia para estudiar.'
           ELSE 'Dia tranquilo con tiempo para cuidar el bienestar.'
       END,
       0
FROM demo_users u
CROSS JOIN generate_series(0, 19) AS d(day_offset);

WITH demo_users AS (
    SELECT id_usuario, correo
    FROM usuario
    WHERE correo IN (
        'ana.demo@focusmood.local',
        'carlos.demo@focusmood.local',
        'luisa.demo@focusmood.local'
    )
), habit_templates AS (
    SELECT * FROM (VALUES
        (1, 'Planear el dia', 'Definir tres prioridades antes de comenzar.', 'DAILY', 'MORNING'),
        (2, 'Pausa consciente', 'Realizar una pausa de respiracion y movilidad.', 'DAILY', 'AFTERNOON')
    ) AS h(template_id, nombre, descripcion, frecuencia, horario)
)
INSERT INTO habito (
    id_usuario, nombre, descripcion, frecuencia, horario, fecha_inicio, activo, version
)
SELECT u.id_usuario,
       h.nombre,
       h.descripcion,
       h.frecuencia,
       h.horario,
       CURRENT_DATE - 19,
       TRUE,
       0
FROM demo_users u
CROSS JOIN habit_templates h;

INSERT INTO cumplimiento_habito (id_habito, fecha, cumplido, observacion)
SELECT h.id_habito,
       CURRENT_DATE - d.day_offset,
       MOD(d.day_offset + h.id_habito, 5) <> 0,
       CASE
           WHEN MOD(d.day_offset + h.id_habito, 5) <> 0 THEN 'Cumplimiento registrado en la demostracion.'
           ELSE 'No se completo por carga academica.'
       END
FROM habito h
JOIN usuario u ON u.id_usuario = h.id_usuario
CROSS JOIN generate_series(0, 19) AS d(day_offset)
WHERE u.correo IN (
    'ana.demo@focusmood.local',
    'carlos.demo@focusmood.local',
    'luisa.demo@focusmood.local'
);

WITH demo_users AS (
    SELECT id_usuario,
           CASE correo
               WHEN 'ana.demo@focusmood.local' THEN 0
               WHEN 'carlos.demo@focusmood.local' THEN 1
               ELSE 2
           END AS profile_index
    FROM usuario
    WHERE correo IN (
        'ana.demo@focusmood.local',
        'carlos.demo@focusmood.local',
        'luisa.demo@focusmood.local'
    )
)
INSERT INTO sesion_estudio (
    id_usuario, fecha_inicio, fecha_fin, actividad, duracion_minutos, estado
)
SELECT u.id_usuario,
       (CURRENT_DATE - d.day_offset)::timestamp + TIME '15:00' + (u.profile_index * INTERVAL '20 minutes'),
       (CURRENT_DATE - d.day_offset)::timestamp + TIME '15:00'
           + (u.profile_index * INTERVAL '20 minutes')
           + ((25 + (MOD(d.day_offset, 2) * 25)) * INTERVAL '1 minute'),
       CASE MOD(d.day_offset + u.profile_index, 4)
           WHEN 0 THEN 'Preparacion de examen'
           WHEN 1 THEN 'Lectura y resumen'
           WHEN 2 THEN 'Desarrollo de proyecto'
           ELSE 'Resolucion de ejercicios'
       END,
       25 + (MOD(d.day_offset, 2) * 25),
       CASE WHEN MOD(d.day_offset + u.profile_index, 7) = 0 THEN 'INTERRUPTED' ELSE 'COMPLETED' END
FROM demo_users u
CROSS JOIN generate_series(0, 19) AS d(day_offset);

INSERT INTO ciclo_pomodoro (
    id_sesion, duracion_concentracion, duracion_descanso, ciclos_completados, estado
)
SELECT s.id_sesion,
       25,
       5,
       CASE WHEN s.estado = 'COMPLETED' THEN GREATEST(1, s.duracion_minutos / 25) ELSE 0 END,
       s.estado
FROM sesion_estudio s
JOIN usuario u ON u.id_usuario = s.id_usuario
WHERE u.correo IN (
    'ana.demo@focusmood.local',
    'carlos.demo@focusmood.local',
    'luisa.demo@focusmood.local'
);

WITH demo_logs AS (
    SELECT r.id_registro,
           r.id_usuario,
           r.fecha,
           ROW_NUMBER() OVER (PARTITION BY r.id_usuario ORDER BY r.fecha) - 1 AS day_index
    FROM registro_diario r
    JOIN usuario u ON u.id_usuario = r.id_usuario
    WHERE u.correo IN (
        'ana.demo@focusmood.local',
        'carlos.demo@focusmood.local',
        'luisa.demo@focusmood.local'
    )
)
INSERT INTO solicitud_recomendacion (
    id_registro, fecha_hora, tiempo_disponible, actividad_academica
)
SELECT id_registro,
       fecha::timestamp + TIME '18:05',
       CASE MOD(day_index, 3) WHEN 0 THEN 15 WHEN 1 THEN 25 ELSE 45 END,
       CASE MOD(day_index, 4)
           WHEN 0 THEN 'Examen'
           WHEN 1 THEN 'Tarea'
           WHEN 2 THEN 'Clase'
           ELSE 'Proyecto'
       END
FROM demo_logs;

INSERT INTO recomendacion (
    id_solicitud, titulo, tecnica, duracion_minutos, contenido,
    categoria, fecha_generacion, modelo_ia
)
SELECT sr.id_solicitud,
       CASE MOD(sr.id_solicitud, 3)
           WHEN 0 THEN 'Enfoque por bloques'
           WHEN 1 THEN 'Respira, prioriza y comienza'
           ELSE 'Repaso activo breve'
       END,
       CASE MOD(sr.id_solicitud, 3)
           WHEN 0 THEN 'Pomodoro'
           WHEN 1 THEN 'Respiracion cuadrada'
           ELSE 'Recuperacion activa'
       END,
       LEAST(sr.tiempo_disponible, 25),
       CASE MOD(sr.id_solicitud, 3)
           WHEN 0 THEN 'Elige una sola tarea, elimina distracciones y completa un bloque de enfoque.'
           WHEN 1 THEN 'Realiza cuatro ciclos de respiracion y empieza por la actividad mas pequena.'
           ELSE 'Cierra los apuntes, recuerda las ideas principales y verifica lo que falte.'
       END,
       CASE WHEN MOD(sr.id_solicitud, 2) = 0 THEN 'STUDY_TECHNIQUE' ELSE 'WELLNESS_ACTIVITY' END,
       sr.fecha_hora + INTERVAL '2 seconds',
       'demo-seed'
FROM solicitud_recomendacion sr
JOIN registro_diario rd ON rd.id_registro = sr.id_registro
JOIN usuario u ON u.id_usuario = rd.id_usuario
WHERE u.correo IN (
    'ana.demo@focusmood.local',
    'carlos.demo@focusmood.local',
    'luisa.demo@focusmood.local'
);

INSERT INTO calificacion (
    id_recomendacion, puntuacion, comentario, fecha_calificacion
)
SELECT rec.id_recomendacion,
       3 + MOD(rec.id_recomendacion, 3),
       CASE MOD(rec.id_recomendacion, 3)
           WHEN 0 THEN 'La recomendacion fue clara y facil de aplicar.'
           WHEN 1 THEN 'Ayudo a recuperar la concentracion.'
           ELSE 'Fue util para organizar la sesion de estudio.'
       END,
       rec.fecha_generacion + INTERVAL '30 minutes'
FROM recomendacion rec
JOIN solicitud_recomendacion sr ON sr.id_solicitud = rec.id_solicitud
JOIN registro_diario rd ON rd.id_registro = sr.id_registro
JOIN usuario u ON u.id_usuario = rd.id_usuario
WHERE u.correo IN (
    'ana.demo@focusmood.local',
    'carlos.demo@focusmood.local',
    'luisa.demo@focusmood.local'
);

WITH demo_users AS (
    SELECT id_usuario,
           CASE correo
               WHEN 'ana.demo@focusmood.local' THEN 0
               WHEN 'carlos.demo@focusmood.local' THEN 1
               ELSE 2
           END AS profile_index
    FROM usuario
    WHERE correo IN (
        'ana.demo@focusmood.local',
        'carlos.demo@focusmood.local',
        'luisa.demo@focusmood.local'
    )
), active_activities AS (
    SELECT id_actividad, ROW_NUMBER() OVER (ORDER BY id_actividad) - 1 AS activity_index
    FROM actividad_bienestar
    WHERE activa = TRUE
), activity_count AS (
    SELECT COUNT(*) AS total FROM active_activities
)
INSERT INTO registro_bienestar (
    id_usuario, id_actividad, fecha_realizacion, completada, observacion
)
SELECT u.id_usuario,
       a.id_actividad,
       (CURRENT_DATE - d.day_offset)::timestamp + TIME '19:00',
       MOD(d.day_offset + u.profile_index, 6) <> 0,
       CASE
           WHEN MOD(d.day_offset + u.profile_index, 6) <> 0 THEN 'Actividad de bienestar completada.'
           ELSE 'Actividad iniciada pero no terminada.'
       END
FROM demo_users u
CROSS JOIN generate_series(0, 19) AS d(day_offset)
CROSS JOIN activity_count c
JOIN active_activities a
  ON a.activity_index = MOD(d.day_offset + u.profile_index, c.total);

INSERT INTO recordatorio (
    id_usuario, id_habito, titulo, tipo, fecha_hora, frecuencia, activo, version
)
SELECT u.id_usuario,
       h.id_habito,
       'Recordatorio: ' || h.nombre,
       'HABIT',
       CURRENT_DATE::timestamp
           + CASE h.horario WHEN 'MORNING' THEN TIME '07:30' ELSE TIME '16:00' END,
       'DAILY',
       TRUE,
       0
FROM usuario u
JOIN habito h ON h.id_usuario = u.id_usuario
WHERE u.correo IN (
    'ana.demo@focusmood.local',
    'carlos.demo@focusmood.local',
    'luisa.demo@focusmood.local'
);

COMMIT;
