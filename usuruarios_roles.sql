-- GESTIÓN DE USUARIOS Y ROLES
-- Proyecto Els Pastorets 2026
-- Autora: Yolanda Fontanillas

USE pastorets_2026;

-- Comprobar los privilegios del usuario actual.
SHOW GRANTS FOR CURRENT_USER();

-- ============================================
-- CREACIÓN DE ROLES
-- ============================================

CREATE ROLE 'rol_admin_pastorets'@'localhost';

CREATE ROLE 'rol_usuario_pastorets'@'localhost';

-- ============================================
-- ASIGNACIÓN DE PERMISOS A LOS ROLES
-- ============================================

-- Administrador: gestión integral de la base de datos.
-- Sus permisos se limitan al proyecto Pastorets, sin afectar a otras bases de datos del servidor.

GRANT ALL PRIVILEGES ON pastorets_2026.*
TO 'rol_admin_pastorets'@'localhost';

-- Usuario: consulta de participantes, ensayos, representaciones y repartos.
-- No puede insertar, modificar ni eliminar datos.

GRANT SELECT ON pastorets_2026.*
TO 'rol_usuario_pastorets'@'localhost';

-- Verificar los permisos asignados.

SHOW GRANTS FOR 'rol_admin_pastorets'@'localhost';

SHOW GRANTS FOR 'rol_usuario_pastorets'@'localhost';

-- ============================================
-- CREACIÓN DE USUARIOS
-- ============================================

CREATE USER 'admin_pastorets'@'localhost'
IDENTIFIED BY RANDOM PASSWORD;

CREATE USER 'usuario_pastorets'@'localhost'
IDENTIFIED BY RANDOM PASSWORD;

-- ============================================
-- ASIGNACIÓN DE ROLES A LOS USUARIOS
-- ============================================

GRANT 'rol_admin_pastorets'@'localhost'
TO 'admin_pastorets'@'localhost';

GRANT 'rol_usuario_pastorets'@'localhost'
TO 'usuario_pastorets'@'localhost';

-- Activar los roles por defecto al iniciar sesión.

SET DEFAULT ROLE 'rol_admin_pastorets'@'localhost'
TO 'admin_pastorets'@'localhost';

SET DEFAULT ROLE 'rol_usuario_pastorets'@'localhost'
TO 'usuario_pastorets'@'localhost';

-- Verificar la asignación de roles.

SHOW GRANTS FOR 'admin_pastorets'@'localhost';

SHOW GRANTS FOR 'usuario_pastorets'@'localhost';

-- Verificar los permisos heredados de cada rol.

SHOW GRANTS FOR 'admin_pastorets'@'localhost'
USING 'rol_admin_pastorets'@'localhost';

SHOW GRANTS FOR 'usuario_pastorets'@'localhost'
USING 'rol_usuario_pastorets'@'localhost';

-- Comprobar los roles predeterminados de cada usuario.

SELECT
    dr.user,
    dr.host,
    dr.default_role_user,
    dr.default_role_host
FROM mysql.default_roles AS dr
WHERE dr.user IN ('admin_pastorets', 'usuario_pastorets');