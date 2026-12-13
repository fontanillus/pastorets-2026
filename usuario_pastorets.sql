use pastorets_2026;

-- Comprobar el usuario conectado y su rol activo.

SELECT
    CURRENT_USER() AS usuario,
    CURRENT_ROLE() AS rol_activo;

-- Verificar que el usuario puede consultar datos.

SELECT
    p.id_participante,
    p.nombre,
    p.apellido_1
FROM participantes AS p
ORDER BY p.id_participante;    

-- Verificar que el usuario no puede modificar datos.
-- Prueba sin alterar el contenido de la tabla.
-- Resultado obtenido: ERROR 1142.
-- MySQL deniega la modificación de datos.
-- Prueba de seguridad superada.
-- Ejecutar únicamente de forma individual.

-- UPDATE participantes
-- SET nombre = nombre
-- WHERE id_participante = 1;

-- Resultado obtenido: Error 1142.
-- UPDATE command denied.
-- Se confirma que el usuario no tiene permisos de modificación.