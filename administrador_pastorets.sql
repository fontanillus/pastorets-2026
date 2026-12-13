USE pastorets_2026;

-- Comprobar el usuario administrador y su rol activo.

SELECT
    CURRENT_USER() AS usuario,
    CURRENT_ROLE() AS rol_activo;

 -- Verificar los permisos de modificación del administrador.
-- Prueba sin alterar el contenido de la tabla.

UPDATE participantes
SET nombre = nombre
WHERE id_participante = 1;   

-- Resultado obtenido: ejecución correcta.
-- Se confirma que el administrador tiene permisos de modificación.
-- Prueba de seguridad superada.