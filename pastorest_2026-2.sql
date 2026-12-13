-- =====================================================
-- PROYECTO: ELS PASTORETS 2026
-- Base de datos para la gestión de una obra teatral
-- Autoría: Yolanda Fontanillas
-- Motor: MySQL 8.4
-- =====================================================

-- =====================================================
-- 1. CREACIÓN DE LA BASE DE DATOS
-- =====================================================

-- Crear la base de datos si no existe.
-- UTF8MB4 permite almacenar caracteres especiales,
-- acentos y otros caracteres Unicode.

CREATE DATABASE IF NOT EXISTS pastorets_2026
DEFAULT CHARACTER SET utf8mb4;

-- Seleccionar la base de datos.
USE pastorets_2026;

-- Comprobar cuál es la base de datos activa.
SELECT DATABASE();

-- Comprobar la configuración de la base de datos.
SHOW CREATE DATABASE pastorets_2026;

-- =====================================================
-- 2. SEGURIDAD Y PREVENCIÓN DE ERRORES
-- =====================================================

-- Consultar el estado del modo de actualizaciones seguras.
-- FALSE (0): desactivado.
-- TRUE (1): activado.

SELECT @@SQL_SAFE_UPDATES;

-- Activar el modo de actualizaciones seguras.
-- Protege frente a operaciones UPDATE y DELETE
-- que no utilizan una clave en el WHERE ni un LIMIT.
-- Esta configuración afecta a la sesión actual.

SET SQL_SAFE_UPDATES = 1;

-- Verificar que el modo seguro está activado.
SELECT @@SQL_SAFE_UPDATES;

-- IMPORTANTE:
-- El modo seguro no sustituye la comprobación previa
-- mediante SELECT de los registros que se modificarán
-- o eliminarán.
-- No protege frente a DROP TABLE ni TRUNCATE TABLE.

-- =====================================================
-- 3. CREACIÓN DE TABLA PARTICIPANTES
-- =====================================================

-- Almacena los datos personales de todos los participantes,
-- tanto actores y actrices como personal técnico.
-- El segundo apellido es opcional.

CREATE TABLE participantes (
    id_participante INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    apellido_1 VARCHAR(50) NOT NULL,
    apellido_2 VARCHAR(50) NULL,
    movil VARCHAR(15) NOT NULL
);

-- Comprobar la estructura de la tabla.
DESCRIBE participantes;

-- Comprobar la definición de la tabla.
SHOW CREATE TABLE participantes;

-- =====================================================
-- 4. CREACIÓN DE TABLA ACTORES_ACTRICES
-- =====================================================

-- Subtipo de PARTICIPANTES.
-- Identifica a los participantes que son actores o actrices.
-- Hereda el identificador de la tabla participantes.
-- La clave primaria es también clave foránea.

CREATE TABLE actores_actrices (
    id_participante INT PRIMARY KEY,
    FOREIGN KEY (id_participante)
        REFERENCES participantes(id_participante)
);

-- Comprobar la estructura de la tabla.
DESCRIBE actores_actrices;

-- Comprobar la definición y la clave foránea.
SHOW CREATE TABLE actores_actrices;

-- =====================================================
-- 5. CREACIÓN DE TABLA TECNICOS
-- =====================================================

-- Subtipo de PARTICIPANTES.
-- Identifica a los participantes que realizan tareas técnicas.
-- La clave primaria es también clave foránea.
-- Un participante puede ser actor y técnico simultáneamente.

CREATE TABLE tecnicos (
    id_participante INT PRIMARY KEY,
    FOREIGN KEY (id_participante)
        REFERENCES participantes(id_participante)
);

-- Comprobar la estructura de la tabla.
DESCRIBE tecnicos;

-- Comprobar la definición y la clave foránea.
SHOW CREATE TABLE tecnicos;

-- =====================================================
-- 6. CREACIÓN DE TABLA PERSONAJES
-- =====================================================

-- Almacena los personajes de la obra teatral.
-- Cada personaje tiene un identificador único.
-- El nombre del personaje no tiene restricción UNIQUE.
-- La descripción es opcional.
-- No necesita una clave foránea porque es una entidad
-- independiente.

CREATE TABLE personajes (
    id_personaje INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(255)
);

-- Comprobar la estructura de la tabla.
DESCRIBE personajes;

-- Comprobar la definición de la tabla.
SHOW CREATE TABLE personajes;

-- =====================================================
-- 7. CREACIÓN DE TABLA ESPECIALIDADES
-- =====================================================

-- Almacena las especialidades del personal técnico.
-- El nombre de cada especialidad debe ser único.
-- La descripción es opcional.

CREATE TABLE especialidades (
    id_especialidad INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    descripcion VARCHAR(255)
);

-- Comprobar la estructura de la tabla.
DESCRIBE especialidades;

-- Comprobar la definición y las restricciones.
SHOW CREATE TABLE especialidades;

-- =====================================================
-- 8. CREACIÓN DE TABLA ACTORES_PERSONAJES
-- =====================================================

-- Tabla intermedia que resuelve la relación N:M.
-- Un actor puede interpretar varios personajes.
-- Un personaje puede ser interpretado por varios actores.
-- La clave primaria compuesta evita duplicar una misma relación.
-- No representa el reparto definitivo de una función.

CREATE TABLE actores_personajes (
    id_participante INT,
    id_personaje INT,
    PRIMARY KEY (id_participante, id_personaje),
    FOREIGN KEY (id_participante)
        REFERENCES actores_actrices(id_participante),
    FOREIGN KEY (id_personaje)
        REFERENCES personajes(id_personaje)
);

-- Comprobar la estructura de la tabla.
DESCRIBE actores_personajes;

-- Comprobar la clave primaria compuesta y las claves foráneas.
SHOW CREATE TABLE actores_personajes;

-- =====================================================
-- 9. CREACIÓN DE TABLA TECNICOS_ESPECIALIDADES
-- =====================================================

-- Tabla intermedia que resuelve la relación N:M.
-- Relaciona los técnicos con las especialidades que dominan.
-- Un técnico puede tener varias especialidades.
-- Una especialidad puede ser realizada por varios técnicos.
-- La clave primaria compuesta evita duplicidades.

CREATE TABLE tecnicos_especialidades (
    id_participante INT,
    id_especialidad INT,
    PRIMARY KEY (id_participante, id_especialidad),
    FOREIGN KEY (id_participante)
        REFERENCES tecnicos(id_participante),
    FOREIGN KEY (id_especialidad)
        REFERENCES especialidades(id_especialidad)
);

-- Comprobar la estructura de la tabla.
DESCRIBE tecnicos_especialidades;

-- Comprobar la clave primaria compuesta y las claves foráneas.
SHOW CREATE TABLE tecnicos_especialidades;

-- =====================================================
-- 10. CREACIÓN DE TABLA ENSAYOS
-- =====================================================

-- Almacena la planificación de los ensayos de la obra.
-- Los ensayos ordinarios alternan entre ACTO I y ACTO II.
-- Los ensayos generales abarcan la obra completa.
-- La fecha y la hora se almacenan por separado.
-- Los ensayos son independientes de las representaciones.

CREATE TABLE ensayos (
    id_ensayo INT AUTO_INCREMENT PRIMARY KEY,
    fecha DATE NOT NULL,
    hora TIME NOT NULL,
    tipo ENUM('Ordinario', 'General') NOT NULL,
    lugar VARCHAR(100) NOT NULL,
    observaciones VARCHAR(255)
);

-- Comprobar la estructura de la tabla.
DESCRIBE ensayos;

-- Comprobar la definición y las restricciones.
SHOW CREATE TABLE ensayos;

-- =====================================================
-- 11. CREACIÓN DE TABLA ESCENAS
-- =====================================================

-- Contiene los 16 cuadros que componen la obra.
-- Acto I: cuadros del 1 al 9.
-- Acto II: cuadros del 10 al 16.
-- La numeración es correlativa y no puede repetirse.

CREATE TABLE escenas (
    id_escena INT AUTO_INCREMENT PRIMARY KEY,
    numero_escena INT NOT NULL UNIQUE,
    acto ENUM('I', 'II') NOT NULL,
    titulo VARCHAR(100) NOT NULL,
    descripcion VARCHAR(255)
);

-- Comprobar la estructura.
DESCRIBE escenas;

-- Comprobar las restricciones.
SHOW CREATE TABLE escenas;

-- Modificación realizada durante el desarrollo.
-- Se conserva como documentación; no ejecutar de nuevo.
/*
ALTER TABLE escenas
DROP COLUMN duracion_estimada;
DESCRIBE escenas;
*/

-- =====================================================
-- 12. CREACIÓN DE TABLA ENSAYOS_ESCENAS
-- =====================================================

-- Relaciona los ensayos con las escenas que se trabajarán.
-- Permite planificar ensayos ordinarios por actos
-- y ensayos generales de la obra completa.
-- La PK compuesta impide repetir una escena
-- dentro del mismo ensayo.

CREATE TABLE ensayos_escenas (
    id_ensayo INT,
    id_escena INT,
    PRIMARY KEY (id_ensayo, id_escena),
    FOREIGN KEY (id_ensayo)
        REFERENCES ensayos(id_ensayo),
    FOREIGN KEY (id_escena)
        REFERENCES escenas(id_escena)
);

-- Comprobar la estructura.
DESCRIBE ensayos_escenas;

-- Comprobar las restricciones.
SHOW CREATE TABLE ensayos_escenas;

-- =====================================================
-- 13. CREACIÓN DE TABLA CONVOCATORIAS_ACTORES
-- =====================================================

-- Gestiona los actores convocados a cada ensayo
-- y los personajes que deben interpretar.
-- Permite registrar la asistencia y posibles sustituciones.
-- Solo dirección podrá asignar sustitutos (permisos pendientes).

CREATE TABLE convocatorias_actores (
    id_ensayo INT,
    id_participante INT,
    id_personaje INT,
    observaciones VARCHAR(255),
    estado_asistencia VARCHAR(20) NOT NULL DEFAULT 'prevista',
    id_sustituto INT NULL,

    PRIMARY KEY (id_ensayo, id_participante, id_personaje),

    FOREIGN KEY (id_ensayo)
        REFERENCES ensayos(id_ensayo),

    FOREIGN KEY (id_participante, id_personaje)
        REFERENCES actores_personajes(id_participante, id_personaje),

    FOREIGN KEY (id_sustituto, id_personaje)
        REFERENCES actores_personajes(id_participante, id_personaje),

    CHECK (estado_asistencia IN ('prevista', 'asistio', 'ausente')),

    CHECK (id_sustituto IS NULL OR id_sustituto <> id_participante),

    CHECK (id_sustituto IS NULL OR estado_asistencia = 'ausente')
);

-- Comprobar la estructura.
DESCRIBE convocatorias_actores;

-- Comprobar las restricciones.
SHOW CREATE TABLE convocatorias_actores;

-- =====================================================
-- 14. CREACIÓN DE TABLA CONVOCATORIAS_TECNICOS
-- =====================================================

-- Gestiona los técnicos convocados a cada ensayo
-- y las especialidades que desempeñarán.
-- La FK compuesta garantiza que el técnico
-- está autorizado para desempeñar esa especialidad.

CREATE TABLE convocatorias_tecnicos (
    id_ensayo INT,
    id_participante INT,
    id_especialidad INT,
    observaciones VARCHAR(255),

    PRIMARY KEY (id_ensayo, id_participante, id_especialidad),

    FOREIGN KEY (id_ensayo)
        REFERENCES ensayos(id_ensayo),

    FOREIGN KEY (id_participante, id_especialidad)
        REFERENCES tecnicos_especialidades(id_participante, id_especialidad)
);

-- Comprobar la estructura.
DESCRIBE convocatorias_tecnicos;

-- Comprobar las restricciones.
SHOW CREATE TABLE convocatorias_tecnicos;

-- =====================================================
-- 15. CREACIÓN DE TABLA REPRESENTACIONES
-- =====================================================

-- Gestiona las funciones programadas de Pastorets.
-- Una misma fecha puede tener varias representaciones.
-- Separamos fecha y hora siguiendo la 1FN.

CREATE TABLE representaciones (
    id_representacion INT AUTO_INCREMENT PRIMARY KEY,
    fecha DATE NOT NULL,
    hora TIME NOT NULL,
    lugar VARCHAR(100) NOT NULL,
    observaciones VARCHAR(255),

    CONSTRAINT uq_representaciones_fecha_hora
        UNIQUE (fecha, hora)
);

-- Comprobar la estructura.
DESCRIBE representaciones;

-- Comprobar las restricciones.
SHOW CREATE TABLE representaciones;

/*
ALTER TABLE representaciones
ADD CONSTRAINT uq_representaciones_fecha_hora
UNIQUE (fecha, hora);
*/

-- =====================================================
-- 16. CREACIÓN DE TABLA REPARTOS
-- =====================================================

-- Asigna los actores a los personajes de cada representación.
-- Cada personaje tendrá como máximo un actor por representación.
-- Un actor puede interpretar varios personajes.
-- La FK compuesta garantiza que el actor puede interpretar el personaje.

CREATE TABLE repartos (
    id_representacion INT,
    id_personaje INT,
    id_participante INT NOT NULL,
    observaciones VARCHAR(255),
    PRIMARY KEY (id_representacion, id_personaje),
    FOREIGN KEY (id_representacion)
        REFERENCES representaciones(id_representacion),
    FOREIGN KEY (id_participante, id_personaje)
        REFERENCES actores_personajes(id_participante, id_personaje)
);

DESCRIBE repartos;
SHOW CREATE TABLE repartos;

-- =====================================================
-- 17. CREACIÓN DE TABLA REPARTOS_TECNICOS
-- =====================================================

-- Un técnico solo puede desempeñar una especialidad por representación.
-- Una especialidad puede tener varios técnicos.
-- La FK compuesta garantiza que el técnico domina la especialidad.
-- Se conserva la PK triple del modelo original; pendiente de revisar
-- si se simplifica a (id_representacion, id_participante).

CREATE TABLE repartos_tecnicos (
    id_representacion INT,
    id_participante INT,
    id_especialidad INT,
    observaciones VARCHAR(255),
    PRIMARY KEY (id_representacion, id_participante, id_especialidad),
    UNIQUE (id_representacion, id_participante),
    FOREIGN KEY (id_representacion)
        REFERENCES representaciones(id_representacion),
    FOREIGN KEY (id_participante, id_especialidad)
        REFERENCES tecnicos_especialidades(id_participante, id_especialidad)
);

DESCRIBE repartos_tecnicos;

SHOW CREATE TABLE repartos_tecnicos;

SELECT COUNT(*) AS total_tablas
FROM information_schema.tables
WHERE table_schema = 'pastorets_2026'
AND table_type = 'BASE TABLE';

-- =====================================================
-- 18. VERIFICACIONES GENERALES Y BUENAS PRÁCTICAS
-- =====================================================

USE pastorets_2026;
SELECT DATABASE();
SHOW TABLES FROM pastorets_2026;
SELECT @@SQL_SAFE_UPDATES;

-- Resultado esperado: 15 tablas.
SELECT COUNT(*) AS total_tablas
FROM information_schema.tables
WHERE table_schema = 'pastorets_2026'
AND table_type = 'BASE TABLE';

-- =====================================================
-- 19. VERIFICACIÓN DE CLAVES PRIMARIAS
-- =====================================================

-- Consultar las claves primarias de todas las tablas.
-- ORDINAL_POSITION indica la posición de cada atributo
-- dentro de una clave primaria compuesta.
-- Resultado esperado:
-- 15 claves primarias: 8 simples y 7 compuestas.
-- Total: 25 columnas integrantes de claves primarias.

SELECT TABLE_NAME, COLUMN_NAME, ORDINAL_POSITION
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'pastorets_2026'
AND CONSTRAINT_NAME = 'PRIMARY'
ORDER BY TABLE_NAME, ORDINAL_POSITION;

SELECT 
    COUNT(DISTINCT TABLE_NAME) AS total_claves_primarias,
    COUNT(*) AS total_columnas_pk
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'pastorets_2026'
AND CONSTRAINT_NAME = 'PRIMARY';

-- =====================================================
-- 20. VERIFICACIÓN DE CLAVES FORÁNEAS
-- =====================================================

-- Consultar las relaciones entre las tablas.

SELECT 
    TABLE_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'pastorets_2026'
AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, CONSTRAINT_NAME, ORDINAL_POSITION;

-- Contar las claves foráneas y sus atributos.

SELECT 
    COUNT(DISTINCT TABLE_NAME, CONSTRAINT_NAME) AS total_fk,
    COUNT(*) AS total_columnas_fk
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'pastorets_2026'
AND REFERENCED_TABLE_NAME IS NOT NULL;

-- =====================================================
-- 21. VERIFICACIÓN DE RESTRICCIONES UNIQUE
-- =====================================================

-- Consultar las restricciones de unicidad,
-- excluyendo las claves primarias.

SELECT TABLE_NAME, CONSTRAINT_NAME
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'pastorets_2026'
AND CONSTRAINT_TYPE = 'UNIQUE'
ORDER BY TABLE_NAME;

SELECT COUNT(*) AS total_unique
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'pastorets_2026'
AND CONSTRAINT_TYPE = 'UNIQUE';

-- =====================================================
-- 22. VERIFICACIÓN DE RESTRICCIONES CHECK
-- =====================================================

-- Consultar las restricciones CHECK de la base de datos.
SELECT TABLE_NAME, CONSTRAINT_NAME
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'pastorets_2026'
AND CONSTRAINT_TYPE = 'CHECK'
ORDER BY TABLE_NAME;

-- Contar las restricciones CHECK.
SELECT COUNT(*) AS total_check
FROM information_schema.TABLE_CONSTRAINTS
WHERE TABLE_SCHEMA = 'pastorets_2026'
AND CONSTRAINT_TYPE = 'CHECK';

-- =====================================================
-- 23. INSERCIÓN DE DATOS EN PERSONAJES
-- =====================================================

-- Personajes reales de Els Pastorets 2026.
-- GETSÉ y SIMEÓ son personajes independientes,
-- pero deben ser interpretados por el mismo actor.
-- Las siete furias corresponden a los pecados capitales.
-- No se incluyen figurantes ni personajes grabados.

INSERT INTO personajes (nombre)
VALUE
    ('LLUQUET'),
    ('ROVELLÓ'),
    ('SATANÀS'),
    ('LLUCIFER'),
    ('SANT MIQUEL'),
    ('JEREMIES'),
    ('JEPÓ'),
    ('JOANAM'),
    ('MARTA'),
    ('VERGE MARIA'),
    ('SANT JOSEP'),
    ('GETSÉ'),
    ('SIMEÓ'),
    ('ISABELÓ'),
    ('SANT GABRIEL'),
    ('SUPÈRBIA'),
    ('IRA'),
    ('GOLOSIA'),
    ('ENVEJA'),
    ('LUXÚRIA'),
    ('PERESA'),
    ('AVARÍCIA'),
    ('ANGELET');

-- Verificar los registros introducidos.
SELECT * FROM personajes;

-- Comprobar el número total de personajes.
SELECT COUNT(*) AS total_personajes
FROM personajes;

-- =====================================================
-- 24. INSERCIÓN DE DATOS EN ESPECIALIDADES
-- =====================================================

INSERT INTO especialidades (nombre)
VALUES
    ('VESTUARI'),
    ('REGIDORIA'),
    ('LLUMS'),
    ('SO');

-- Verificar los registros introducidos.
SELECT * FROM especialidades;

-- Comprobar el número de especialidades.
SELECT COUNT(*) AS total_especialidades
FROM especialidades;

-- =====================================================
-- 25. INSERCIÓN DE DATOS EN ESCENAS
-- =====================================================

-- Fuente: libreto Els Pastorets, versión 2019.
-- Acto I: cuadros del 1 al 9.
-- Acto II: cuadros del 10 al 16.

INSERT INTO escenas (numero_escena, acto, titulo)
VALUE
    (1, 'I', 'PRÒLEG'),
    (2, 'I', 'QUANTS DIMONIS'),
    (3, 'I', 'BATUA L''ASE'),
    (4, 'I', 'ANEM AL TEMPLE'),
    (5, 'I', 'EL CASAMENT'),
    (6, 'I', 'L''IRA DE SATANÀS'),
    (7, 'I', 'EL MAL D''EN GETSÉ'),
    (8, 'I', 'LES TEMPTACIONS'),
    (9, 'I', 'L''ANUNCIACIÓ'),
    (10, 'II', 'ENTERREM LES UNCES'),
    (11, 'II', 'INFERN'),
    (12, 'II', 'ANEM A ENREDAR AL DIMONI'),
    (13, 'II', 'BUSCANT POSADA'),
    (14, 'II', 'SOPAR'),
    (15, 'II', 'HEM PERDUT LA BATALLA (L''infern)'),
    (16, 'II', 'NAIXAMENT');

-- Verificar los registros introducidos.
SELECT * FROM escenas
ORDER BY numero_escena;

-- Comprobar el número total de escenas.
SELECT COUNT(*) AS total_escenas
FROM escenas;

-- Comprobar el número de escenas por acto.
SELECT acto, COUNT(*) AS total_escenas
FROM escenas
GROUP BY acto;

-- =====================================================
-- 26. INSERCIÓN DE DATOS EN PARTICIPANTES
-- =====================================================
-- Datos ficticios para proteger la privacidad.
-- 71 actores y actrices, incluyendo 6 regidoras.
-- 14 técnicos adicionales.
-- Total: 85 participantes.
-- Los números de móvil son ficticios y no operativos.

INSERT INTO participantes (nombre, apellido_1, apellido_2, movil)
VALUES
    ('ALBERT', 'RIERA', 'VIDAL', '000000001'),
    ('PAU', 'BOSCH', 'MARTÍ', '000000002'),
    ('DANIEL', 'SERRA', 'PUIG', '000000003'),
    ('MARC', 'SOLÀ', 'FERRER', '000000004'),
    ('POL', 'ROCA', 'VILA', '000000005'),
    ('ORIOL', 'COSTA', 'MIRÓ', '000000006'),
    ('CLÀUDIA', 'FONT', 'RIUS', '000000007'),
    ('MARTÍ', 'PONS', 'GRAU', '000000008'),
    ('JOAN', 'MAS', 'FUSTER', '000000009'),
    ('LAIA', 'CASAS', 'DURAN', '000000010'),
    ('JORDI', 'SALA', 'MOLINS', '000000011'),
    ('GERARD', 'VALLS', 'TORRES', '000000012'),
    ('ARNAU', 'PRAT', 'FOLCH', '000000013'),
    ('CARLES', 'MORA', 'RIBAS', '000000014'),
    ('MIQUEL', 'ESTEVE', 'RUBIÓ', '000000015'),
    ('LLUÍS', 'NAVÀS', 'OLLER', '000000016'),
    ('ANNA', 'MATEU', 'GIMENO', '000000017'),
    ('XAVIER', 'SABATÉ', 'GIL', '000000018'),
    ('NÚRIA', 'CAMPOS', 'ROVIRA', '000000019'),
    ('MARTA', 'VIDAL', 'SERRA', '000000020'),
    ('MARINA', 'SOLER', 'BOSCH', '000000021'),
    ('GEMMA', 'PUIG', 'RIERA', '000000022'),
    ('ÀLEX', 'FERRER', 'COSTA', '000000023'),
    ('ADRIÀ', 'VILA', 'FONT', '000000024'),
    ('TONI', 'GRAU', 'MAS', '000000025'),
    ('BERNAT', 'MIRÓ', 'PONS', '000000026'),
    ('DAVID', 'DURAN', 'ROCA', '000000027'),
    ('ERIC', 'RIUS', 'SALA', '000000028'),
    ('JAN', 'TORRES', 'MARTÍ', '000000029'),
    ('ROGER', 'FOLCH', 'VALLS', '000000030'),
    ('TERESA', 'RIBAS', 'PRAT', '000000031'),
    ('ELISABET', 'MOLINS', 'MORA', '000000032'),
    ('CRISTINA', 'RUBIÓ', 'ESTEVE', '000000033'),
    ('MARIA', 'OLLER', 'NAVÀS', '000000034'),
    ('JÚLIA', 'GIMENO', 'MATEU', '000000035'),
    ('BERTA', 'GIL', 'SABATÉ', '000000036'),
    ('AINA', 'ROVIRA', 'CAMPOS', '000000037'),
    ('ONA', 'SERRA', 'VIDAL', '000000038'),
    ('JUDIT', 'BOSCH', 'SOLER', '000000039'),
    ('RUTH', 'RIERA', 'PUIG', '000000040'),
    ('LLUC', 'COSTA', 'FERRER', '000000041'),
    ('JOSEP', 'FONT', 'VILA', '000000042'),
    ('FERRAN', 'MAS', 'GRAU', '000000043'),
    ('RAMON', 'PONS', 'MIRÓ', '000000044'),
    ('PEP', 'ROCA', 'DURAN', '000000045'),
    ('FRANCESC', 'SALA', 'RIUS', '000000046'),

    -- Actrices que también son regidoras.
    ('ARIADNA', 'MARTÍ', 'TORRES', '000000047'),
    ('IRENE', 'VALLS', 'FOLCH', '000000048'),
    ('NEUS', 'PRAT', 'RIBAS', '000000049'),
    ('HELENA', 'MORA', 'MOLINS', '000000050'),
    ('PILAR', 'ESTEVE', 'RUBIÓ', '000000051'),
    ('MERCÈ', 'NAVÀS', 'OLLER', '000000052'),

    -- Resto de actores y actrices.
    ('ALBA', 'MATEU', 'GIMENO', '000000053'),
    ('JANA', 'SABATÉ', 'GIL', '000000054'),
    ('ANAÏS', 'CAMPOS', 'ROVIRA', '000000055'),
    ('AITANA', 'VIDAL', 'SERRA', '000000056'),
    ('ADA', 'SOLER', 'BOSCH', '000000057'),
    ('VICTÒRIA', 'PUIG', 'RIERA', '000000058'),
    ('SARA', 'FERRER', 'COSTA', '000000059'),
    ('NORA', 'VILA', 'FONT', '000000060'),
    ('CARLA', 'GRAU', 'MAS', '000000061'),
    ('INÉS', 'MIRÓ', 'PONS', '000000062'),
    ('ABRIL', 'DURAN', 'ROCA', '000000063'),
    ('BRUNA', 'RIUS', 'SALA', '000000064'),
    ('EMMA', 'TORRES', 'MARTÍ', '000000065'),
    ('ARLET', 'FOLCH', 'VALLS', '000000066'),
    ('ANDREA', 'RIBAS', 'PRAT', '000000067'),
    ('ÀSTRID', 'MOLINS', 'MORA', '000000068'),
    ('PAULA', 'RUBIÓ', 'ESTEVE', '000000069'),
    ('CARLOTA', 'OLLER', 'NAVÀS', '000000070'),
    ('MIREIA', 'GIMENO', 'MATEU', '000000071'),

    -- Técnicos de vestuario.
    ('ROSA', 'BLANC', 'MUNT', '000000072'),
    ('MONTSERRAT', 'RIBERA', 'CLARÀ', '000000073'),
    ('DOLORS', 'VILAR', 'PASCUAL', '000000074'),
    ('CARME', 'BOVER', 'ESTANY', '000000075'),
    ('SÍLVIA', 'CORTÉS', 'DALMAU', '000000076'),
    ('ESTER', 'NADAL', 'CERVERA', '000000077'),

    -- Regidores adicionales.
    ('EVA', 'ROSSELL', 'BALAGUER', '000000078'),
    ('SÒNIA', 'ALZINA', 'MONTALT', '000000079'),

    -- Técnicos de luces.
    ('OSCAR', 'FARRE', 'SEGURA', '000000080'),
    ('VÍCTOR', 'PARELLADA', 'COMAS', '000000081'),
    ('ENRIC', 'BERTRAN', 'SANS', '000000082'),

    -- Técnicos de sonido.
    ('SERGI', 'VILANOVA', 'RIBÓ', '000000083'),
    ('GUILLEM', 'AMAT', 'FÀBREGA', '000000084'),
    ('MATEU', 'BONET', 'VERDAGUER', '000000085');

-- Verificar los registros introducidos.
SELECT * FROM participantes
ORDER BY id_participante;

-- Comprobar el número total de participantes.
SELECT COUNT(*) AS total_participantes
FROM participantes;

-- =====================================================
-- 27. INSERCIÓN DE DATOS EN ACTORES_ACTRICES
-- =====================================================
-- Seleccionamos los 71 participantes que son intérpretes.
-- Incluimos las seis actrices que también son regidoras.

INSERT INTO actores_actrices (id_participante)
SELECT id_participante
FROM participantes
WHERE movil BETWEEN '000000001' AND '000000071';

-- Verificar los registros introducidos.
SELECT * FROM actores_actrices
ORDER BY id_participante;

-- Comprobar el número total de actores y actrices.
SELECT COUNT(*) AS total_actores
FROM actores_actrices;

USE pastorets_2026;

-- =====================================================
-- 28. INSERCIÓN DE DATOS EN TECNICOS
-- =====================================================
-- 6 actrices que también son regidoras.
-- 14 participantes exclusivamente técnicos.

INSERT INTO tecnicos (id_participante)
SELECT id_participante
FROM participantes
WHERE movil BETWEEN '000000047' AND '000000052'
   OR movil BETWEEN '000000072' AND '000000085';

-- Verificar los registros introducidos.
SELECT * FROM tecnicos
ORDER BY id_participante;

-- Comprobar el número total de técnicos.
SELECT COUNT(*) AS total_tecnicos
FROM tecnicos;

-- =====================================================
-- 29. INSERCIÓN DE DATOS EN TECNICOS_ESPECIALIDADES
-- =====================================================

-- Relación N:M entre técnicos y especialidades.
-- INSERT INTO ... SELECT inserta las filas de una consulta.
-- JOIN relaciona tablas; ON define la condición de unión.
-- BETWEEN incluye ambos extremos; aquí se comparan móviles
-- ficticios de longitud fija, no identificadores reales.
-- VESTUARI: 6 asignaciones.
INSERT INTO tecnicos_especialidades 
    (id_participante, id_especialidad)
SELECT t.id_participante, e.id_especialidad
FROM tecnicos t
JOIN participantes p
    ON t.id_participante = p.id_participante
JOIN especialidades e
    ON e.nombre = 'VESTUARI'
WHERE p.movil BETWEEN '000000072' AND '000000077';

-- REGIDORIA: 8 asignaciones; incluye 6 intérpretes de Sant Gabriel.
-- Especialización solapada: una persona puede ser actriz y técnica.
INSERT INTO tecnicos_especialidades 
    (id_participante, id_especialidad)
SELECT t.id_participante, e.id_especialidad
FROM tecnicos t
JOIN participantes p
    ON t.id_participante = p.id_participante
JOIN especialidades e
    ON e.nombre = 'REGIDORIA'
WHERE p.movil BETWEEN '000000047' AND '000000052'
   OR p.movil BETWEEN '000000078' AND '000000079';

-- LLUMS: 3 asignaciones.
INSERT INTO tecnicos_especialidades 
    (id_participante, id_especialidad)
SELECT t.id_participante, e.id_especialidad
FROM tecnicos t
JOIN participantes p
    ON t.id_participante = p.id_participante
JOIN especialidades e
    ON e.nombre = 'LLUMS'
WHERE p.movil BETWEEN '000000080' AND '000000082';

-- SO: 3 asignaciones.
INSERT INTO tecnicos_especialidades 
    (id_participante, id_especialidad)
SELECT t.id_participante, e.id_especialidad
FROM tecnicos t
JOIN participantes p
    ON t.id_participante = p.id_participante
JOIN especialidades e
    ON e.nombre = 'SO'
WHERE p.movil BETWEEN '000000083' AND '000000085';

-- Verificar los registros introducidos.
SELECT * FROM tecnicos_especialidades;

-- Comprobar el número total de asignaciones.
SELECT COUNT(*) AS total_asignaciones
FROM tecnicos_especialidades;

-- Comprobar la distribución por especialidad.
-- GROUP BY agrupa filas y COUNT(*) cuenta las de cada grupo.
SELECT e.nombre, COUNT(*) AS total_tecnicos
FROM tecnicos_especialidades te
JOIN especialidades e
    ON te.id_especialidad = e.id_especialidad
GROUP BY e.id_especialidad, e.nombre;

-- =====================================================
-- CORRECCIÓN DE DATOS: PARTICIPANTE 71
-- =====================================================
-- Integridad referencial: eliminar primero de la tabla hija.
-- Comprobar el participante antes de eliminarlo.
SELECT *
FROM participantes
WHERE id_participante = 71;

-- Comprobar también la fila de la tabla hija.
SELECT * FROM actores_actrices WHERE id_participante = 71;

-- Eliminar primero el registro de la tabla hija.
DELETE FROM actores_actrices
WHERE id_participante = 71;

-- Eliminar después el registro de la tabla padre.
DELETE FROM participantes
WHERE id_participante = 71;

-- Verificar los resultados.
SELECT COUNT(*) AS total_participantes
FROM participantes;

SELECT COUNT(*) AS total_actores
FROM actores_actrices;

-- Comprobar asignaciones antes de la carga.
SELECT COUNT(*) AS total_asignaciones
FROM actores_personajes;

-- LEFT JOIN conserva actores sin correspondencia.
-- IS NULL identifica los actores sin personaje.
SELECT a.id_participante
FROM actores_actrices a
LEFT JOIN actores_personajes ap
    ON a.id_participante = ap.id_participante
WHERE ap.id_participante IS NULL;

-- =====================================================
-- 30. INSERCIÓN DE DATOS EN ACTORES_PERSONAJES
-- =====================================================
-- Asignaciones basadas en los repartos reales,
-- utilizando participantes con identidades ficticias.
-- Relación N:M: un actor puede interpretar varios personajes.
-- La PK compuesta impide repetir la pareja actor-personaje.

-- Consultar los identificadores antes de asignarlos.
SELECT id_personaje, nombre
FROM personajes
ORDER BY id_personaje;

INSERT INTO actores_personajes (id_participante, id_personaje)
VALUES
    -- LLUQUET
    (1, 1), (2, 1), (3, 1), (4, 1), (5, 1),

    -- ROVELLÓ
    (6, 2), (7, 2), (8, 2), (9, 2), (10, 2),

    -- SATANÀS
    (11, 3), (12, 3), (13, 3), (14, 3), (15, 3),

    -- LLUCIFER
    (16, 4), (17, 4), (7, 4), (8, 4), (18, 4),

    -- SANT MIQUEL
    (19, 5), (20, 5), (21, 5), (22, 5),

    -- JEREMIES
    (23, 6), (11, 6), (13, 6), (18, 6),

    -- JEPÓ
    (24, 7), (25, 7), (26, 7), (27, 7),

    -- JOANAM
    (28, 8), (29, 8), (30, 8), (31, 8),

    -- MARTA
    (20, 9), (32, 9), (33, 9), (34, 9),

    -- VERGE MARIA
    (35, 10), (36, 10), (37, 10),
    (38, 10), (39, 10), (40, 10),

    -- SANT JOSEP
    (24, 11), (41, 11), (25, 11), (26, 11),

    -- GETSÉ
    (42, 12), (43, 12), (44, 12),
    (45, 12), (18, 12), (46, 12),

    -- SIMEÓ (mismos intérpretes que GETSÉ)
    (42, 13), (43, 13), (44, 13),
    (45, 13), (18, 13), (46, 13),

    -- ISABELÓ
    (35, 14), (10, 14), (37, 14), (39, 14),

    -- SANT GABRIEL (también regidoras)
    (47, 15), (48, 15), (49, 15),
    (50, 15), (51, 15), (52, 15),

    -- SUPÈRBIA
    (53, 16), (48, 16), (54, 16),
    (55, 16), (56, 16),

    -- IRA
    (53, 17), (47, 17), (48, 17),
    (38, 17), (56, 17),

    -- GOLOSIA
    (47, 18), (57, 18), (36, 18),
    (58, 18), (59, 18), (60, 18),

    -- ENVEJA
    (47, 19), (57, 19), (30, 19),
    (55, 19), (61, 19),

    -- LUXÚRIA
    (53, 20), (54, 20), (38, 20),
    (40, 20), (62, 20),

    -- PERESA
    (63, 21), (58, 21), (59, 21),
    (62, 21), (60, 21),

    -- AVARÍCIA
    (48, 22), (63, 22), (30, 22),
    (36, 22), (40, 22), (61, 22),

    -- ANGELET
    (64, 23), (65, 23), (66, 23),
    (67, 23), (68, 23), (69, 23), (70, 23);

-- Verificar los registros introducidos.
SELECT * FROM actores_personajes
ORDER BY id_personaje, id_participante;

-- Comprobar el número total de asignaciones.
SELECT COUNT(*) AS total_asignaciones
FROM actores_personajes;

-- Comprobar el número de intérpretes por personaje.
SELECT p.nombre, COUNT(ap.id_participante) AS total_actores
FROM personajes p
LEFT JOIN actores_personajes ap
    ON p.id_personaje = ap.id_personaje
GROUP BY p.id_personaje, p.nombre
ORDER BY p.id_personaje;

-- Verificar que todos los actores tienen personaje.
-- Resultado esperado: ninguna fila.
SELECT a.id_participante
FROM actores_actrices a
LEFT JOIN actores_personajes ap
    ON a.id_participante = ap.id_participante
WHERE ap.id_participante IS NULL;

-- Verificar que todos los personajes tienen intérprete.
-- Resultado esperado: ninguna fila.
SELECT p.id_personaje, p.nombre
FROM personajes p
LEFT JOIN actores_personajes ap
    ON p.id_personaje = ap.id_personaje
WHERE ap.id_participante IS NULL;

-- =====================================================
-- 31. INSERCIÓN DE DATOS EN ENSAYOS
-- =====================================================
-- Calendario real de Els Pastorets 2026.
-- 12 ensayos ordinarios y 5 ensayos generales.
-- Todos los ensayos se realizan en el escenario.
-- DATE y TIME almacenan fecha y hora por separado.
-- ENUM limita los tipos permitidos; NULL indica ausencia de observaciones.

INSERT INTO ensayos (fecha, hora, tipo, lugar, observaciones)
VALUES
    ('2026-11-03', '22:00:00', 'Ordinario',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA', NULL),

    ('2026-11-05', '22:00:00', 'Ordinario',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA', NULL),

    ('2026-11-10', '22:00:00', 'Ordinario',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA', NULL),

    ('2026-11-12', '21:00:00', 'Ordinario',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA',
     'ASSAIG NOMÉS PERSONATGES NOUS CONVOCATS'),

    ('2026-11-19', '21:00:00', 'Ordinario',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA', 'ASSAIG ACTE I'),

    ('2026-11-24', '22:00:00', 'Ordinario',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA', 'ASSAIG ACTE II'),

    ('2026-11-26', '22:00:00', 'Ordinario',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA', 'ASSAIG ACTE I'),

    ('2026-11-27', '21:00:00', 'Ordinario',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA', 'ASSAIG ACTE II'),

    ('2026-11-30', '21:00:00', 'Ordinario',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA', 'ASSAIG ACTE I'),

    ('2026-12-01', '22:00:00', 'Ordinario',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA', 'ASSAIG ACTE II'),

    ('2026-12-03', '22:00:00', 'Ordinario',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA', 'ASSAIG ACTE I'),

    ('2026-12-10', '21:00:00', 'Ordinario',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA', 'ASSAIG ACTE II'),

    ('2026-12-14', '21:00:00', 'General',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA', NULL),

    ('2026-12-15', '21:00:00', 'General',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA', NULL),

    ('2026-12-16', '21:00:00', 'General',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA', NULL),

    ('2026-12-17', '22:00:00', 'General',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA', NULL),

    ('2026-12-18', '21:00:00', 'General',
     'ESCENARI DEL CENTRE MORAL INSTRUCTIU DE GRÀCIA', NULL);

-- Verificar los registros introducidos.
SELECT * FROM ensayos
ORDER BY fecha, hora;

-- Comprobar el número total de ensayos: 17.
SELECT COUNT(*) AS total_ensayos
FROM ensayos;

-- Comprobar la distribución por tipo de ensayo.
SELECT tipo, COUNT(*) AS total_ensayos
FROM ensayos
GROUP BY tipo;

-- =====================================================
-- 32. INSERCIÓN DE DATOS EN ENSAYOS_ESCENAS
-- =====================================================

-- Relación N:M entre ensayos y escenas.
-- CROSS JOIN genera combinaciones; WHERE selecciona las necesarias.
-- IN filtra por una lista de valores.
-- Carga inicial: 176 asociaciones; se corrige el ensayo 4 en 32.1.

-- Ensayos ordinarios del acto I: 6 x 9 = 54.
INSERT INTO ensayos_escenas (id_ensayo, id_escena)
SELECT e.id_ensayo, es.id_escena
FROM ensayos e
CROSS JOIN escenas es
WHERE e.id_ensayo IN (1, 3, 5, 7, 9, 11)
  AND es.acto = 'I';

-- Ensayos ordinarios del acto II: carga inicial 6 x 7 = 42.
INSERT INTO ensayos_escenas (id_ensayo, id_escena)
SELECT e.id_ensayo, es.id_escena
FROM ensayos e
CROSS JOIN escenas es
WHERE e.id_ensayo IN (2, 4, 6, 8, 10, 12)
  AND es.acto = 'II';

-- Ensayos generales: 5 x 16 = 80 asociaciones.
INSERT INTO ensayos_escenas (id_ensayo, id_escena)
SELECT e.id_ensayo, es.id_escena
FROM ensayos e
CROSS JOIN escenas es
WHERE e.tipo = 'General';

-- Verificar los registros introducidos.
SELECT * FROM ensayos_escenas
ORDER BY id_ensayo, id_escena;

-- Comprobar el número total de asociaciones iniciales: 176.
SELECT COUNT(*) AS total_asociaciones
FROM ensayos_escenas;

-- Comprobar el número de escenas por ensayo.
-- COUNT(ee.id_escena) ignora NULL y permite obtener cero
-- para ensayos sin escenas gracias a LEFT JOIN.
SELECT e.id_ensayo, e.fecha, e.tipo,
       COUNT(ee.id_escena) AS total_escenas
FROM ensayos e
LEFT JOIN ensayos_escenas ee
    ON e.id_ensayo = ee.id_ensayo
GROUP BY e.id_ensayo, e.fecha, e.tipo
ORDER BY e.fecha;

-- =====================================================
-- 32.1. CORRECCIÓN DEL ENSAYO DEL 12/11/2026
-- =====================================================
-- Ensayo especial para nuevos intérpretes.
-- Se trabajaron fragmentos de los cuadros 4, 7 y 9.
-- No se ensayaron escenas del segundo acto.
-- DELETE elimina filas, no la estructura de la tabla.
-- WHERE limita la eliminación al ensayo 4.
-- Se conserva la corrección como evidencia del proceso de trabajo.
-- Convocados: 1 Satanàs, 1 Jepó, 1 Verge Maria,
-- 2 Joanam y 3 Sant Gabriel (nuevos en su personaje).

-- Comprobar las asociaciones antes de eliminarlas.
SELECT *
FROM ensayos_escenas
WHERE id_ensayo = 4;

-- Eliminar las asociaciones incorrectas.
DELETE FROM ensayos_escenas
WHERE id_ensayo = 4;

-- Insertar las escenas realmente ensayadas.
INSERT INTO ensayos_escenas (id_ensayo, id_escena)
SELECT e.id_ensayo, es.id_escena
FROM ensayos e
CROSS JOIN escenas es
WHERE e.id_ensayo = 4
  AND e.fecha = '2026-11-12'
  AND es.numero_escena IN (4, 7, 9);

-- Verificar las escenas corregidas.
SELECT e.fecha, es.numero_escena, es.acto, es.titulo
FROM ensayos_escenas ee
JOIN ensayos e
    ON ee.id_ensayo = e.id_ensayo
JOIN escenas es
    ON ee.id_escena = es.id_escena
WHERE e.id_ensayo = 4;

-- Comprobar el nuevo total: 176 - 7 + 3 = 172 asociaciones.
SELECT COUNT(*) AS total_asociaciones
FROM ensayos_escenas;

-- =====================================================
-- 33. MODIFICACIÓN DE ACTORES_PERSONAJES: EXPERIENCIA
-- =====================================================
-- DDL: ALTER TABLE modifica la estructura de una tabla.
-- ADD COLUMN añade un atributo a la tabla existente.
-- La experiencia pertenece a la relación actor-personaje.
-- BOOLEAN es un alias de TINYINT(1) en MySQL.
-- TRUE = 1; FALSE = 0. No restringe por sí solo a 0 y 1.
-- NOT NULL impide valores nulos; DEFAULT fija el valor inicial.
ALTER TABLE actores_personajes
ADD COLUMN experiencia BOOLEAN NOT NULL DEFAULT FALSE;

DESCRIBE actores_personajes;
SHOW CREATE TABLE actores_personajes;

-- Distribución inicial esperada: 116 asignaciones sin experiencia.
SELECT experiencia, COUNT(*) AS total
FROM actores_personajes
GROUP BY experiencia;

-- DML: simulación de experiencia, no datos reales.
-- MOD devuelve el resto de la división.
-- La condición selecciona aproximadamente el 75% de las filas.
-- Comprobar primero las filas afectadas: 87 registros esperados.
SELECT *
FROM actores_personajes
WHERE id_participante > 0
  AND MOD(id_participante + id_personaje, 4) <> 0;

UPDATE actores_personajes
SET experiencia = TRUE
WHERE id_participante > 0
  AND MOD(id_participante + id_personaje, 4) <> 0;

-- Distribución inicial simulada: 87 TRUE y 29 FALSE.
SELECT experiencia, COUNT(*) AS total
FROM actores_personajes
GROUP BY experiencia;

-- Comprobar los intérpretes sin experiencia
-- de los personajes convocados el 12/11/2026.
--
-- WHERE filtra las asignaciones sin experiencia.
-- IN selecciona los personajes convocados.
-- GROUP BY agrupa los resultados por personaje.

SELECT p.id_personaje, p.nombre,
       COUNT(*) AS total_nuevos
FROM actores_personajes ap
JOIN personajes p
    ON ap.id_personaje = p.id_personaje
WHERE ap.experiencia = FALSE
  AND p.id_personaje IN (3, 7, 8, 10, 15)
GROUP BY p.id_personaje, p.nombre
ORDER BY p.id_personaje;

-- =====================================================
-- 33.1. AJUSTE DE LA EXPERIENCIA SIMULADA
-- =====================================================
-- Adaptar los datos ficticios a las necesidades
-- reales del ensayo especial del 12/11/2026.
--
-- Seleccionamos un JOANAM y dos SANT GABRIEL
-- actualmente registrados con experiencia.
--
-- IN con parejas de valores permite seleccionar
-- combinaciones concretas de la clave primaria compuesta.

SELECT *
FROM actores_personajes
WHERE (id_participante, id_personaje)
    IN ((29, 8), (48, 15), (50, 15));

-- Actualizar la experiencia de las tres asignaciones.
-- SET establece el nuevo valor del atributo.
-- WHERE identifica los registros mediante su PK compuesta.

UPDATE actores_personajes
SET experiencia = FALSE
WHERE (id_participante, id_personaje)
    IN ((29, 8), (48, 15), (50, 15));

-- Verificar los registros modificados.
SELECT *
FROM actores_personajes
WHERE (id_participante, id_personaje)
    IN ((29, 8), (48, 15), (50, 15));

-- Comprobar la nueva distribución de experiencia.
SELECT experiencia, COUNT(*) AS total
FROM actores_personajes
GROUP BY experiencia;

-- Identificar los nuevos intérpretes convocados
-- para el ensayo especial del 12/11/2026.

SELECT ap.id_participante, ap.id_personaje,
       p.nombre AS personaje, ap.experiencia
FROM actores_personajes ap
JOIN personajes p
    ON ap.id_personaje = p.id_personaje
WHERE ap.experiencia = FALSE
  AND ap.id_personaje IN (3, 7, 8, 10, 15)
ORDER BY ap.id_personaje, ap.id_participante;

-- =====================================================
-- 34. INSERCIÓN DE DATOS EN CONVOCATORIAS_ACTORES
-- =====================================================
-- Registra los intérpretes convocados a cada ensayo.
--
-- La clave primaria compuesta está formada por:
-- id_ensayo, id_participante e id_personaje.
--
-- Un intérprete puede ser convocado para diferentes
-- personajes en un mismo ensayo.
--
-- La FK compuesta garantiza que el intérprete tenga
-- asignado el personaje para el que se le convoca.
--
-- Estados de asistencia permitidos:
-- 'prevista': asistencia pendiente de confirmar.
-- 'asistio': el intérprete asistió al ensayo.
-- 'ausente': el intérprete no asistió al ensayo.
--
-- id_sustituto permite registrar otro intérprete
-- autorizado por dirección para el mismo personaje.


-- =====================================================
-- 34.1. ENSAYO ESPECIAL DEL 12/11/2026
-- =====================================================
-- Identificador del ensayo: 4.
-- Ensayo ordinario exclusivo para nuevos intérpretes.
-- Se trabajaron fragmentos de los cuadros 4, 7 y 9
-- del primer acto.
--
-- Distribución de las convocatorias:
-- SATANÀS: 1 intérprete.
-- JEPÓ: 1 intérprete.
-- JOANAM: 2 intérpretes.
-- VERGE MARIA: 1 intérprete.
-- SANT GABRIEL: 3 intérpretes.
--
-- Total: 8 intérpretes convocados.
-- Todos asistieron al ensayo.
-- No hubo ausencias ni sustituciones.
--
-- Los participantes tienen identidades ficticias,
-- pero la organización y asistencia corresponden
-- al ensayo real.


-- INSERT INTO permite introducir varios registros
-- mediante una única instrucción VALUES.
--
-- Se especifican las columnas para evitar errores
-- y mejorar la legibilidad del código.
--
-- id_sustituto no se incluye porque admite NULL.

INSERT INTO convocatorias_actores
    (id_ensayo, id_participante, id_personaje,
     estado_asistencia, observaciones)
VALUES
    (4, 13, 3, 'asistio', NULL),  -- SATANÀS
    (4, 25, 7, 'asistio', NULL),  -- JEPÓ
    (4, 28, 8, 'asistio', NULL),  -- JOANAM
    (4, 29, 8, 'asistio', NULL),  -- JOANAM
    (4, 38, 10, 'asistio', NULL), -- VERGE MARIA
    (4, 48, 15, 'asistio', NULL), -- SANT GABRIEL
    (4, 49, 15, 'asistio', NULL), -- SANT GABRIEL
    (4, 50, 15, 'asistio', NULL); -- SANT GABRIEL


-- Verificar los registros introducidos.
-- WHERE permite consultar únicamente el ensayo 4.

SELECT *
FROM convocatorias_actores
WHERE id_ensayo = 4;


-- Comprobar el número total de convocatorias.
-- Resultado esperado: 8.

SELECT COUNT(*) AS total_convocados
FROM convocatorias_actores
WHERE id_ensayo = 4;


-- Comprobar la asistencia por estado.
-- GROUP BY agrupa los registros según su asistencia.
-- Resultado esperado: 8 asistio.

SELECT estado_asistencia, COUNT(*) AS total
FROM convocatorias_actores
WHERE id_ensayo = 4
GROUP BY estado_asistencia;


-- Comprobar la distribución por personaje.
-- JOIN permite obtener el nombre del personaje
-- a partir de su identificador.

SELECT p.nombre AS personaje,
       COUNT(*) AS total_convocados
FROM convocatorias_actores ca
JOIN personajes p
    ON ca.id_personaje = p.id_personaje
WHERE ca.id_ensayo = 4
GROUP BY p.id_personaje, p.nombre
ORDER BY p.id_personaje;

-- Comprobar los intérpretes convocados, mostrando
-- nombre completo, personaje, experiencia y asistencia.
--
-- Objetivo: identificar quién interpreta cada personaje
-- y verificar que todos son nuevos en el rol asignado.
--
-- JOIN con actores_personajes utiliza las dos columnas
-- de su clave primaria compuesta.
--
-- JOIN con personajes obtiene el nombre del personaje.
--
-- JOIN con participantes obtiene los datos del intérprete.
--
-- CONCAT_WS concatena nombre y apellidos con espacios
-- e ignora los valores NULL.
--
-- WHERE selecciona únicamente el ensayo especial.
--
-- ORDER BY ordena por personaje y participante.
--
-- Resultado esperado: 8 intérpretes sin experiencia
-- en el personaje asignado y todos con asistencia.

SELECT ca.id_participante,
       CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                 pa.apellido_2) AS interprete,
       p.nombre AS personaje,
       ap.experiencia,
       ca.estado_asistencia
FROM convocatorias_actores ca
JOIN actores_personajes ap
    ON ca.id_participante = ap.id_participante
    AND ca.id_personaje = ap.id_personaje
JOIN personajes p
    ON ca.id_personaje = p.id_personaje
JOIN participantes pa
    ON ca.id_participante = pa.id_participante
WHERE ca.id_ensayo = 4
ORDER BY ca.id_personaje, ca.id_participante;

-- Consultar los intérpretes disponibles para los ensayos.
-- CONCAT_WS muestra el nombre completo del participante.
-- JOIN relaciona intérpretes, personajes y experiencia.
-- ORDER BY prioriza los nuevos dentro de cada personaje.

SELECT ap.id_participante,
       CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                 pa.apellido_2) AS interprete,
       p.id_personaje,
       p.nombre AS personaje,
       ap.experiencia
FROM actores_personajes ap
JOIN participantes pa
    ON ap.id_participante = pa.id_participante
JOIN personajes p
    ON ap.id_personaje = p.id_personaje
ORDER BY p.id_personaje, ap.experiencia,
         ap.id_participante;

 -- ========================================================
-- 35 TABLA PREFERENCIAS_ENSAYOS
-- ========================================================

-- Registra los ensayos elegidos por cada intérprete
-- para cada uno de sus personajes.
--
-- Las preferencias no implican una convocatoria definitiva.
-- La decisión final corresponde a dirección.
--
-- La PK compuesta evita duplicar una misma solicitud.
--
-- La FK compuesta garantiza que el intérprete
-- tiene asignado el personaje seleccionado.
--
-- No se limita el número de intérpretes por personaje.

CREATE TABLE preferencias_ensayos (
    id_ensayo INT,
    id_participante INT,
    id_personaje INT,

    PRIMARY KEY (
        id_ensayo,
        id_participante,
        id_personaje
    ),

    FOREIGN KEY (id_ensayo)
        REFERENCES ensayos(id_ensayo),

    FOREIGN KEY (id_participante, id_personaje)
        REFERENCES actores_personajes(
            id_participante, id_personaje
        )
);

-- Verificar la estructura de la tabla.
DESCRIBE preferencias_ensayos;

SHOW CREATE TABLE preferencias_ensayos;        

-- Consultar el calendario de ensayos.
-- Identificar los ensayos ordinarios y generales.
-- Comprobar las fechas de incorporación de las FÚRIES.
-- Excluir posteriormente el ensayo especial del 12/11.

SELECT id_ensayo,
       fecha,
       hora,
       tipo,
       observaciones
FROM ensayos
ORDER BY fecha, hora;

-- Contabilizar los intérpretes asignados a cada personaje.
-- Comprobar cuántos intérpretes tenemos disponibles
-- para planificar las preferencias y convocatorias.

SELECT p.id_personaje,
       p.nombre AS personaje,
       COUNT(ap.id_participante) AS total_interpretes
FROM personajes p
LEFT JOIN actores_personajes ap
    ON p.id_personaje = ap.id_personaje
GROUP BY p.id_personaje, p.nombre
ORDER BY p.id_personaje;

SELECT id_ensayo, fecha, tipo
FROM ensayos
WHERE id_ensayo IN (11, 12);

-- ========================================================
-- 36. INSERCIÓN DE PREFERENCIAS DE ENSAYOS
-- ========================================================

-- Simulación de disponibilidades de los intérpretes.
-- CROSS JOIN combina las asignaciones de personajes
-- con los ensayos disponibles.
--
-- Se excluye el ensayo especial del 12 de noviembre.
-- Las FÚRIES se incorporan a partir del 3 de diciembre.
-- Los ANGELETS únicamente participan en generales.
-- Los técnicos no registran preferencias.
--
-- MOD permite distribuir las preferencias de forma
-- variada y reproducible, sin introducirlas manualmente.

INSERT INTO preferencias_ensayos (
    id_ensayo,
    id_participante,
    id_personaje
)
SELECT e.id_ensayo,
       ap.id_participante,
       ap.id_personaje
FROM actores_personajes ap
CROSS JOIN ensayos e
WHERE e.id_ensayo <> 4
AND (
    -- Resto de personajes: ensayos ordinarios.
    (
        ap.id_personaje NOT BETWEEN 16 AND 23
        AND e.tipo = 'Ordinario'
        AND MOD(ap.id_participante + e.id_ensayo, 3) <> 0
    )
    OR
    -- FÚRIES: últimos ensayos ordinarios.
    (
        ap.id_personaje BETWEEN 16 AND 22
        AND e.tipo = 'Ordinario'
        AND e.fecha >= '2026-12-03'
    )
    OR
    -- Todos los personajes: ensayos generales.
    (
        e.tipo = 'General'
        AND MOD(ap.id_participante + e.id_ensayo, 2) = 0
    )
);

SELECT COUNT(*) AS total_preferencias
FROM preferencias_ensayos;

-- Mostrar las preferencias de cada intérprete y personaje.
-- COUNT(DISTINCT ...) contabiliza ensayos diferentes.
-- CASE permite separar ordinarios y generales.
-- LEFT JOIN incluye intérpretes sin preferencias.

SELECT CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                 pa.apellido_2) AS interprete,
       p.nombre AS personaje,
       COUNT(DISTINCT CASE
           WHEN e.tipo = 'Ordinario'
           THEN e.id_ensayo
       END) AS ordinarios,
       COUNT(DISTINCT CASE
           WHEN e.tipo = 'General'
           THEN e.id_ensayo
       END) AS generales
FROM actores_personajes ap
JOIN participantes pa
    ON ap.id_participante = pa.id_participante
JOIN personajes p
    ON ap.id_personaje = p.id_personaje
LEFT JOIN preferencias_ensayos pe
    ON ap.id_participante = pe.id_participante
    AND ap.id_personaje = pe.id_personaje
LEFT JOIN ensayos e
    ON pe.id_ensayo = e.id_ensayo
GROUP BY ap.id_participante, ap.id_personaje,
         pa.nombre, pa.apellido_1, pa.apellido_2,
         p.nombre
ORDER BY p.nombre, interprete;

-- Detectar preferencias insuficientes por personaje.
-- FÚRIES y ANGELETS quedan exentos del mínimo ordinario.

SELECT CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                 pa.apellido_2) AS interprete,
       p.nombre AS personaje,
       COUNT(DISTINCT CASE
           WHEN e.tipo = 'Ordinario'
           THEN e.id_ensayo
       END) AS ordinarios,
       COUNT(DISTINCT CASE
           WHEN e.tipo = 'General'
           THEN e.id_ensayo
       END) AS generales
FROM actores_personajes ap
JOIN participantes pa
    ON ap.id_participante = pa.id_participante
JOIN personajes p
    ON ap.id_personaje = p.id_personaje
LEFT JOIN preferencias_ensayos pe
    ON ap.id_participante = pe.id_participante
    AND ap.id_personaje = pe.id_personaje
LEFT JOIN ensayos e
    ON pe.id_ensayo = e.id_ensayo
GROUP BY ap.id_participante, ap.id_personaje,
         pa.nombre, pa.apellido_1, pa.apellido_2,
         p.nombre
HAVING generales < 1
    OR (ap.id_personaje NOT BETWEEN 16 AND 23
        AND ordinarios < 3);

 USE pastorets_2026;

-- Contabilizar los intérpretes disponibles
-- para cada personaje en cada ensayo.
-- Esta consulta ayudará a dirección a organizar
-- las convocatorias definitivas.

SELECT e.id_ensayo,
       e.fecha,
       e.tipo,
       p.nombre AS personaje,
       COUNT(pe.id_participante) AS disponibles
FROM preferencias_ensayos pe
JOIN ensayos e
    ON pe.id_ensayo = e.id_ensayo
JOIN personajes p
    ON pe.id_personaje = p.id_personaje
GROUP BY e.id_ensayo, e.fecha, e.tipo,
         p.id_personaje, p.nombre
ORDER BY e.fecha, p.id_personaje;

-- Detectar personajes sin disponibilidad.
-- CROSS JOIN genera todas las combinaciones posibles.
-- LEFT JOIN conserva las combinaciones sin preferencias.
-- HAVING filtra aquellas que tienen cero candidatos.
-- Se respetan las excepciones de FÚRIES y ANGELETS.

SELECT e.id_ensayo,
       e.fecha,
       p.nombre AS personaje,
       COUNT(pe.id_participante) AS disponibles
FROM ensayos e
CROSS JOIN personajes p
LEFT JOIN preferencias_ensayos pe
    ON e.id_ensayo = pe.id_ensayo
    AND p.id_personaje = pe.id_personaje
WHERE e.id_ensayo <> 4
AND (
    e.tipo = 'General'
    OR (
        e.tipo = 'Ordinario'
        AND (
            p.id_personaje BETWEEN 1 AND 15
            OR (
                p.id_personaje BETWEEN 16 AND 22
                AND e.fecha >= '2026-12-03'
            )
        )
    )
)
GROUP BY e.id_ensayo, e.fecha,
         p.id_personaje, p.nombre
HAVING disponibles = 0
ORDER BY e.fecha, p.id_personaje;

-- ========================================================
-- 37. TABLA ESCENAS_PERSONAJES
-- ========================================================

-- Relación N:M entre escenas y personajes.
-- Permite identificar los personajes que intervienen
-- en cada escena y planificar las convocatorias.
--
-- La PK compuesta evita duplicar un personaje
-- dentro de una misma escena.
-- Las FK garantizan la integridad referencial.

CREATE TABLE escenas_personajes (
    id_escena INT,
    id_personaje INT,

    PRIMARY KEY (id_escena, id_personaje),

    FOREIGN KEY (id_escena)
        REFERENCES escenas(id_escena),

    FOREIGN KEY (id_personaje)
        REFERENCES personajes(id_personaje)
);

-- Verificar la estructura de la tabla.

DESCRIBE escenas_personajes;

SHOW CREATE TABLE escenas_personajes;

USE pastorets_2026;

SELECT COUNT(*) AS total_escenas_personajes
FROM pastorets_2026.escenas_personajes;

-- Inserción de personajes de las escenas 1 y 2.
-- La ÀVIA queda excluida porque su voz está grabada.

INSERT INTO escenas_personajes (
    id_escena,
    id_personaje
)
VALUES
    -- PRÒLEG
    (1, 1),
    (1, 2),

    -- QUANTS DIMONIS
    (2, 1),
    (2, 2),
    (2, 3),
    (2, 4),
    (2, 5),
    (2, 16),
    (2, 17),
    (2, 18),
    (2, 19),
    (2, 20),
    (2, 21),
    (2, 22);

SELECT COUNT(*) AS total_escenas_personajes
FROM escenas_personajes;

-- Inserción de personajes de las escenas 3, 4 y 5.

INSERT INTO escenas_personajes (
    id_escena,
    id_personaje
)
VALUES
    -- BATUA L'ASE
    (3, 1),
    (3, 2),
    (3, 6),

    -- ANEM AL TEMPLE
    (4, 8),
    (4, 7),
    (4, 9),
    (4, 1),
    (4, 2),
    (4, 3),
    (4, 5),

    -- EL CASAMENT
    (5, 10),
    (5, 13),
    (5, 1),
    (5, 2),
    (5, 11),
    (5, 7),
    (5, 8),
    (5, 6),
    (5, 9);

-- Comprobar el total acumulado.
SELECT COUNT(*) AS total_escenas_personajes
FROM escenas_personajes;

-- Verificar los personajes asignados a cada escena.
-- JOIN relaciona las tres tablas implicadas.
-- ORDER BY organiza los resultados por escena y personaje.

SELECT e.numero_escena,
       e.titulo AS escena,
       p.nombre AS personaje
FROM escenas_personajes ep
JOIN escenas e
    ON ep.id_escena = e.id_escena
JOIN personajes p
    ON ep.id_personaje = p.id_personaje
ORDER BY e.numero_escena, p.id_personaje;

-- Inserción de personajes de las escenas 6, 7, 8 y 9.
-- Fuente: libreto Pastorets, versión 2019.

INSERT INTO escenas_personajes (
    id_escena,
    id_personaje
)
VALUES
    -- L'IRA DE SATANÀS
    (6, 1),
    (6, 2),
    (6, 3),

    -- EL MAL D'EN GETSÉ
    (7, 1),
    (7, 2),
    (7, 3),
    (7, 5),
    (7, 6),
    (7, 7),
    (7, 8),
    (7, 9),
    (7, 10),
    (7, 11),
    (7, 12),
    (7, 14),
    (7, 16),
    (7, 17),
    (7, 18),
    (7, 19),
    (7, 20),
    (7, 21),
    (7, 22),

    -- LES TEMPTACIONS
    (8, 1),
    (8, 2),
    (8, 3),
    (8, 5),
    (8, 6),
    (8, 7),
    (8, 8),
    (8, 14),
    (8, 16),
    (8, 17),
    (8, 18),
    (8, 19),
    (8, 20),
    (8, 21),
    (8, 22),

    -- L'ANUNCIACIÓ
    (9, 10),
    (9, 15);

-- Comprobar el total acumulado.
SELECT COUNT(*) AS total_escenas_personajes
FROM escenas_personajes;

-- Inserción de personajes de las escenas 10, 11 y 12.
-- Fuente: libreto Pastorets, versión 2019.

INSERT INTO escenas_personajes (
    id_escena,
    id_personaje
)
VALUES
    -- ENTERREM LES UNCES
    (10, 1),
    (10, 2),
    (10, 3),
    (10, 4),
    (10, 16),
    (10, 17),
    (10, 18),
    (10, 19),
    (10, 20),
    (10, 21),
    (10, 22),

    -- INFERN
    (11, 1),
    (11, 2),
    (11, 3),
    (11, 4),
    (11, 5),
    (11, 16),
    (11, 17),
    (11, 18),
    (11, 19),
    (11, 20),
    (11, 21),
    (11, 22),

    -- ANEM A ENREDAR AL DIMONI
    (12, 1),
    (12, 2),
    (12, 3),
    (12, 12),
    (12, 14);

-- Comprobar el total acumulado.
SELECT COUNT(*) AS total_escenas_personajes
FROM escenas_personajes;

-- Completar los personajes de la escena 12.
-- ANEM A ENREDAR AL DIMONI.

INSERT INTO escenas_personajes (
    id_escena,
    id_personaje
)
VALUES
    (12, 6),  -- JEREMIES
    (12, 7),  -- JEPÓ
    (12, 8),  -- JOANAM
    (12, 9);  -- MARTA

-- Comprobar el total acumulado.
SELECT COUNT(*) AS total_escenas_personajes
FROM escenas_personajes;

-- Inserción de personajes de las escenas 13, 14, 15 y 16.
-- Fuente: libreto Pastorets, versión 2019.

INSERT INTO escenas_personajes (
    id_escena,
    id_personaje
)
VALUES
    -- BUSCANT POSADA
    (13, 10),
    (13, 11),

    -- SOPAR
    (14, 1),
    (14, 2),
    (14, 4),
    (14, 6),
    (14, 7),
    (14, 8),
    (14, 9),
    (14, 12),
    (14, 14),
    (14, 15),

    -- HEM PERDUT LA BATALLA
    (15, 3),
    (15, 4),
    (15, 5),
    (15, 16),
    (15, 17),
    (15, 18),
    (15, 19),
    (15, 20),
    (15, 21),
    (15, 22),

    -- NAIXAMENT
    (16, 1),
    (16, 2),
    (16, 6),
    (16, 7),
    (16, 8),
    (16, 9),
    (16, 10),
    (16, 11),
    (16, 12),
    (16, 14),
    (16, 23);

-- Comprobar el total acumulado.
SELECT COUNT(*) AS total_escenas_personajes
FROM escenas_personajes;

-- Verificar los personajes de las 16 escenas.

SELECT e.numero_escena,
       e.titulo AS escena,
       p.nombre AS personaje
FROM escenas_personajes ep
JOIN escenas e ON ep.id_escena = e.id_escena
JOIN personajes p ON ep.id_personaje = p.id_personaje
ORDER BY e.numero_escena, p.id_personaje;

-- Completar los personajes de la escena 16.
-- Sant Miquel y Sant Gabriel están presentes
-- junto al portal de Belén, sin intervención hablada.

INSERT INTO escenas_personajes (
    id_escena,
    id_personaje
)
VALUES
    (16, 5),   -- SANT MIQUEL
    (16, 15);  -- SANT GABRIEL

-- Comprobar el total definitivo.
SELECT COUNT(*) AS total_escenas_personajes
FROM escenas_personajes;

-- Comprobar las representaciones registradas.

SELECT *
FROM representaciones
ORDER BY fecha, hora;

SELECT COUNT(*) AS total_representaciones
FROM representaciones;

-- ========================================================
-- 38. INSERCIÓN DE REPRESENTACIONES
-- ========================================================
-- 13 representaciones reales y 2 matinales simuladas
-- para cumplir el mínimo de 15 registros del proyecto.
-- No se programa matinal el día de Sant Esteve.

INSERT INTO representaciones (
    fecha,
    hora,
    lugar,
    observaciones
)
VALUES
    ('2026-12-19', '10:00:00', 'CENTRE MORAL INSTRUCTIU DE GRÀCIA', 'MATINAL SIMULADA'),
    ('2026-12-19', '18:00:00', 'CENTRE MORAL INSTRUCTIU DE GRÀCIA', 'DIA DEL SOCI/A'),
    ('2026-12-20', '18:00:00', 'CENTRE MORAL INSTRUCTIU DE GRÀCIA', NULL),
    ('2026-12-21', '18:00:00', 'CENTRE MORAL INSTRUCTIU DE GRÀCIA', NULL),
    ('2026-12-22', '18:00:00', 'CENTRE MORAL INSTRUCTIU DE GRÀCIA', NULL),
    ('2026-12-23', '18:00:00', 'CENTRE MORAL INSTRUCTIU DE GRÀCIA', NULL),
    ('2026-12-26', '19:30:00', 'CENTRE MORAL INSTRUCTIU DE GRÀCIA', 'SANT ESTEVE'),
    ('2026-12-27', '18:00:00', 'CENTRE MORAL INSTRUCTIU DE GRÀCIA', NULL),
    ('2026-12-28', '18:00:00', 'CENTRE MORAL INSTRUCTIU DE GRÀCIA', NULL),
    ('2026-12-29', '18:00:00', 'CENTRE MORAL INSTRUCTIU DE GRÀCIA', NULL),
    ('2026-12-30', '18:00:00', 'CENTRE MORAL INSTRUCTIU DE GRÀCIA', NULL),
    ('2027-01-02', '10:00:00', 'CENTRE MORAL INSTRUCTIU DE GRÀCIA', 'MATINAL SIMULADA'),
    ('2027-01-02', '18:00:00', 'CENTRE MORAL INSTRUCTIU DE GRÀCIA', 'PATGES'),
    ('2027-01-03', '18:00:00', 'CENTRE MORAL INSTRUCTIU DE GRÀCIA', 'PATGES'),
    ('2027-01-04', '18:00:00', 'CENTRE MORAL INSTRUCTIU DE GRÀCIA', 'PATGES');

-- Verificar las representaciones.

SELECT *
FROM representaciones
ORDER BY fecha, hora;

-- Comprobar el total.

SELECT COUNT(*) AS total_representaciones
FROM representaciones;

-- ========================================================
-- 39. GENERACIÓN DE CONVOCATORIAS DE ACTORES
-- ========================================================
-- Consultar los intérpretes disponibles para los personajes
-- que intervienen en las escenas de cada ensayo.
-- DISTINCT evita repetir un intérprete y personaje
-- cuando participa en varias escenas del mismo ensayo.
-- Excepción de planificación:
-- Se permite convocar hasta dos intérpretes de LLUQUET
-- en un ensayo ordinario, alternando sus intervenciones.
-- Esta medida facilita el cumplimiento del mínimo
-- de tres ensayos ordinarios por intérprete.

SELECT DISTINCT
    e.id_ensayo,
    e.fecha,
    e.tipo,
    pa.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    ap.experiencia
FROM ensayos e
JOIN ensayos_escenas ee
    ON e.id_ensayo = ee.id_ensayo
JOIN escenas_personajes ep
    ON ee.id_escena = ep.id_escena
JOIN preferencias_ensayos pe
    ON e.id_ensayo = pe.id_ensayo
    AND ep.id_personaje = pe.id_personaje
JOIN actores_personajes ap
    ON pe.id_participante = ap.id_participante
    AND pe.id_personaje = ap.id_personaje
JOIN participantes pa
    ON ap.id_participante = pa.id_participante
JOIN personajes p
    ON ap.id_personaje = p.id_personaje
WHERE e.id_ensayo <> 4
ORDER BY e.fecha, p.nombre, interprete;

SELECT id_ensayo, fecha, hora, tipo
FROM ensayos
WHERE fecha >= '2026-12-07'
ORDER BY fecha, hora;

-- Comprobar disponibilidad de las Fúries
-- durante las dos últimas semanas.

SELECT e.id_ensayo,
       e.fecha,
       p.nombre AS personaje,
       COUNT(pe.id_participante) AS disponibles
FROM ensayos e
CROSS JOIN personajes p
LEFT JOIN preferencias_ensayos pe
    ON e.id_ensayo = pe.id_ensayo
    AND p.id_personaje = pe.id_personaje
WHERE e.fecha >= '2026-12-07'
    AND p.id_personaje BETWEEN 16 AND 22
GROUP BY e.id_ensayo, e.fecha, p.nombre
ORDER BY e.fecha, p.nombre;

-- Detectar personajes sin intérpretes disponibles.
-- Se excluye el ensayo especial del 12 de noviembre.
-- Las Fúries se incorporan a partir del 7 de diciembre.
-- Los Angelets solo participan en ensayos generales.

SELECT e.id_ensayo,
       e.fecha,
       p.nombre AS personaje,
       COUNT(DISTINCT pe.id_participante) AS disponibles
FROM ensayos e
JOIN ensayos_escenas ee
    ON e.id_ensayo = ee.id_ensayo
JOIN escenas_personajes ep
    ON ee.id_escena = ep.id_escena
JOIN personajes p
    ON ep.id_personaje = p.id_personaje
LEFT JOIN preferencias_ensayos pe
    ON e.id_ensayo = pe.id_ensayo
    AND p.id_personaje = pe.id_personaje
WHERE e.id_ensayo <> 4
    AND (
        p.id_personaje BETWEEN 1 AND 15
        OR (
            p.id_personaje BETWEEN 16 AND 22
            AND e.fecha >= '2026-12-07'
        )
        OR (
            p.id_personaje = 23
            AND e.tipo = 'General'
        )
    )
GROUP BY e.id_ensayo, e.fecha, p.id_personaje, p.nombre
HAVING disponibles = 0
ORDER BY e.fecha, p.nombre;

-- Comprobar la disponibilidad individual
-- para los personajes ordinarios.
-- Mínimo: 3 ensayos ordinarios y 1 general.

SELECT
    pa.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    GROUP_CONCAT(DISTINCT p.nombre
        ORDER BY p.nombre SEPARATOR ', ') AS personajes,
    COUNT(DISTINCT CASE
        WHEN e.tipo = 'Ordinario'
        THEN e.id_ensayo
    END) AS ordinarios,
    COUNT(DISTINCT CASE
        WHEN e.tipo = 'General'
        THEN e.id_ensayo
    END) AS generales
FROM actores_personajes ap
JOIN participantes pa
    ON ap.id_participante = pa.id_participante
JOIN personajes p
    ON ap.id_personaje = p.id_personaje
LEFT JOIN preferencias_ensayos pe
    ON ap.id_participante = pe.id_participante
    AND ap.id_personaje = pe.id_personaje
LEFT JOIN ensayos e
    ON pe.id_ensayo = e.id_ensayo
WHERE ap.id_personaje BETWEEN 1 AND 15
GROUP BY pa.id_participante, interprete
HAVING ordinarios < 3 OR generales < 1
ORDER BY interprete;

-- Comprobar el número de intérpretes por personaje.

SELECT p.id_personaje,
       p.nombre AS personaje,
       COUNT(ap.id_participante) AS total_interpretes
FROM personajes p
LEFT JOIN actores_personajes ap
    ON p.id_personaje = ap.id_personaje
GROUP BY p.id_personaje, p.nombre
ORDER BY p.id_personaje;

USE pastorets_2026;

-- Comprobar los intérpretes con varios personajes.

SELECT
    pa.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    COUNT(ap.id_personaje) AS total_personajes,
    GROUP_CONCAT(p.nombre ORDER BY p.nombre
        SEPARATOR ', ') AS personajes
FROM actores_personajes ap
JOIN participantes pa
    ON ap.id_participante = pa.id_participante
JOIN personajes p
    ON ap.id_personaje = p.id_personaje
GROUP BY pa.id_participante, interprete
HAVING total_personajes > 1
ORDER BY total_personajes DESC, interprete;

-- Detectar intérpretes con un único personaje
-- sujeto a la restricción de un actor por ensayo.

SELECT
    p.nombre AS personaje,
    COUNT(*) AS interpretes_exclusivos
FROM (
    SELECT id_participante,
           MIN(id_personaje) AS id_personaje
    FROM actores_personajes
    GROUP BY id_participante
    HAVING COUNT(*) = 1
) AS exclusivos
JOIN personajes p
    ON exclusivos.id_personaje = p.id_personaje
WHERE p.id_personaje IN (1, 2, 3, 4, 9, 12, 13)
GROUP BY p.id_personaje, p.nombre
ORDER BY p.id_personaje;

-- Propuesta de convocatorias para LLUQUET.
-- Máximo dos intérpretes por ensayo ordinario
-- y uno por ensayo general.
-- Se excluye el ensayo especial.

WITH candidatos AS (
    SELECT DISTINCT
        e.id_ensayo,
        e.fecha,
        e.tipo,
        pe.id_participante,
        pe.id_personaje
    FROM preferencias_ensayos pe
    JOIN ensayos e
        ON pe.id_ensayo = e.id_ensayo
    JOIN ensayos_escenas ee
        ON e.id_ensayo = ee.id_ensayo
    JOIN escenas_personajes ep
        ON ee.id_escena = ep.id_escena
        AND pe.id_personaje = ep.id_personaje
    WHERE pe.id_personaje = 1
        AND e.id_ensayo <> 4
),
rotacion AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY id_ensayo
            ORDER BY MOD(id_participante + id_ensayo, 5),
                     id_participante
        ) AS posicion
    FROM candidatos
)
SELECT
    r.id_ensayo,
    r.fecha,
    r.tipo,
    r.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    r.posicion
FROM rotacion r
JOIN participantes pa
    ON r.id_participante = pa.id_participante
JOIN personajes p
    ON r.id_personaje = p.id_personaje
WHERE r.posicion <= CASE
    WHEN r.tipo = 'Ordinario' THEN 2
    ELSE 1
END
ORDER BY r.fecha, r.posicion;


-- Verificar la distribución individual de LLUQUET.

WITH candidatos AS (
    SELECT DISTINCT
        e.id_ensayo,
        e.fecha,
        e.tipo,
        pe.id_participante,
        pe.id_personaje
    FROM preferencias_ensayos pe
    JOIN ensayos e
        ON pe.id_ensayo = e.id_ensayo
    JOIN ensayos_escenas ee
        ON e.id_ensayo = ee.id_ensayo
    JOIN escenas_personajes ep
        ON ee.id_escena = ep.id_escena
        AND pe.id_personaje = ep.id_personaje
    WHERE pe.id_personaje = 1
        AND e.id_ensayo <> 4
),
rotacion AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY id_ensayo
            ORDER BY MOD(id_participante + id_ensayo, 5),
                     id_participante
        ) AS posicion
    FROM candidatos
)
SELECT
    pa.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    COUNT(CASE
        WHEN r.tipo = 'Ordinario' THEN 1
    END) AS ordinarios,
    COUNT(CASE
        WHEN r.tipo = 'General' THEN 1
    END) AS generales
FROM actores_personajes ap
JOIN participantes pa
    ON ap.id_participante = pa.id_participante
JOIN personajes p
    ON ap.id_personaje = p.id_personaje
LEFT JOIN rotacion r
    ON ap.id_participante = r.id_participante
    AND ap.id_personaje = r.id_personaje
    AND r.posicion <= CASE
        WHEN r.tipo = 'Ordinario' THEN 2
        ELSE 1
    END
WHERE ap.id_personaje = 1
GROUP BY pa.id_participante, interprete, p.nombre
ORDER BY interprete;

-- Comprobar la disponibilidad de Albert y Daniel
-- para los ensayos generales de LLUQUET.

SELECT
    e.id_ensayo,
    e.fecha,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje
FROM preferencias_ensayos pe
JOIN ensayos e
    ON pe.id_ensayo = e.id_ensayo
JOIN participantes pa
    ON pe.id_participante = pa.id_participante
JOIN personajes p
    ON pe.id_personaje = p.id_personaje
WHERE e.tipo = 'General'
    AND pe.id_personaje = 1
    AND pe.id_participante IN (1, 3)
ORDER BY e.fecha, interprete;

-- Identificar los generales asignados a Daniel.

WITH rotacion AS (
    SELECT
        pe.id_ensayo,
        e.fecha,
        pe.id_participante,
        ROW_NUMBER() OVER (
            PARTITION BY pe.id_ensayo
            ORDER BY MOD(pe.id_participante + pe.id_ensayo, 5),
                     pe.id_participante
        ) AS posicion
    FROM preferencias_ensayos pe
    JOIN ensayos e
        ON pe.id_ensayo = e.id_ensayo
    WHERE pe.id_personaje = 1
        AND e.tipo = 'General'
)
SELECT
    r.id_ensayo,
    r.fecha,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    'LLUQUET' AS personaje
FROM rotacion r
JOIN participantes pa
    ON r.id_participante = pa.id_participante
WHERE r.posicion = 1
    AND r.id_participante = 3
ORDER BY r.fecha;

-- Propuesta definitiva de convocatorias de LLUQUET.
-- Se prioriza a Albert en el general del 14/12
-- para garantizar el mínimo individual.

WITH candidatos AS (
    SELECT DISTINCT
        e.id_ensayo,
        e.fecha,
        e.tipo,
        pe.id_participante,
        pe.id_personaje
    FROM preferencias_ensayos pe
    JOIN ensayos e
        ON pe.id_ensayo = e.id_ensayo
    JOIN ensayos_escenas ee
        ON e.id_ensayo = ee.id_ensayo
    JOIN escenas_personajes ep
        ON ee.id_escena = ep.id_escena
        AND pe.id_personaje = ep.id_personaje
    WHERE pe.id_personaje = 1
        AND e.id_ensayo <> 4
),
rotacion AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY id_ensayo
            ORDER BY CASE
                WHEN id_ensayo = 13
                    AND id_participante = 1 THEN 0
                ELSE 1
            END,
            MOD(id_participante + id_ensayo, 5),
            id_participante
        ) AS posicion
    FROM candidatos
)
SELECT
    r.id_ensayo,
    r.fecha,
    r.tipo,
    r.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje
FROM rotacion r
JOIN participantes pa
    ON r.id_participante = pa.id_participante
JOIN personajes p
    ON r.id_personaje = p.id_personaje
WHERE r.posicion <= CASE
    WHEN r.tipo = 'Ordinario' THEN 2
    ELSE 1
END
ORDER BY r.fecha, r.posicion;

-- Inserción de las 27 convocatorias de LLUQUET.
-- Simulación de asistencia a fecha 13/11/2026.
-- Los ensayos pasados se consideran asistidos.
-- Los futuros quedan como previstos.

INSERT INTO convocatorias_actores (
    id_ensayo,
    id_participante,
    id_personaje,
    estado_asistencia
)
WITH candidatos AS (
    SELECT DISTINCT
        e.id_ensayo,
        e.fecha,
        e.tipo,
        pe.id_participante,
        pe.id_personaje
    FROM preferencias_ensayos pe
    JOIN ensayos e
        ON pe.id_ensayo = e.id_ensayo
    JOIN ensayos_escenas ee
        ON e.id_ensayo = ee.id_ensayo
    JOIN escenas_personajes ep
        ON ee.id_escena = ep.id_escena
        AND pe.id_personaje = ep.id_personaje
    WHERE pe.id_personaje = 1
        AND e.id_ensayo <> 4
),
rotacion AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY id_ensayo
            ORDER BY CASE
                WHEN id_ensayo = 13
                    AND id_participante = 1 THEN 0
                ELSE 1
            END,
            MOD(id_participante + id_ensayo, 5),
            id_participante
        ) AS posicion
    FROM candidatos
)
SELECT
    id_ensayo,
    id_participante,
    id_personaje,
    CASE
        WHEN fecha < '2026-11-13' THEN 'asistio'
        ELSE 'prevista'
    END
FROM rotacion
WHERE posicion <= CASE
    WHEN tipo = 'Ordinario' THEN 2
    ELSE 1
END;

-- Comprobar las convocatorias insertadas.

SELECT COUNT(*) AS total_lluquet
FROM convocatorias_actores
WHERE id_personaje = 1;

-- Comprobar el total acumulado.

SELECT COUNT(*) AS total_convocatorias
FROM convocatorias_actores;

-- Propuesta de convocatorias para los personajes restantes.
-- Se excluye LLUQUET porque ya está planificado.
-- Se excluye el ensayo especial del 12/11.
-- Las FÚRIES participan durante las dos últimas semanas.
-- ANGELET participa únicamente en los generales.

WITH candidatos AS (
    SELECT DISTINCT
        e.id_ensayo,
        e.fecha,
        e.tipo,
        pe.id_participante,
        pe.id_personaje
    FROM preferencias_ensayos pe
    JOIN ensayos e
        ON pe.id_ensayo = e.id_ensayo
    JOIN ensayos_escenas ee
        ON e.id_ensayo = ee.id_ensayo
    JOIN escenas_personajes ep
        ON ee.id_escena = ep.id_escena
        AND pe.id_personaje = ep.id_personaje
    WHERE pe.id_personaje <> 1
        AND e.id_ensayo <> 4
        AND (
            pe.id_personaje BETWEEN 2 AND 15
            OR (
                pe.id_personaje BETWEEN 16 AND 22
                AND e.fecha >= '2026-12-07'
            )
            OR (
                pe.id_personaje = 23
                AND e.tipo = 'General'
            )
        )
),
rotacion AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY id_ensayo, id_personaje
            ORDER BY MOD(id_participante + id_ensayo, 7),
                     id_participante
        ) AS posicion
    FROM candidatos
)
SELECT
    r.id_ensayo,
    r.fecha,
    r.tipo,
    r.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    r.posicion
FROM rotacion r
JOIN participantes pa
    ON r.id_participante = pa.id_participante
JOIN personajes p
    ON r.id_personaje = p.id_personaje
WHERE r.posicion <= CASE
    WHEN r.id_personaje IN (
        2, 3, 4, 9, 12, 13,
        16, 17, 18, 19, 20, 21, 22
    ) THEN 1
    ELSE 3
END
ORDER BY r.fecha, p.nombre, r.posicion;

-- Crear una tabla temporal para revisar y ajustar
-- las convocatorias antes de su inserción definitiva.
-- Se priorizan los intérpretes sin experiencia.

DROP TEMPORARY TABLE IF EXISTS propuesta_convocatorias;

CREATE TEMPORARY TABLE propuesta_convocatorias AS
WITH candidatos AS (
    SELECT DISTINCT
        e.id_ensayo,
        e.fecha,
        e.tipo,
        pe.id_participante,
        pe.id_personaje,
        ap.experiencia
    FROM preferencias_ensayos pe
    JOIN actores_personajes ap
        ON pe.id_participante = ap.id_participante
        AND pe.id_personaje = ap.id_personaje
    JOIN ensayos e
        ON pe.id_ensayo = e.id_ensayo
    JOIN ensayos_escenas ee
        ON e.id_ensayo = ee.id_ensayo
    JOIN escenas_personajes ep
        ON ee.id_escena = ep.id_escena
        AND pe.id_personaje = ep.id_personaje
    WHERE pe.id_personaje <> 1
        AND e.id_ensayo <> 4
        AND (
            pe.id_personaje BETWEEN 2 AND 15
            OR (
                pe.id_personaje BETWEEN 16 AND 22
                AND e.fecha >= '2026-12-07'
            )
            OR (
                pe.id_personaje = 23
                AND e.tipo = 'General'
            )
        )
),
rotacion AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY id_ensayo, id_personaje
            ORDER BY experiencia ASC,
                     MOD(id_participante + id_ensayo, 7),
                     id_participante
        ) AS posicion
    FROM candidatos
)
SELECT
    id_ensayo,
    fecha,
    tipo,
    id_participante,
    id_personaje,
    posicion
FROM rotacion
WHERE posicion <= CASE
    WHEN id_personaje IN (
        2, 3, 4, 9, 12, 13,
        16, 17, 18, 19, 20, 21, 22
    ) THEN 1
    ELSE 3
END;

-- Comprobar el número de convocatorias propuestas.

SELECT COUNT(*) AS total_propuestas
FROM propuesta_convocatorias;


-- Verificar los mínimos individuales de ensayos.
-- Se excluyen los intérpretes exclusivamente
-- de FÚRIES y ANGELETS.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM propuesta_convocatorias
)
SELECT
    pa.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    GROUP_CONCAT(DISTINCT p.nombre
        ORDER BY p.nombre SEPARATOR ', ') AS personajes,
    COUNT(DISTINCT CASE
        WHEN e.tipo = 'Ordinario'
        THEN e.id_ensayo
    END) AS ordinarios,
    COUNT(DISTINCT CASE
        WHEN e.tipo = 'General'
        THEN e.id_ensayo
    END) AS generales
FROM participantes pa
JOIN actores_personajes ap
    ON pa.id_participante = ap.id_participante
JOIN personajes p
    ON ap.id_personaje = p.id_personaje
LEFT JOIN todas_convocatorias tc
    ON pa.id_participante = tc.id_participante
LEFT JOIN ensayos e
    ON tc.id_ensayo = e.id_ensayo
GROUP BY pa.id_participante, interprete
HAVING MIN(ap.id_personaje) <= 15
    AND (ordinarios < 3 OR generales < 1)
ORDER BY interprete;

-- Comprobar la distribución de LLUCIFER
-- después de priorizar la falta de experiencia.

SELECT
    pc.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    ap.experiencia,
    COUNT(*) AS convocatorias
FROM propuesta_convocatorias pc
JOIN participantes pa
    ON pc.id_participante = pa.id_participante
JOIN personajes p
    ON pc.id_personaje = p.id_personaje
JOIN actores_personajes ap
    ON pc.id_participante = ap.id_participante
    AND pc.id_personaje = ap.id_personaje
WHERE pc.id_personaje = 4
GROUP BY pc.id_participante, interprete,
         p.nombre, ap.experiencia
ORDER BY ap.experiencia, interprete;

-- Comprobar la experiencia de los intérpretes
-- que necesitan ajustar sus convocatorias.

SELECT
    pa.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    ap.experiencia
FROM actores_personajes ap
JOIN participantes pa
    ON ap.id_participante = pa.id_participante
JOIN personajes p
    ON ap.id_personaje = p.id_personaje
WHERE pa.id_participante IN (
    17, 14, 43, 46, 12, 9, 16, 34, 15, 45
)
ORDER BY ap.experiencia, personaje, interprete;

-- Comprobar la distribución de LLUCIFER
-- después de priorizar la falta de experiencia.

SELECT
    pc.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    ap.experiencia,
    COUNT(*) AS convocatorias
FROM propuesta_convocatorias pc
JOIN participantes pa
    ON pc.id_participante = pa.id_participante
JOIN personajes p
    ON pc.id_personaje = p.id_personaje
JOIN actores_personajes ap
    ON pc.id_participante = ap.id_participante
    AND pc.id_personaje = ap.id_personaje
WHERE pc.id_personaje = 4
GROUP BY pc.id_participante, interprete,
         p.nombre, ap.experiencia
ORDER BY ap.experiencia, interprete;

-- Comprobar la disponibilidad de Lluís como LLUCIFER.

SELECT
    e.id_ensayo,
    e.fecha,
    e.tipo,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje
FROM preferencias_ensayos pe
JOIN ensayos e
    ON pe.id_ensayo = e.id_ensayo
JOIN participantes pa
    ON pe.id_participante = pa.id_participante
JOIN personajes p
    ON pe.id_personaje = p.id_personaje
WHERE pe.id_participante = 16
    AND pe.id_personaje = 4
    AND e.id_ensayo <> 4
    AND EXISTS (
        SELECT 1
        FROM ensayos_escenas ee
        JOIN escenas_personajes ep
            ON ee.id_escena = ep.id_escena
        WHERE ee.id_ensayo = e.id_ensayo
            AND ep.id_personaje = pe.id_personaje
    )
ORDER BY e.fecha;

-- Revisar posibles cambios de convocatoria para LLUCIFER.

SELECT
    pc.id_ensayo,
    pc.fecha,
    pc.tipo,
    pc.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    ap.experiencia
FROM propuesta_convocatorias pc
JOIN participantes pa
    ON pc.id_participante = pa.id_participante
JOIN personajes p
    ON pc.id_personaje = p.id_personaje
JOIN actores_personajes ap
    ON pc.id_participante = ap.id_participante
    AND pc.id_personaje = ap.id_personaje
WHERE pc.id_personaje = 4
    AND pc.id_ensayo IN (6, 7, 9, 10, 12, 14, 16)
ORDER BY pc.fecha;

-- Reajustar las convocatorias de LLUCIFER.
-- Priorizar al intérprete sin experiencia
-- que todavía no alcanza los mínimos.

UPDATE propuesta_convocatorias
SET id_participante = 16
WHERE id_personaje = 4
    AND id_participante = 7
    AND id_ensayo IN (7, 9);

UPDATE propuesta_convocatorias
SET id_participante = 16
WHERE id_personaje = 4
    AND id_participante = 8
    AND id_ensayo = 14;

-- Buscar posibles reajustes para Anna (LLUCIFER).

SELECT
    e.id_ensayo,
    e.fecha,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete_actual,
    p.nombre AS personaje,
    ap.experiencia
FROM preferencias_ensayos pe
JOIN ensayos e
    ON pe.id_ensayo = e.id_ensayo
JOIN propuesta_convocatorias pc
    ON pe.id_ensayo = pc.id_ensayo
    AND pe.id_personaje = pc.id_personaje
JOIN participantes pa
    ON pc.id_participante = pa.id_participante
JOIN personajes p
    ON pc.id_personaje = p.id_personaje
JOIN actores_personajes ap
    ON pc.id_participante = ap.id_participante
    AND pc.id_personaje = ap.id_personaje
WHERE pe.id_participante = 17
    AND pe.id_personaje = 4
    AND pc.id_participante <> 17
    AND e.tipo = 'Ordinario'
    AND e.fecha >= '2026-11-13'
ORDER BY ap.experiencia DESC, e.fecha;

-- Comprobar los mínimos de Martí antes de reasignar.

SELECT
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    SUM(pc.tipo = 'Ordinario') AS ordinarios,
    SUM(pc.tipo = 'General') AS generales
FROM propuesta_convocatorias pc
JOIN participantes pa
    ON pc.id_participante = pa.id_participante
JOIN personajes p
    ON pc.id_personaje = p.id_personaje
WHERE pc.id_participante = 8
    AND pc.id_personaje = 4
GROUP BY interprete, personaje;

-- Buscar un ensayo alternativo para Martí.

SELECT
    e.id_ensayo,
    e.fecha,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete_actual,
    p.nombre AS personaje,
    ap.experiencia
FROM preferencias_ensayos pe
JOIN ensayos e
    ON pe.id_ensayo = e.id_ensayo
JOIN propuesta_convocatorias pc
    ON pe.id_ensayo = pc.id_ensayo
    AND pe.id_personaje = pc.id_personaje
JOIN participantes pa
    ON pc.id_participante = pa.id_participante
JOIN personajes p
    ON pc.id_personaje = p.id_personaje
JOIN actores_personajes ap
    ON pc.id_participante = ap.id_participante
    AND pc.id_personaje = ap.id_personaje
WHERE pe.id_participante = 8
    AND pe.id_personaje = 4
    AND pc.id_participante <> 8
    AND ap.experiencia = TRUE
    AND e.tipo = 'Ordinario'
    AND e.fecha >= '2026-11-13'
ORDER BY e.fecha;

-- Buscar ensayos ordinarios disponibles para Anna
-- en los que LLUCIFER todavía no esté convocado.

SELECT DISTINCT
    e.id_ensayo,
    e.fecha,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje
FROM preferencias_ensayos pe
JOIN ensayos e
    ON pe.id_ensayo = e.id_ensayo
JOIN participantes pa
    ON pe.id_participante = pa.id_participante
JOIN personajes p
    ON pe.id_personaje = p.id_personaje
JOIN ensayos_escenas ee
    ON e.id_ensayo = ee.id_ensayo
JOIN escenas_personajes ep
    ON ee.id_escena = ep.id_escena
    AND pe.id_personaje = ep.id_personaje
WHERE pe.id_participante = 17
    AND pe.id_personaje = 4
    AND e.tipo = 'Ordinario'
    AND e.fecha >= '2026-11-13'
    AND NOT EXISTS (
        SELECT 1
        FROM propuesta_convocatorias pc
        WHERE pc.id_ensayo = e.id_ensayo
            AND pc.id_personaje = 4
    )
ORDER BY e.fecha;

-- Excepción autorizada por dirección.
-- Anna y Martí ensayarán LLUCIFER por turnos
-- el 24/11/2026.
-- Se mantiene la convocatoria de Martí.

INSERT INTO propuesta_convocatorias (
    id_ensayo,
    fecha,
    tipo,
    id_participante,
    id_personaje,
    posicion
)
VALUES (
    6, '2026-11-24', 'Ordinario', 17, 4, 2
);

-- Comprobar el total de propuestas.

SELECT COUNT(*) AS total_propuestas
FROM propuesta_convocatorias;

-- Comprobar la distribución de convocatorias de SATANÀS.

SELECT
    pa.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    ap.experiencia,
    COUNT(DISTINCT CASE
        WHEN pc.tipo = 'Ordinario'
        THEN pc.id_ensayo
    END) AS ordinarios,
    COUNT(DISTINCT CASE
        WHEN pc.tipo = 'General'
        THEN pc.id_ensayo
    END) AS generales
FROM actores_personajes ap
JOIN participantes pa
    ON ap.id_participante = pa.id_participante
JOIN personajes p
    ON ap.id_personaje = p.id_personaje
LEFT JOIN propuesta_convocatorias pc
    ON ap.id_participante = pc.id_participante
    AND ap.id_personaje = pc.id_personaje
WHERE ap.id_personaje = 3
GROUP BY pa.id_participante, interprete,
         p.nombre, ap.experiencia
ORDER BY ap.experiencia, interprete;

-- Buscar ensayos futuros de Jordi que puedan
-- aprovechar Carles, Gerard o Miquel.

SELECT
    pc.id_ensayo,
    pc.fecha,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS candidato,
    p.nombre AS personaje
FROM propuesta_convocatorias pc
JOIN preferencias_ensayos pe
    ON pc.id_ensayo = pe.id_ensayo
    AND pc.id_personaje = pe.id_personaje
JOIN participantes pa
    ON pe.id_participante = pa.id_participante
JOIN personajes p
    ON pe.id_personaje = p.id_personaje
WHERE pc.id_personaje = 3
    AND pc.id_participante = 11
    AND pe.id_participante IN (12, 14, 15)
    AND pc.tipo = 'Ordinario'
    AND pc.fecha >= '2026-11-13'
ORDER BY pc.fecha, candidato;

-- Verificar posibles coincidencias de convocatorias.

SELECT
    pc.id_ensayo,
    pc.fecha,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje
FROM propuesta_convocatorias pc
JOIN participantes pa
    ON pc.id_participante = pa.id_participante
JOIN personajes p
    ON pc.id_personaje = p.id_personaje
WHERE (pc.id_ensayo = 6
       AND pc.id_participante = 14)
   OR (pc.id_ensayo = 11
       AND pc.id_participante = 15);

     -- Redistribuir dos ensayos ordinarios de SATANÀS.
-- Jordi conserva tres ensayos ordinarios.

UPDATE propuesta_convocatorias
SET id_participante = 14
WHERE id_ensayo = 6
    AND id_personaje = 3
    AND id_participante = 11;

UPDATE propuesta_convocatorias
SET id_participante = 15
WHERE id_ensayo = 11
    AND id_personaje = 3
    AND id_participante = 11;  

-- Buscar disponibilidad adicional de los tres
-- intérpretes de SATANÀS pendientes.

SELECT
    e.id_ensayo,
    e.fecha,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje
FROM preferencias_ensayos pe
JOIN ensayos e
    ON pe.id_ensayo = e.id_ensayo
JOIN participantes pa
    ON pe.id_participante = pa.id_participante
JOIN personajes p
    ON pe.id_personaje = p.id_personaje
LEFT JOIN propuesta_convocatorias pc
    ON pe.id_ensayo = pc.id_ensayo
    AND pe.id_participante = pc.id_participante
WHERE pe.id_participante IN (12, 14, 15)
    AND pe.id_personaje = 3
    AND e.tipo = 'Ordinario'
    AND e.fecha >= '2026-11-13'
    AND pc.id_participante IS NULL
    AND EXISTS (
        SELECT 1
        FROM ensayos_escenas ee
        JOIN escenas_personajes ep
            ON ee.id_escena = ep.id_escena
        WHERE ee.id_ensayo = e.id_ensayo
            AND ep.id_personaje = pe.id_personaje
    )
ORDER BY interprete, e.fecha;

-- Guardar una copia persistente de las convocatorias
-- propuestas antes de continuar con los ajustes.

CREATE TABLE respaldo_propuesta_convocatorias AS
SELECT *
FROM propuesta_convocatorias;

SELECT COUNT(*) AS total_respaldo
FROM respaldo_propuesta_convocatorias;

-- Comprobar las convocatorias actuales de SATANÀS
-- antes de añadir las tres excepciones autorizadas.

SELECT
    pc.id_ensayo,
    pc.fecha,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    ap.experiencia
FROM propuesta_convocatorias pc
JOIN participantes pa
    ON pc.id_participante = pa.id_participante
JOIN personajes p
    ON pc.id_personaje = p.id_personaje
JOIN actores_personajes ap
    ON pc.id_participante = ap.id_participante
    AND pc.id_personaje = ap.id_personaje
WHERE pc.id_personaje = 3
    AND pc.id_ensayo IN (5, 7, 8)
ORDER BY pc.fecha;

-- Excepciones autorizadas por dirección.
-- Dos intérpretes de SATANÀS en el mismo ensayo.

INSERT INTO propuesta_convocatorias (
    id_ensayo,
    fecha,
    tipo,
    id_participante,
    id_personaje,
    posicion
)
VALUES
    (5, '2026-11-19', 'Ordinario', 14, 3, 2),
    (7, '2026-11-26', 'Ordinario', 12, 3, 2),
    (8, '2026-11-27', 'Ordinario', 15, 3, 2);

    SELECT COUNT(*) AS total_propuestas
FROM propuesta_convocatorias;

-- Actualizar la copia persistente con las nuevas propuestas.

START TRANSACTION;

DELETE FROM respaldo_propuesta_convocatorias
WHERE id_ensayo IN (5, 7, 8)
    AND id_personaje = 3;

INSERT INTO respaldo_propuesta_convocatorias
SELECT *
FROM propuesta_convocatorias
WHERE id_ensayo IN (5, 7, 8)
    AND id_personaje = 3;

COMMIT;

SELECT COUNT(*) AS total_respaldo
FROM respaldo_propuesta_convocatorias;

-- Comprobar la distribución de ROVELLÓ.

SELECT
    pa.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    ap.experiencia,
    COUNT(DISTINCT CASE
        WHEN pc.tipo = 'Ordinario'
        THEN pc.id_ensayo
    END) AS ordinarios,
    COUNT(DISTINCT CASE
        WHEN pc.tipo = 'General'
        THEN pc.id_ensayo
    END) AS generales
FROM actores_personajes ap
JOIN participantes pa
    ON ap.id_participante = pa.id_participante
JOIN personajes p
    ON ap.id_personaje = p.id_personaje
LEFT JOIN propuesta_convocatorias pc
    ON ap.id_participante = pc.id_participante
    AND ap.id_personaje = pc.id_personaje
WHERE ap.id_personaje = 2
GROUP BY pa.id_participante, interprete,
         p.nombre, ap.experiencia
ORDER BY ap.experiencia, interprete;

-- Buscar ensayos de Oriol que pueda realizar Joan.

SELECT
    pc.id_ensayo,
    pc.fecha,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete_actual,
    p.nombre AS personaje
FROM propuesta_convocatorias pc
JOIN preferencias_ensayos pe
    ON pc.id_ensayo = pe.id_ensayo
    AND pc.id_personaje = pe.id_personaje
JOIN participantes pa
    ON pc.id_participante = pa.id_participante
JOIN personajes p
    ON pc.id_personaje = p.id_personaje
WHERE pc.id_personaje = 2
    AND pc.id_participante = 6
    AND pe.id_participante = 9
    AND pc.tipo = 'Ordinario'
    AND pc.fecha >= '2026-11-13'
ORDER BY pc.fecha;

-- Comprobar si Joan ya está convocado
-- en alguno de los ensayos propuestos.

SELECT *
FROM propuesta_convocatorias
WHERE id_participante = 9
    AND id_ensayo IN (8, 10);

-- Ajustar las convocatorias de ROVELLÓ.
-- Joan sustituye a Oriol en los ensayos 8 y 10.

UPDATE propuesta_convocatorias
SET id_participante = 9
WHERE id_personaje = 2
    AND id_participante = 6
    AND id_ensayo IN (8, 10);

-- Actualizar también el respaldo permanente.

UPDATE respaldo_propuesta_convocatorias
SET id_participante = 9
WHERE id_personaje = 2
    AND id_participante = 6
    AND id_ensayo IN (8, 10);

COMMIT;

-- Comprobar la distribución de MARTA.

SELECT
    pa.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    ap.experiencia,
    COUNT(DISTINCT CASE
        WHEN pc.tipo = 'Ordinario'
        THEN pc.id_ensayo
    END) AS ordinarios,
    COUNT(DISTINCT CASE
        WHEN pc.tipo = 'General'
        THEN pc.id_ensayo
    END) AS generales
FROM actores_personajes ap
JOIN participantes pa
    ON ap.id_participante = pa.id_participante
JOIN personajes p
    ON ap.id_personaje = p.id_personaje
LEFT JOIN propuesta_convocatorias pc
    ON ap.id_participante = pc.id_participante
    AND ap.id_personaje = pc.id_personaje
WHERE ap.id_personaje = 9
GROUP BY pa.id_participante, interprete,
         p.nombre, ap.experiencia
ORDER BY ap.experiencia, interprete;

-- Buscar posibles reasignaciones para Maria (MARTA).

SELECT
    pc.id_ensayo,
    pc.fecha,
    pc.tipo,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete_actual,
    p.nombre AS personaje
FROM propuesta_convocatorias pc
JOIN preferencias_ensayos pe
    ON pc.id_ensayo = pe.id_ensayo
    AND pc.id_personaje = pe.id_personaje
JOIN participantes pa
    ON pc.id_participante = pa.id_participante
JOIN personajes p
    ON pc.id_personaje = p.id_personaje
WHERE pc.id_personaje = 9
    AND pe.id_participante = 34
    AND pc.fecha >= '2026-11-13'
    AND (
        (pc.id_participante = 32
         AND pc.tipo = 'Ordinario')
        OR
        (pc.id_participante = 33
         AND pc.tipo = 'General')
    )
ORDER BY pc.fecha;

-- Comprobar posibles coincidencias de Maria.

SELECT *
FROM propuesta_convocatorias
WHERE id_participante = 34
    AND id_ensayo IN (6, 12);

-- Ajustar las convocatorias de MARTA.
-- Maria sustituye a Elisabet en los ensayos 6 y 12.

UPDATE propuesta_convocatorias
SET id_participante = 34
WHERE id_personaje = 9
    AND id_participante = 32
    AND id_ensayo IN (6, 12);

-- Actualizar el respaldo permanente.

UPDATE respaldo_propuesta_convocatorias
SET id_participante = 34
WHERE id_personaje = 9
    AND id_participante = 32
    AND id_ensayo IN (6, 12);

COMMIT;    

-- Buscar un ensayo general para Maria (MARTA).

SELECT
    pc.id_ensayo,
    pc.fecha,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete_actual,
    p.nombre AS personaje
FROM propuesta_convocatorias pc
JOIN preferencias_ensayos pe
    ON pc.id_ensayo = pe.id_ensayo
    AND pc.id_personaje = pe.id_personaje
JOIN participantes pa
    ON pc.id_participante = pa.id_participante
JOIN personajes p
    ON pc.id_personaje = p.id_personaje
WHERE pc.id_personaje = 9
    AND pe.id_participante = 34
    AND pc.tipo = 'General'
ORDER BY pc.fecha;

-- Convocatoria doble excepcional de MARTA.
-- Maria comparte ensayo general con Elisabet
-- para alcanzar el mínimo individual de ensayos.

INSERT INTO propuesta_convocatorias
    (id_ensayo, fecha, tipo, id_participante,
     id_personaje, posicion)
VALUES
    (14, '2026-12-15', 'General', 34, 9, 2);

-- Comprobar el total de convocatorias propuestas.

SELECT COUNT(*) AS total_propuestas
FROM propuesta_convocatorias;

-- Detectar convocatorias duplicadas.

SELECT
    id_ensayo,
    id_participante,
    id_personaje,
    COUNT(*) AS repeticiones
FROM propuesta_convocatorias
GROUP BY id_ensayo, id_participante, id_personaje
HAVING COUNT(*) > 1;

-- Comprobar las convocatorias múltiples por personaje.

SELECT
    pc.id_ensayo,
    pc.fecha,
    p.nombre AS personaje,
    COUNT(*) AS total_interpretes
FROM propuesta_convocatorias pc
JOIN personajes p
    ON pc.id_personaje = p.id_personaje
WHERE pc.id_personaje IN (2, 3, 4, 9, 12, 13,
                          16, 17, 18, 19, 20, 21, 22)
GROUP BY pc.id_ensayo, pc.fecha, p.nombre
HAVING COUNT(*) > 1;

-- Revisar las convocatorias múltiples de SATANÀS.

SELECT
    pc.id_ensayo,
    pc.fecha,
    pc.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    ap.experiencia,
    pc.posicion
FROM propuesta_convocatorias pc
JOIN participantes pa
    ON pc.id_participante = pa.id_participante
JOIN actores_personajes ap
    ON pc.id_participante = ap.id_participante
    AND pc.id_personaje = ap.id_personaje
WHERE pc.id_personaje = 3
    AND pc.id_ensayo IN (5, 7, 8)
ORDER BY pc.id_ensayo, pc.posicion;

-- Verificar los mínimos individuales de SATANÀS.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM propuesta_convocatorias
)
SELECT
    pa.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
                   pa.apellido_2) AS interprete,
    COUNT(DISTINCT CASE
        WHEN e.tipo = 'Ordinario'
        THEN e.id_ensayo
    END) AS ordinarios,
    COUNT(DISTINCT CASE
        WHEN e.tipo = 'General'
        THEN e.id_ensayo
    END) AS generales
FROM participantes pa
JOIN actores_personajes ap
    ON pa.id_participante = ap.id_participante
LEFT JOIN todas_convocatorias tc
    ON pa.id_participante = tc.id_participante
LEFT JOIN ensayos e
    ON tc.id_ensayo = e.id_ensayo
WHERE ap.id_personaje = 3
GROUP BY pa.id_participante, interprete
ORDER BY interprete;

-- Error 1137: Can't reopen table.
-- Solución: utilizar una CTE con UNION
-- para evitar la reapertura de la tabla temporal.

WITH todas_convocatorias AS (
    SELECT
        id_ensayo,
        id_participante,
        id_personaje
    FROM propuesta_convocatorias

    UNION

    SELECT
        id_ensayo,
        id_participante,
        id_personaje
    FROM convocatorias_actores
)
SELECT
    tc.id_ensayo,
    e.fecha,
    actual.nombre AS interprete_actual,
    candidato.id_participante,
    CONCAT_WS(' ', candidato.nombre,
        candidato.apellido_1,
        candidato.apellido_2) AS candidato
FROM todas_convocatorias tc
JOIN ensayos e
    ON tc.id_ensayo = e.id_ensayo
JOIN preferencias_ensayos pe
    ON tc.id_ensayo = pe.id_ensayo
    AND tc.id_personaje = pe.id_personaje
JOIN participantes actual
    ON tc.id_participante = actual.id_participante
JOIN participantes candidato
    ON pe.id_participante = candidato.id_participante
WHERE tc.id_personaje = 3
    AND e.tipo = 'Ordinario'
    AND e.fecha >= '2026-11-13'
    AND tc.id_participante IN (11, 13)
    AND pe.id_participante IN (12, 14, 15)
    AND tc.id_ensayo NOT IN (5, 7, 8)
    AND NOT EXISTS (
        SELECT 1
        FROM todas_convocatorias otra
        WHERE otra.id_ensayo = tc.id_ensayo
            AND otra.id_participante = pe.id_participante
    )
ORDER BY e.fecha, candidato;

-- Buscar alternativas para SATANÀS.

SELECT
    pc.id_ensayo,
    pc.fecha,
    actual.nombre AS interprete_actual,
    candidato.id_participante,
    CONCAT_WS(' ', candidato.nombre,
        candidato.apellido_1,
        candidato.apellido_2) AS candidato
FROM propuesta_convocatorias pc
JOIN preferencias_ensayos pe
    ON pc.id_ensayo = pe.id_ensayo
    AND pc.id_personaje = pe.id_personaje
JOIN participantes actual
    ON pc.id_participante = actual.id_participante
JOIN participantes candidato
    ON pe.id_participante = candidato.id_participante
WHERE pc.id_personaje = 3
    AND pc.tipo = 'Ordinario'
    AND pc.fecha >= '2026-11-13'
    AND pc.id_participante IN (11, 13)
    AND pe.id_participante IN (12, 14, 15)
    AND pc.id_ensayo NOT IN (5, 7, 8)
    AND NOT EXISTS (
        SELECT 1
        FROM propuesta_convocatorias otra
        WHERE otra.id_ensayo = pc.id_ensayo
            AND otra.id_participante = pe.id_participante
    )
    AND NOT EXISTS (
        SELECT 1
        FROM convocatorias_actores ca
        WHERE ca.id_ensayo = pc.id_ensayo
            AND ca.id_participante = pe.id_participante
    )
ORDER BY pc.fecha, candidato;

-- Solución alternativa al error 1137.
-- Crear una copia temporal auxiliar.

DROP TEMPORARY TABLE IF EXISTS auxiliar_convocatorias;

CREATE TEMPORARY TABLE auxiliar_convocatorias AS
SELECT
    id_ensayo,
    id_participante,
    id_personaje
FROM propuesta_convocatorias;

-- Buscar alternativas para SATANÀS.

SELECT
    pc.id_ensayo,
    pc.fecha,
    actual.nombre AS interprete_actual,
    candidato.id_participante,
    CONCAT_WS(' ', candidato.nombre,
        candidato.apellido_1,
        candidato.apellido_2) AS candidato
FROM propuesta_convocatorias pc
JOIN preferencias_ensayos pe
    ON pc.id_ensayo = pe.id_ensayo
    AND pc.id_personaje = pe.id_personaje
JOIN participantes actual
    ON pc.id_participante = actual.id_participante
JOIN participantes candidato
    ON pe.id_participante = candidato.id_participante
WHERE pc.id_personaje = 3
    AND pc.tipo = 'Ordinario'
    AND pc.fecha >= '2026-11-13'
    AND pc.id_participante IN (11, 13)
    AND pe.id_participante IN (12, 14, 15)
    AND pc.id_ensayo NOT IN (5, 7, 8)
    AND NOT EXISTS (
        SELECT 1
        FROM auxiliar_convocatorias otra
        WHERE otra.id_ensayo = pc.id_ensayo
            AND otra.id_participante = pe.id_participante
    )
    AND NOT EXISTS (
        SELECT 1
        FROM convocatorias_actores ca
        WHERE ca.id_ensayo = pc.id_ensayo
            AND ca.id_participante = pe.id_participante
    )
ORDER BY pc.fecha, candidato;

-- Buscar alternativas para SATANÀS.
-- Permitir varios personajes por intérprete
-- en un mismo ensayo.

SELECT
    pc.id_ensayo,
    pc.fecha,
    actual.nombre AS interprete_actual,
    candidato.id_participante,
    CONCAT_WS(' ', candidato.nombre,
        candidato.apellido_1,
        candidato.apellido_2) AS candidato
FROM propuesta_convocatorias pc
JOIN preferencias_ensayos pe
    ON pc.id_ensayo = pe.id_ensayo
    AND pc.id_personaje = pe.id_personaje
JOIN participantes actual
    ON pc.id_participante = actual.id_participante
JOIN participantes candidato
    ON pe.id_participante = candidato.id_participante
WHERE pc.id_personaje = 3
    AND pc.tipo = 'Ordinario'
    AND pc.fecha >= '2026-11-13'
    AND pc.id_participante IN (11, 13)
    AND pe.id_participante IN (12, 14, 15)
    AND pc.id_ensayo NOT IN (5, 7, 8)
ORDER BY pc.fecha, candidato;

-- Ajuste definitivo de SATANÀS.
-- Ensayo 7: convocatoria doble excepcional
-- de Miquel y Gerard.

-- Carles sustituye a Jordi en el ensayo 12.

UPDATE propuesta_convocatorias
SET id_participante = 14
WHERE id_ensayo = 12
    AND id_personaje = 3
    AND id_participante = 11
LIMIT 1;

-- Retirar a Jordi del ensayo 5.

DELETE FROM propuesta_convocatorias
WHERE id_ensayo = 5
    AND id_personaje = 3
    AND id_participante = 11
LIMIT 1;

-- Retirar a Carles del ensayo 8.

DELETE FROM propuesta_convocatorias
WHERE id_ensayo = 8
    AND id_personaje = 3
    AND id_participante = 14
LIMIT 1;

-- Normalizar la posición de los intérpretes
-- que quedan solos en los ensayos 5 y 8.

UPDATE propuesta_convocatorias
SET posicion = 1
WHERE id_personaje = 3
    AND id_ensayo IN (5, 8)
LIMIT 2;

-- Comprobar el total de convocatorias.

SELECT COUNT(*) AS total_propuestas
FROM propuesta_convocatorias;

-- Verificar el resultado de los ajustes de SATANÀS.

SELECT
    pc.id_ensayo,
    pc.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    pc.posicion
FROM propuesta_convocatorias pc
JOIN participantes pa
    ON pc.id_participante = pa.id_participante
WHERE pc.id_personaje = 3
    AND pc.id_ensayo IN (5, 7, 8, 12)
ORDER BY pc.id_ensayo, pc.posicion;

-- Crear un respaldo permanente actualizado.
-- Conservar el respaldo anterior por seguridad.

CREATE TABLE respaldo_propuesta_convocatorias_v2 AS
SELECT
    id_ensayo,
    fecha,
    tipo,
    id_participante,
    id_personaje,
    posicion
FROM propuesta_convocatorias;

-- Verificar el nuevo respaldo.

SELECT COUNT(*) AS total_respaldo
FROM respaldo_propuesta_convocatorias_v2;

-- Revisar la distribución de GETSÉ y SIMEÓ.

SELECT
    pc.id_ensayo,
    pc.fecha,
    pc.tipo,
    pc.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    ap.experiencia
FROM propuesta_convocatorias pc
JOIN participantes pa
    ON pc.id_participante = pa.id_participante
JOIN personajes p
    ON pc.id_personaje = p.id_personaje
JOIN actores_personajes ap
    ON pc.id_participante = ap.id_participante
    AND pc.id_personaje = ap.id_personaje
WHERE pc.id_personaje IN (12, 13)
ORDER BY pc.fecha, p.nombre, interprete;

-- Consultar disponibilidad futura de GETSÉ y SIMEÓ.

SELECT
    e.id_ensayo,
    e.fecha,
    e.tipo,
    pa.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    GROUP_CONCAT(
        DISTINCT p.nombre
        ORDER BY p.nombre SEPARATOR ', '
    ) AS personajes
FROM preferencias_ensayos pe
JOIN ensayos e
    ON pe.id_ensayo = e.id_ensayo
JOIN participantes pa
    ON pe.id_participante = pa.id_participante
JOIN personajes p
    ON pe.id_personaje = p.id_personaje
WHERE pe.id_personaje IN (12, 13)
    AND e.fecha >= '2026-11-13'
GROUP BY e.id_ensayo, e.fecha, e.tipo,
         pa.id_participante, interprete
ORDER BY e.fecha, interprete;

-- Verificar los mínimos de Xavier
-- simulando la retirada de GETSÉ del ensayo 10.

WITH todas_convocatorias AS (
    SELECT
        id_ensayo,
        id_participante,
        id_personaje
    FROM convocatorias_actores

    UNION

    SELECT
        id_ensayo,
        id_participante,
        id_personaje
    FROM propuesta_convocatorias
    WHERE NOT (
        id_ensayo = 10
        AND id_participante = 18
        AND id_personaje = 12
    )
)
SELECT
    pa.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    COUNT(DISTINCT CASE
        WHEN e.tipo = 'Ordinario'
        THEN e.id_ensayo
    END) AS ordinarios,
    COUNT(DISTINCT CASE
        WHEN e.tipo = 'General'
        THEN e.id_ensayo
    END) AS generales
FROM todas_convocatorias tc
JOIN participantes pa
    ON tc.id_participante = pa.id_participante
JOIN ensayos e
    ON tc.id_ensayo = e.id_ensayo
WHERE tc.id_participante = 18
GROUP BY pa.id_participante, interprete;

-- Reorganizar GETSÉ y SIMEÓ.
-- Mantener el mismo intérprete para ambos personajes.

UPDATE propuesta_convocatorias
SET id_participante = CASE id_ensayo
    WHEN 7 THEN 46
    WHEN 10 THEN 43
    WHEN 13 THEN 45
    WHEN 14 THEN 44
END
WHERE id_personaje IN (12, 13)
    AND (
        (id_ensayo = 7 AND id_participante = 42)
        OR (id_ensayo = 10 AND id_participante = 18)
        OR (id_ensayo = 13 AND id_participante = 43)
        OR (id_ensayo = 14 AND id_participante = 42)
    )
LIMIT 7;

-- Comprobar los registros modificados.

SELECT ROW_COUNT() AS registros_modificados;

-- Convocatorias dobles excepcionales de GETSÉ y SIMEÓ.
-- Garantizar los mínimos individuales de ensayos.

INSERT INTO propuesta_convocatorias (
    id_ensayo,
    fecha,
    tipo,
    id_participante,
    id_personaje,
    posicion
)
VALUES
    (5, '2026-11-19', 'Ordinario', 45, 12, 2),
    (5, '2026-11-19', 'Ordinario', 45, 13, 2),
    (8, '2026-11-27', 'Ordinario', 45, 12, 2),
    (11, '2026-12-03', 'Ordinario', 44, 12, 2),
    (11, '2026-12-03', 'Ordinario', 44, 13, 2),
    (12, '2026-12-10', 'Ordinario', 46, 12, 2),
    (16, '2026-12-17', 'General', 46, 12, 2),
    (16, '2026-12-17', 'General', 46, 13, 2);

-- Comprobar el total de convocatorias propuestas.

SELECT COUNT(*) AS total_propuestas
FROM propuesta_convocatorias;

-- Verificación final de los mínimos individuales.
-- Mínimo: 3 ensayos ordinarios y 1 general.
-- Se excluyen los intérpretes exclusivamente
-- de FÚRIES y ANGELETS.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM propuesta_convocatorias
)
SELECT
    pa.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    GROUP_CONCAT(DISTINCT p.nombre
        ORDER BY p.nombre SEPARATOR ', ') AS personajes,
    COUNT(DISTINCT CASE
        WHEN e.tipo = 'Ordinario'
        THEN e.id_ensayo
    END) AS ordinarios,
    COUNT(DISTINCT CASE
        WHEN e.tipo = 'General'
        THEN e.id_ensayo
    END) AS generales
FROM participantes pa
JOIN actores_personajes ap
    ON pa.id_participante = ap.id_participante
JOIN personajes p
    ON ap.id_personaje = p.id_personaje
LEFT JOIN todas_convocatorias tc
    ON pa.id_participante = tc.id_participante
LEFT JOIN ensayos e
    ON tc.id_ensayo = e.id_ensayo
GROUP BY pa.id_participante, interprete
HAVING MIN(ap.id_personaje) <= 15
    AND (ordinarios < 3 OR generales < 1)
ORDER BY interprete;

-- Crear un respaldo actualizado de las convocatorias.
-- Conservamos el respaldo anterior por seguridad.

-- CREATE TABLE respaldo_propuesta_convocatorias_v2 AS
-- SELECT
--     id_ensayo,
--     fecha,
--     tipo,
--     id_participante,
--     id_personaje,
--     posicion
-- FROM propuesta_convocatorias;

-- Comprobar el total del nuevo respaldo.

SELECT COUNT(*) AS total_respaldo
FROM respaldo_propuesta_convocatorias_v2;

-- Crear el respaldo definitivo.
-- Conservar los respaldos anteriores.

CREATE TABLE respaldo_propuesta_convocatorias_final AS
SELECT
    id_ensayo,
    fecha,
    tipo,
    id_participante,
    id_personaje,
    posicion
FROM propuesta_convocatorias;

-- Verificar el total del respaldo definitivo.

SELECT COUNT(*) AS total_respaldo
FROM respaldo_propuesta_convocatorias_final;

-- Verificar la coincidencia exacta del respaldo.
-- Comparar todos los campos y sus repeticiones.

WITH comparacion AS (
    SELECT
        id_ensayo, fecha, tipo,
        id_participante, id_personaje, posicion,
        1 AS diferencia
    FROM propuesta_convocatorias

    UNION ALL

    SELECT
        id_ensayo, fecha, tipo,
        id_participante, id_personaje, posicion,
        -1 AS diferencia
    FROM respaldo_propuesta_convocatorias_final
)
SELECT
    id_ensayo, fecha, tipo,
    id_participante, id_personaje, posicion,
    SUM(diferencia) AS diferencia
FROM comparacion
GROUP BY
    id_ensayo, fecha, tipo,
    id_participante, id_personaje, posicion
HAVING SUM(diferencia) <> 0;

-- Consultar la planificación de ensayos.

SELECT
    rc.id_ensayo,
    rc.fecha,
    e.hora,
    rc.tipo,
    p.nombre AS personaje,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    rc.posicion

FROM respaldo_propuesta_convocatorias_final rc
JOIN participantes pa
    ON rc.id_participante = pa.id_participante
JOIN personajes p
    ON rc.id_personaje = p.id_personaje
JOIN ensayos e
    ON rc.id_ensayo = e.id_ensayo
ORDER BY rc.fecha, p.nombre, rc.posicion;

-- Consultar todas las convocatorias de actores.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM respaldo_propuesta_convocatorias_final
)
SELECT
    e.id_ensayo,
    e.fecha,
    e.hora,
    e.tipo,
    p.nombre AS personaje,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete
FROM todas_convocatorias tc
JOIN ensayos e
    ON tc.id_ensayo = e.id_ensayo
JOIN participantes pa
    ON tc.id_participante = pa.id_participante
JOIN personajes p
    ON tc.id_personaje = p.id_personaje
ORDER BY e.fecha, p.nombre, interprete;

USE pastorets_2026;

SELECT COUNT(*) AS total_respaldo
FROM respaldo_propuesta_convocatorias_final;

-- Recuperar la propuesta definitiva desde el respaldo permanente.

CREATE TEMPORARY TABLE IF NOT EXISTS propuesta_convocatorias AS
SELECT *
FROM respaldo_propuesta_convocatorias_final;

-- Verificar la recuperación.
SELECT COUNT(*) AS total_recuperado
FROM propuesta_convocatorias;

-- Comprobar duplicados en la propuesta de convocatorias.

SELECT 
    id_ensayo,
    id_participante,
    id_personaje,
    COUNT(*) AS repeticiones
FROM propuesta_convocatorias
GROUP BY id_ensayo, id_participante, id_personaje
HAVING COUNT(*) > 1;

-- Comprobar coincidencias entre las propuestas
-- y las convocatorias ya registradas.

SELECT
    p.id_ensayo,
    p.id_participante,
    p.id_personaje
FROM propuesta_convocatorias p
INNER JOIN convocatorias_actores c
    ON p.id_ensayo = c.id_ensayo
    AND p.id_participante = c.id_participante
    AND p.id_personaje = c.id_personaje;

-- Comprobar que los personajes convocados intervienen
-- en alguna de las escenas programadas para el ensayo.

SELECT
    p.id_ensayo,
    p.id_participante,
    p.id_personaje
FROM propuesta_convocatorias p
WHERE NOT EXISTS (
    SELECT 1
    FROM ensayos_escenas ee
    INNER JOIN escenas_personajes ep
        ON ee.id_escena = ep.id_escena
    WHERE ee.id_ensayo = p.id_ensayo
        AND ep.id_personaje = p.id_personaje
);


-- Comprobar que los intérpretes convocados
-- han indicado disponibilidad para ese ensayo y personaje.

SELECT
    p.id_ensayo,
    p.id_participante,
    p.id_personaje
FROM propuesta_convocatorias p
WHERE NOT EXISTS (
    SELECT 1
    FROM preferencias_ensayos pe
    WHERE pe.id_ensayo = p.id_ensayo
        AND pe.id_participante = p.id_participante
        AND pe.id_personaje = p.id_personaje
);

-- Detectar posibles incompatibilidades de personajes
-- dentro de una misma escena y ensayo.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM propuesta_convocatorias
)
SELECT
    tc.id_ensayo,
    tc.id_participante,
    ee.id_escena,
    COUNT(DISTINCT tc.id_personaje) AS total_personajes,
    GROUP_CONCAT(DISTINCT p.nombre SEPARATOR ', ') AS personajes
FROM todas_convocatorias tc
INNER JOIN ensayos_escenas ee
    ON tc.id_ensayo = ee.id_ensayo
INNER JOIN escenas_personajes ep
    ON ee.id_escena = ep.id_escena
    AND tc.id_personaje = ep.id_personaje
INNER JOIN personajes p
    ON tc.id_personaje = p.id_personaje
GROUP BY tc.id_ensayo, tc.id_participante, ee.id_escena
HAVING COUNT(DISTINCT tc.id_personaje) > 1;

-- Consultar las tablas de nuestra base de datos.
SHOW TABLES;

USE pastorets_2026;

-- TABLA INCOMPATIBILIDADES_PERSONAJES
-- Personajes incompatibles para un mismo
-- intérprete durante el mismo día.

CREATE TABLE incompatibilidades_personajes (
    id_personaje_1 INT NOT NULL,
    id_personaje_2 INT NOT NULL,
    motivo VARCHAR(255),
    PRIMARY KEY (id_personaje_1, id_personaje_2),
    FOREIGN KEY (id_personaje_1)
        REFERENCES personajes(id_personaje),
    FOREIGN KEY (id_personaje_2)
        REFERENCES personajes(id_personaje),
    CHECK (id_personaje_1 < id_personaje_2)
);

DESCRIBE incompatibilidades_personajes;

-- Registrar las incompatibilidades entre personajes.

INSERT INTO incompatibilidades_personajes (
    id_personaje_1,
    id_personaje_2,
    motivo
)
VALUES
    (2, 4, 'ROVELLÓ Y LLUCIFER'),
    (2, 14, 'ROVELLÓ E ISABELÓ'),
    (3, 6, 'SATANÀS Y JEREMIES');

 DESCRIBE incompatibilidades_personajes;

-- Verificar las incompatibilidades registradas.

SELECT
    p1.nombre AS personaje_1,
    p2.nombre AS personaje_2,
    i.motivo
FROM incompatibilidades_personajes i
INNER JOIN personajes p1
    ON i.id_personaje_1 = p1.id_personaje
INNER JOIN personajes p2
    ON i.id_personaje_2 = p2.id_personaje;


-- Detectar incompatibilidades entre personajes
-- asignados al mismo intérprete en la misma fecha.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM respaldo_propuesta_convocatorias_final
)
SELECT DISTINCT
    e1.fecha,
    c1.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    p1.nombre AS personaje_1,
    p2.nombre AS personaje_2
FROM todas_convocatorias c1
INNER JOIN todas_convocatorias c2
    ON c1.id_participante = c2.id_participante
INNER JOIN ensayos e1
    ON c1.id_ensayo = e1.id_ensayo
INNER JOIN ensayos e2
    ON c2.id_ensayo = e2.id_ensayo
    AND e1.fecha = e2.fecha
INNER JOIN incompatibilidades_personajes i
    ON c1.id_personaje = i.id_personaje_1
    AND c2.id_personaje = i.id_personaje_2
INNER JOIN participantes pa
    ON c1.id_participante = pa.id_participante
INNER JOIN personajes p1
    ON c1.id_personaje = p1.id_personaje
INNER JOIN personajes p2
    ON c2.id_personaje = p2.id_personaje
ORDER BY e1.fecha, interprete;

-- Consultar la planificación de los intérpretes
-- afectados por incompatibilidades.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM respaldo_propuesta_convocatorias_final
)
SELECT
    tc.id_ensayo,
    e.fecha,
    e.tipo,
    tc.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    p.nombre AS personaje
FROM todas_convocatorias tc
INNER JOIN ensayos e
    ON tc.id_ensayo = e.id_ensayo
INNER JOIN participantes pa
    ON tc.id_participante = pa.id_participante
INNER JOIN personajes p
    ON tc.id_personaje = p.id_personaje
WHERE tc.id_participante IN (7, 8, 10, 11, 13)
ORDER BY interprete, e.fecha, personaje;


-- Comprobar la cobertura de JEREMIES
-- antes de reorganizar las convocatorias de Arnau.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM respaldo_propuesta_convocatorias_final
)
SELECT
    tc.id_ensayo,
    e.fecha,
    tc.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete
FROM todas_convocatorias tc
INNER JOIN ensayos e
    ON tc.id_ensayo = e.id_ensayo
INNER JOIN participantes pa
    ON tc.id_participante = pa.id_participante
WHERE tc.id_personaje = 6
    AND tc.id_ensayo IN (1, 9, 15)
ORDER BY e.fecha, interprete;

-- Crear una copia de trabajo para corregir
-- las incompatibilidades de las convocatorias.

CREATE TABLE propuesta_convocatorias_revision AS
SELECT
    id_ensayo,
    fecha,
    tipo,
    id_participante,
    id_personaje,
    posicion
FROM respaldo_propuesta_convocatorias_final;

-- Verificar la copia de trabajo.

SELECT COUNT(*) AS total_revision
FROM propuesta_convocatorias_revision;

-- Verificar las convocatorias de Arnau
-- como JEREMIES que debemos retirar.

SELECT
    id_ensayo,
    fecha,
    tipo,
    id_participante,
    id_personaje
FROM propuesta_convocatorias_revision
WHERE id_participante = 13
    AND id_personaje = 6
    AND id_ensayo IN (1, 9, 15);

USE pastorets_2026;

SELECT COUNT(*) AS total_revision
FROM propuesta_convocatorias_revision;

-- Eliminar las convocatorias incompatibles de Arnau
-- como JEREMIES, conservando las de SATANÀS.

DELETE FROM propuesta_convocatorias_revision
WHERE id_participante = 13
    AND id_personaje = 6
    AND id_ensayo IN (1, 9, 15)
LIMIT 3;

-- Verificar el total después de la corrección.

SELECT COUNT(*) AS total_revision
FROM propuesta_convocatorias_revision;

-- Verificar las incompatibilidades pendientes
-- después de corregir las convocatorias de Arnau.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM propuesta_convocatorias_revision
)

SELECT DISTINCT
    e1.fecha,
    c1.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    p1.nombre AS personaje_1,
    p2.nombre AS personaje_2
FROM todas_convocatorias AS c1
INNER JOIN todas_convocatorias AS c2
    ON c1.id_participante = c2.id_participante
INNER JOIN ensayos AS e1
    ON c1.id_ensayo = e1.id_ensayo
INNER JOIN ensayos AS e2
    ON c2.id_ensayo = e2.id_ensayo
    AND e1.fecha = e2.fecha
INNER JOIN incompatibilidades_personajes AS i
    ON c1.id_personaje = i.id_personaje_1
    AND c2.id_personaje = i.id_personaje_2
INNER JOIN participantes AS pa
    ON c1.id_participante = pa.id_participante
INNER JOIN personajes AS p1
    ON c1.id_personaje = p1.id_personaje
INNER JOIN personajes AS p2
    ON c2.id_personaje = p2.id_personaje
ORDER BY e1.fecha, interprete;

-- Comprobar la cobertura de JEREMIES
-- antes de corregir las convocatorias de Jordi.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM propuesta_convocatorias_revision
)

SELECT
    tc.id_ensayo,
    e.fecha,
    tc.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete
FROM todas_convocatorias AS tc
INNER JOIN ensayos AS e
    ON tc.id_ensayo = e.id_ensayo
INNER JOIN participantes AS pa
    ON tc.id_participante = pa.id_participante
WHERE tc.id_personaje = 6
    AND tc.id_ensayo IN (3, 17)
ORDER BY e.fecha, interprete;

-- Verificar las convocatorias de Jordi
-- como JEREMIES que debemos retirar.

SELECT
    id_ensayo,
    fecha,
    tipo,
    id_participante,
    id_personaje
FROM propuesta_convocatorias_revision
WHERE id_participante = 11
    AND id_personaje = 6
    AND id_ensayo IN (3, 17);

-- Eliminar las convocatorias incompatibles de Jordi
-- como JEREMIES, conservando las de SATANÀS.

DELETE FROM propuesta_convocatorias_revision
WHERE id_participante = 11
    AND id_personaje = 6
    AND id_ensayo IN (3, 17)
LIMIT 2;

-- Verificar el total después de corregir
-- las incompatibilidades de Jordi.

SELECT COUNT(*) AS total_revision
FROM propuesta_convocatorias_revision;

-- Consultar los intérpretes convocados como
-- ROVELLÓ y LLUCIFER antes de corregir a Clàudia.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM propuesta_convocatorias_revision
)

SELECT
    tc.id_ensayo,
    e.fecha,
    tc.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    p.nombre AS personaje
FROM todas_convocatorias AS tc
INNER JOIN ensayos AS e
    ON tc.id_ensayo = e.id_ensayo
INNER JOIN participantes AS pa
    ON tc.id_participante = pa.id_participante
INNER JOIN personajes AS p
    ON tc.id_personaje = p.id_personaje
WHERE tc.id_personaje IN (2, 4)
    AND tc.id_ensayo IN (3, 15, 17)
ORDER BY e.fecha, personaje, interprete;

-- Buscar otros intérpretes disponibles
-- para ROVELLÓ y LLUCIFER.

SELECT
    pe.id_ensayo,
    e.fecha,
    pe.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    ap.experiencia
FROM preferencias_ensayos AS pe
INNER JOIN ensayos AS e
    ON pe.id_ensayo = e.id_ensayo
INNER JOIN participantes AS pa
    ON pe.id_participante = pa.id_participante
INNER JOIN personajes AS p
    ON pe.id_personaje = p.id_personaje
INNER JOIN actores_personajes AS ap
    ON pe.id_participante = ap.id_participante
    AND pe.id_personaje = ap.id_personaje
WHERE pe.id_personaje IN (2, 4)
    AND pe.id_ensayo IN (3, 15, 17)
    AND pe.id_participante <> 7
ORDER BY e.fecha, personaje, interprete;

-- Consultar las convocatorias actuales
-- de los posibles candidatos.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM propuesta_convocatorias_revision
)

SELECT
    tc.id_ensayo,
    e.fecha,
    tc.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    p.nombre AS personaje
FROM todas_convocatorias AS tc
INNER JOIN ensayos AS e
    ON tc.id_ensayo = e.id_ensayo
INNER JOIN participantes AS pa
    ON tc.id_participante = pa.id_participante
INNER JOIN personajes AS p
    ON tc.id_personaje = p.id_personaje
WHERE tc.id_participante IN (8, 9, 10, 16, 17)
    AND tc.id_ensayo IN (3, 15, 17)
ORDER BY e.fecha, interprete, personaje;

-- Verificar las convocatorias de Clàudia
-- que vamos a reasignar a otros intérpretes.

SELECT
    id_ensayo,
    fecha,
    tipo,
    id_participante,
    id_personaje
FROM propuesta_convocatorias_revision
WHERE id_participante = 7
    AND (
        (id_ensayo = 3 AND id_personaje = 4)
        OR (id_ensayo = 15 AND id_personaje = 2)
        OR (id_ensayo = 17 AND id_personaje = 4)
    );

-- Resolver las incompatibilidades de Clàudia
-- reasignando los personajes a otros intérpretes disponibles.

UPDATE propuesta_convocatorias_revision
SET id_participante = CASE
    WHEN id_ensayo = 3 THEN 16
    WHEN id_ensayo = 15 THEN 9
    WHEN id_ensayo = 17 THEN 17
END
WHERE id_participante = 7
    AND (
        (id_ensayo = 3 AND id_personaje = 4)
        OR (id_ensayo = 15 AND id_personaje = 2)
        OR (id_ensayo = 17 AND id_personaje = 4)
    )
LIMIT 3;

-- Buscar intérpretes disponibles para resolver
-- la incompatibilidad de Martí.

SELECT
    pe.id_ensayo,
    pe.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    ap.experiencia
FROM preferencias_ensayos AS pe
INNER JOIN participantes AS pa
    ON pe.id_participante = pa.id_participante
INNER JOIN personajes AS p
    ON pe.id_personaje = p.id_personaje
INNER JOIN actores_personajes AS ap
    ON pe.id_participante = ap.id_participante
    AND pe.id_personaje = ap.id_personaje
WHERE pe.id_ensayo = 6
    AND pe.id_personaje IN (2, 4)
    AND pe.id_participante <> 8
ORDER BY personaje, interprete;

-- Consultar las convocatorias actuales de los
-- candidatos para resolver la incompatibilidad de Martí.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM propuesta_convocatorias_revision
)

SELECT
    tc.id_ensayo,
    e.fecha,
    tc.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    p.nombre AS personaje
FROM todas_convocatorias AS tc
INNER JOIN ensayos AS e
    ON tc.id_ensayo = e.id_ensayo
INNER JOIN participantes AS pa
    ON tc.id_participante = pa.id_participante
INNER JOIN personajes AS p
    ON tc.id_personaje = p.id_personaje
WHERE tc.id_ensayo = 6
    AND tc.id_participante IN (7, 8, 10, 16, 17)
ORDER BY interprete, personaje;

-- Verificar la convocatoria de Martí como ROVELLÓ
-- que vamos a reasignar a Clàudia.

SELECT
    id_ensayo,
    fecha,
    tipo,
    id_participante,
    id_personaje
FROM propuesta_convocatorias_revision
WHERE id_ensayo = 6
    AND id_participante = 8
    AND id_personaje = 2;

-- Resolver la incompatibilidad de Martí,
-- reasignando ROVELLÓ a Clàudia.

UPDATE propuesta_convocatorias_revision
SET id_participante = 7
WHERE id_ensayo = 6
    AND id_participante = 8
    AND id_personaje = 2
LIMIT 1;

-- Buscar intérpretes disponibles para resolver
-- la incompatibilidad de Laia.

SELECT
    pe.id_ensayo,
    pe.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    p.nombre AS personaje,
    ap.experiencia
FROM preferencias_ensayos AS pe
INNER JOIN participantes AS pa
    ON pe.id_participante = pa.id_participante
INNER JOIN personajes AS p
    ON pe.id_personaje = p.id_personaje
INNER JOIN actores_personajes AS ap
    ON pe.id_participante = ap.id_participante
    AND pe.id_personaje = ap.id_personaje
WHERE pe.id_ensayo = 12
    AND pe.id_personaje IN (2, 14)
    AND pe.id_participante <> 10
ORDER BY personaje, interprete;

-- Consultar las convocatorias actuales de los
-- candidatos para resolver la incompatibilidad de Laia.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM propuesta_convocatorias_revision
)

SELECT
    tc.id_ensayo,
    e.fecha,
    tc.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    p.nombre AS personaje
FROM todas_convocatorias AS tc
INNER JOIN ensayos AS e
    ON tc.id_ensayo = e.id_ensayo
INNER JOIN participantes AS pa
    ON tc.id_participante = pa.id_participante
INNER JOIN personajes AS p
    ON tc.id_personaje = p.id_personaje
WHERE tc.id_ensayo = 12
    AND tc.id_participante IN (7, 8, 35, 37)
ORDER BY interprete, personaje;

-- Verificar la convocatoria de Laia como ROVELLÓ
-- que vamos a reasignar a Martí.

SELECT
    id_ensayo,
    fecha,
    tipo,
    id_participante,
    id_personaje
FROM propuesta_convocatorias_revision
WHERE id_ensayo = 12
    AND id_participante = 10
    AND id_personaje = 2;
    
-- Reasignar ROVELLÓ de Laia a Martí
-- para resolver la incompatibilidad del 10/12/2026.

UPDATE propuesta_convocatorias_revision
SET id_participante = 8
WHERE id_ensayo = 12
    AND id_participante = 10
    AND id_personaje = 2
LIMIT 1;

-- Verificar los mínimos de ensayos por intérprete
-- después de resolver las incompatibilidades.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM propuesta_convocatorias_revision
)

SELECT
    pa.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    COUNT(DISTINCT CASE
        WHEN e.tipo = 'Ordinario'
        THEN e.id_ensayo
    END) AS ordinarios,
    COUNT(DISTINCT CASE
        WHEN e.tipo = 'General'
        THEN e.id_ensayo
    END) AS generales
FROM participantes AS pa
INNER JOIN actores_personajes AS ap
    ON pa.id_participante = ap.id_participante
LEFT JOIN todas_convocatorias AS tc
    ON pa.id_participante = tc.id_participante
LEFT JOIN ensayos AS e
    ON tc.id_ensayo = e.id_ensayo
GROUP BY pa.id_participante, interprete
HAVING MIN(ap.id_personaje) <= 15
    AND (ordinarios < 3 OR generales < 1)
ORDER BY interprete;

-- Verificar el total de convocatorias revisadas.

SELECT COUNT(*) AS total_revision
FROM propuesta_convocatorias_revision;

USE pastorets_2026;

-- Detectar personajes sin intérprete convocado
-- en los ensayos programados.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM propuesta_convocatorias_revision
)

SELECT DISTINCT
    e.id_ensayo,
    e.fecha,
    e.tipo,
    p.nombre AS personaje
FROM ensayos AS e
INNER JOIN ensayos_escenas AS ee
    ON e.id_ensayo = ee.id_ensayo
INNER JOIN escenas_personajes AS ep
    ON ee.id_escena = ep.id_escena
INNER JOIN personajes AS p
    ON ep.id_personaje = p.id_personaje
WHERE NOT EXISTS (
    SELECT 1
    FROM todas_convocatorias AS tc
    WHERE tc.id_ensayo = e.id_ensayo
        AND tc.id_personaje = p.id_personaje
)
ORDER BY e.fecha, personaje;

-- Verificar que no existen convocatorias duplicadas
-- en la propuesta revisada.

SELECT
    id_ensayo,
    id_participante,
    id_personaje,
    COUNT(*) AS repeticiones
FROM propuesta_convocatorias_revision
GROUP BY
    id_ensayo,
    id_participante,
    id_personaje
HAVING COUNT(*) > 1;

-- Verificar que las convocatorias revisadas
-- no existen en la tabla definitiva.

SELECT
    r.id_ensayo,
    r.id_participante,
    r.id_personaje
FROM propuesta_convocatorias_revision AS r
INNER JOIN convocatorias_actores AS c
    ON r.id_ensayo = c.id_ensayo
    AND r.id_participante = c.id_participante
    AND r.id_personaje = c.id_personaje;

-- Verificar que las convocatorias revisadas
-- respetan las preferencias de los intérpretes.

SELECT
    r.id_ensayo,
    r.fecha,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    p.nombre AS personaje
FROM propuesta_convocatorias_revision AS r
INNER JOIN participantes AS pa
    ON r.id_participante = pa.id_participante
INNER JOIN personajes AS p
    ON r.id_personaje = p.id_personaje
WHERE NOT EXISTS (
    SELECT 1
    FROM preferencias_ensayos AS pe
    WHERE pe.id_ensayo = r.id_ensayo
        AND pe.id_participante = r.id_participante
        AND pe.id_personaje = r.id_personaje
)
ORDER BY r.fecha, interprete;

-- Verificar la correspondencia entre GETSÉ y SIMEÓ
-- cuando ambos personajes están convocados.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM propuesta_convocatorias_revision
)

SELECT
    tc.id_ensayo,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete,
    p.nombre AS personaje
FROM todas_convocatorias AS tc
INNER JOIN participantes AS pa
    ON tc.id_participante = pa.id_participante
INNER JOIN personajes AS p
    ON tc.id_personaje = p.id_personaje
WHERE tc.id_personaje IN (12, 13)
    AND EXISTS (
        SELECT 1
        FROM todas_convocatorias AS t
        WHERE t.id_ensayo = tc.id_ensayo
            AND t.id_personaje = 25 - tc.id_personaje
    )
    AND NOT EXISTS (
        SELECT 1
        FROM todas_convocatorias AS t
        WHERE t.id_ensayo = tc.id_ensayo
            AND t.id_participante = tc.id_participante
            AND t.id_personaje = 25 - tc.id_personaje
    )
ORDER BY tc.id_ensayo, interprete;

-- Verificar los límites de intérpretes
-- por personaje y ensayo.

WITH todas_convocatorias AS (
    SELECT id_ensayo, id_participante, id_personaje
    FROM convocatorias_actores
    UNION
    SELECT id_ensayo, id_participante, id_personaje
    FROM propuesta_convocatorias_revision
)

SELECT
    e.id_ensayo,
    e.fecha,
    p.nombre AS personaje,
    COUNT(*) AS total_interpretes
FROM todas_convocatorias AS tc
INNER JOIN ensayos AS e
    ON tc.id_ensayo = e.id_ensayo
INNER JOIN personajes AS p
    ON tc.id_personaje = p.id_personaje
GROUP BY e.id_ensayo, e.fecha,
    p.id_personaje, p.nombre
HAVING COUNT(*) > CASE
    WHEN p.id_personaje IN (
        1, 2, 3, 4, 9, 12, 13,
        16, 17, 18, 19, 20, 21, 22
    ) THEN 1
    ELSE 3
END
ORDER BY e.fecha, personaje;

-- Verificar que cada intérprete tiene asignado
-- el personaje para el que ha sido convocado.

SELECT
    r.id_ensayo,
    r.id_participante,
    r.id_personaje
FROM propuesta_convocatorias_revision AS r
LEFT JOIN actores_personajes AS ap
    ON r.id_participante = ap.id_participante
    AND r.id_personaje = ap.id_personaje
WHERE ap.id_participante IS NULL;

-- Verificar que los personajes convocados
-- participan en las escenas programadas.

SELECT
    r.id_ensayo,
    r.fecha,
    p.nombre AS personaje
FROM propuesta_convocatorias_revision AS r
INNER JOIN personajes AS p
    ON r.id_personaje = p.id_personaje
WHERE NOT EXISTS (
    SELECT 1
    FROM ensayos_escenas AS ee
    INNER JOIN escenas_personajes AS ep
        ON ee.id_escena = ep.id_escena
    WHERE ee.id_ensayo = r.id_ensayo
        AND ep.id_personaje = r.id_personaje
)
ORDER BY r.fecha, personaje;

-- Crear una copia de seguridad permanente
-- de la propuesta revisada y validada.

CREATE TABLE respaldo_convocatorias_validadas AS
SELECT
    id_ensayo,
    fecha,
    tipo,
    id_participante,
    id_personaje,
    posicion
FROM propuesta_convocatorias_revision;

-- Verificar el número de registros guardados.

SELECT COUNT(*) AS total_validadas
FROM respaldo_convocatorias_validadas;

-- Verificar el número de convocatorias existentes
-- antes de la inserción definitiva.

SELECT COUNT(*) AS total_antes
FROM convocatorias_actores;

-- Insertar las convocatorias revisadas y validadas
-- en la tabla definitiva.

INSERT INTO convocatorias_actores (
    id_ensayo,
    id_participante,
    id_personaje,
    estado_asistencia
)
SELECT
    id_ensayo,
    id_participante,
    id_personaje,
    'prevista'
FROM respaldo_convocatorias_validadas;

-- Verificar el total de convocatorias definitivas.

SELECT COUNT(*) AS total_convocatorias
FROM convocatorias_actores;

-- Consultar los técnicos y sus especialidades.

SELECT
    p.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1,
        p.apellido_2) AS tecnico,
    e.id_especialidad,
    e.nombre AS especialidad
FROM tecnicos_especialidades AS te
INNER JOIN participantes AS p
    ON te.id_participante = p.id_participante
INNER JOIN especialidades AS e
    ON te.id_especialidad = e.id_especialidad
ORDER BY especialidad, tecnico;

-- Consultar las convocatorias de SANT GABRIEL
-- en los ensayos generales.

SELECT
    e.id_ensayo,
    e.fecha,
    pa.id_participante,
    CONCAT_WS(' ', pa.nombre, pa.apellido_1,
        pa.apellido_2) AS interprete
FROM convocatorias_actores AS ca
INNER JOIN ensayos AS e
    ON ca.id_ensayo = e.id_ensayo
INNER JOIN participantes AS pa
    ON ca.id_participante = pa.id_participante
WHERE ca.id_personaje = 15
    AND e.tipo = 'General'
ORDER BY e.fecha, interprete;

-- Insertar las convocatorias técnicas de los ensayos generales.
-- Rotación equilibrada de técnicos por especialidad.

INSERT INTO convocatorias_tecnicos (
    id_ensayo,
    id_participante,
    id_especialidad
)
VALUES
    -- 14 de diciembre
    (13, 73, 1),
    (13, 72, 1),
    (13, 50, 2),
    (13, 78, 2),
    (13, 80, 3),
    (13, 83, 4),

    -- 15 de diciembre
    (14, 74, 1),
    (14, 75, 1),
    (14, 47, 2),
    (14, 49, 2),
    (14, 81, 3),
    (14, 84, 4),

    -- 16 de diciembre
    (15, 76, 1),
    (15, 77, 1),
    (15, 48, 2),
    (15, 79, 2),
    (15, 82, 3),
    (15, 85, 4),

    -- 17 de diciembre
    (16, 73, 1),
    (16, 74, 1),
    (16, 51, 2),
    (16, 78, 2),
    (16, 80, 3),
    (16, 83, 4),

    -- 18 de diciembre
    (17, 72, 1),
    (17, 75, 1),
    (17, 52, 2),
    (17, 79, 2),
    (17, 81, 3),
    (17, 84, 4);

-- Verificar el total de convocatorias técnicas.

SELECT COUNT(*) AS total_convocatorias_tecnicas
FROM convocatorias_tecnicos;

-- Verificar la cobertura técnica de los ensayos generales.
-- SUM() es una función de agregación que suma valores.
-- CASE WHEN devuelve 1 si se cumple la condición
-- y 0 en caso contrario.
-- La combinación de SUM() y CASE permite realizar
-- una agregación condicional por especialidad.
-- GROUP BY agrupa los resultados por ensayo.

SELECT
    e.id_ensayo,
    e.fecha,
    SUM(CASE WHEN ct.id_especialidad = 1
        THEN 1 ELSE 0 END) AS vestuario,
    SUM(CASE WHEN ct.id_especialidad = 2
        THEN 1 ELSE 0 END) AS regidoria,
    SUM(CASE WHEN ct.id_especialidad = 3
        THEN 1 ELSE 0 END) AS luces,
    SUM(CASE WHEN ct.id_especialidad = 4
        THEN 1 ELSE 0 END) AS sonido
FROM ensayos AS e
LEFT JOIN convocatorias_tecnicos AS ct
    ON e.id_ensayo = ct.id_ensayo
WHERE e.tipo = 'General'
GROUP BY e.id_ensayo, e.fecha
ORDER BY e.fecha;

-- Verificar que todos los técnicos tienen
-- entre uno y dos ensayos generales asignados.
-- HAVING permite filtrar los resultados después
-- de agrupar los registros mediante GROUP BY.
-- A diferencia de WHERE, permite filtrar
-- resultados de funciones de agregación.
-- NOT BETWEEN 1 AND 2 detecta los técnicos
-- con menos de un ensayo o más de dos.

SELECT
    p.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1,
        p.apellido_2) AS tecnico,
    COUNT(DISTINCT e.id_ensayo) AS total_ensayos
FROM tecnicos AS t
INNER JOIN participantes AS p
    ON t.id_participante = p.id_participante
LEFT JOIN convocatorias_tecnicos AS ct
    ON t.id_participante = ct.id_participante
LEFT JOIN ensayos AS e
    ON ct.id_ensayo = e.id_ensayo
    AND e.tipo = 'General'
GROUP BY p.id_participante, tecnico
HAVING total_ensayos NOT BETWEEN 1 AND 2
ORDER BY tecnico;

-- Detectar incompatibilidades entre las convocatorias
-- de actores y las convocatorias técnicas de regiduría.

SELECT DISTINCT
    e.fecha,
    CONCAT_WS(' ', p.nombre, p.apellido_1,
        p.apellido_2) AS participante,
    pe.nombre AS personaje
FROM convocatorias_tecnicos AS ct
INNER JOIN convocatorias_actores AS ca
    ON ct.id_ensayo = ca.id_ensayo
    AND ct.id_participante = ca.id_participante
INNER JOIN participantes AS p
    ON ct.id_participante = p.id_participante
INNER JOIN ensayos AS e
    ON ct.id_ensayo = e.id_ensayo
INNER JOIN personajes AS pe
    ON ca.id_personaje = pe.id_personaje
WHERE ct.id_especialidad = 2
ORDER BY e.fecha, participante;

-- TABLA DISPONIBILIDADES_REPRESENTACIONES
-- Registra las representaciones para las que
-- cada actor o actriz tiene disponibilidad.
-- El origen distingue los datos adaptados
-- de los reales y los datos simulados.

CREATE TABLE disponibilidades_representaciones (
    id_participante INT NOT NULL,
    id_representacion INT NOT NULL,
    origen ENUM('Adaptada', 'Simulada') NOT NULL,

    PRIMARY KEY (id_participante, id_representacion),

    FOREIGN KEY (id_participante)
        REFERENCES actores_actrices(id_participante),

    FOREIGN KEY (id_representacion)
        REFERENCES representaciones(id_representacion)
);

USE pastorets_2026;

-- CARGA DE DISPONIBILIDADES DE REPRESENTACIONES
-- Datos adaptados de las respuestas del formulario, sin datos personales.
-- Correspondencia por perfiles de personajes; no necesariamente exacta.
-- Se conserva la última fila de cada inscripción duplicada.
-- Las disponibilidades sin correspondencia y las matinales son simuladas.
-- Ejecutar una sola vez sobre la tabla vacía.
USE pastorets_2026;

INSERT INTO disponibilidades_representaciones
    (id_participante, id_representacion, origen)
VALUES
    (1, 1, 'Simulada'),
    (1, 2, 'Adaptada'),
    (1, 3, 'Adaptada'),
    (1, 4, 'Adaptada'),
    (1, 5, 'Adaptada'),
    (1, 6, 'Adaptada'),
    (1, 8, 'Adaptada'),
    (1, 9, 'Adaptada'),
    (1, 10, 'Adaptada'),
    (1, 11, 'Adaptada'),
    (1, 12, 'Simulada'),
    (1, 13, 'Adaptada'),
    (1, 14, 'Adaptada'),
    (1, 15, 'Adaptada'),
    (2, 1, 'Simulada'),
    (2, 5, 'Adaptada'),
    (2, 7, 'Adaptada'),
    (2, 8, 'Adaptada'),
    (2, 10, 'Adaptada'),
    (2, 11, 'Adaptada'),
    (2, 12, 'Simulada'),
    (2, 14, 'Adaptada'),
    (3, 1, 'Simulada'),
    (3, 2, 'Adaptada'),
    (3, 3, 'Adaptada'),
    (3, 14, 'Adaptada'),
    (3, 15, 'Adaptada'),
    (4, 8, 'Adaptada'),
    (4, 9, 'Adaptada'),
    (4, 10, 'Adaptada'),
    (4, 12, 'Simulada'),
    (5, 1, 'Simulada'),
    (5, 2, 'Adaptada'),
    (5, 3, 'Adaptada'),
    (5, 4, 'Adaptada'),
    (5, 5, 'Adaptada'),
    (5, 6, 'Adaptada'),
    (5, 7, 'Adaptada'),
    (5, 8, 'Adaptada'),
    (5, 9, 'Adaptada'),
    (5, 10, 'Adaptada'),
    (5, 11, 'Adaptada'),
    (5, 12, 'Simulada'),
    (5, 13, 'Adaptada'),
    (5, 14, 'Adaptada'),
    (5, 15, 'Adaptada'),
    (6, 1, 'Simulada'),
    (6, 6, 'Adaptada'),
    (6, 12, 'Simulada'),
    (6, 13, 'Adaptada'),
    (6, 14, 'Adaptada'),
    (6, 15, 'Adaptada'),
    (7, 1, 'Simulada'),
    (7, 2, 'Adaptada'),
    (7, 3, 'Adaptada'),
    (7, 8, 'Adaptada'),
    (7, 12, 'Simulada'),
    (7, 13, 'Adaptada'),
    (8, 1, 'Simulada'),
    (8, 10, 'Adaptada'),
    (8, 11, 'Adaptada'),
    (8, 14, 'Adaptada'),
    (9, 2, 'Simulada'),
    (9, 4, 'Simulada'),
    (9, 5, 'Simulada'),
    (9, 7, 'Simulada'),
    (9, 8, 'Simulada'),
    (9, 10, 'Simulada'),
    (9, 11, 'Simulada'),
    (9, 12, 'Simulada'),
    (9, 13, 'Simulada'),
    (9, 14, 'Simulada'),
    (10, 1, 'Simulada'),
    (10, 2, 'Adaptada'),
    (10, 3, 'Adaptada'),
    (10, 4, 'Adaptada'),
    (10, 5, 'Adaptada'),
    (10, 6, 'Adaptada'),
    (10, 7, 'Adaptada'),
    (10, 8, 'Adaptada'),
    (10, 9, 'Adaptada'),
    (10, 10, 'Adaptada'),
    (10, 11, 'Adaptada'),
    (10, 12, 'Simulada'),
    (10, 13, 'Adaptada'),
    (10, 14, 'Adaptada'),
    (10, 15, 'Adaptada'),
    (11, 1, 'Simulada'),
    (11, 2, 'Adaptada'),
    (11, 3, 'Adaptada'),
    (11, 5, 'Adaptada'),
    (11, 6, 'Adaptada'),
    (11, 7, 'Adaptada'),
    (11, 8, 'Adaptada'),
    (11, 10, 'Adaptada'),
    (11, 12, 'Simulada'),
    (11, 13, 'Adaptada'),
    (11, 14, 'Adaptada'),
    (12, 1, 'Simulada'),
    (12, 2, 'Adaptada'),
    (12, 3, 'Adaptada'),
    (12, 12, 'Simulada'),
    (13, 1, 'Simulada'),
    (13, 3, 'Simulada'),
    (13, 4, 'Simulada'),
    (13, 6, 'Simulada'),
    (13, 7, 'Simulada'),
    (13, 9, 'Simulada'),
    (13, 10, 'Simulada'),
    (13, 13, 'Simulada'),
    (13, 15, 'Simulada'),
    (14, 2, 'Adaptada'),
    (14, 3, 'Adaptada'),
    (14, 4, 'Adaptada'),
    (14, 12, 'Simulada'),
    (14, 13, 'Adaptada'),
    (14, 14, 'Adaptada'),
    (14, 15, 'Adaptada'),
    (15, 1, 'Simulada'),
    (15, 3, 'Adaptada'),
    (15, 4, 'Adaptada'),
    (15, 5, 'Adaptada'),
    (15, 9, 'Adaptada'),
    (15, 10, 'Adaptada'),
    (15, 11, 'Adaptada'),
    (15, 12, 'Simulada'),
    (15, 13, 'Adaptada'),
    (15, 14, 'Adaptada'),
    (15, 15, 'Adaptada'),
    (16, 1, 'Simulada'),
    (16, 8, 'Adaptada'),
    (16, 9, 'Adaptada'),
    (16, 10, 'Adaptada'),
    (16, 12, 'Simulada'),
    (17, 1, 'Simulada'),
    (17, 7, 'Adaptada'),
    (17, 11, 'Adaptada'),
    (17, 12, 'Simulada'),
    (18, 1, 'Simulada'),
    (18, 2, 'Adaptada'),
    (18, 3, 'Adaptada'),
    (18, 4, 'Adaptada'),
    (18, 5, 'Adaptada'),
    (18, 6, 'Adaptada'),
    (18, 8, 'Adaptada'),
    (18, 9, 'Adaptada'),
    (18, 10, 'Adaptada'),
    (18, 11, 'Adaptada'),
    (18, 13, 'Adaptada'),
    (18, 14, 'Adaptada'),
    (18, 15, 'Adaptada'),
    (19, 2, 'Adaptada'),
    (19, 8, 'Adaptada'),
    (19, 12, 'Simulada'),
    (19, 13, 'Adaptada'),
    (19, 14, 'Adaptada'),
    (20, 1, 'Simulada'),
    (20, 7, 'Adaptada'),
    (20, 8, 'Adaptada'),
    (20, 9, 'Adaptada'),
    (20, 10, 'Adaptada'),
    (20, 11, 'Adaptada'),
    (20, 12, 'Simulada'),
    (20, 13, 'Adaptada'),
    (20, 14, 'Adaptada'),
    (20, 15, 'Adaptada'),
    (21, 1, 'Simulada'),
    (21, 2, 'Adaptada'),
    (21, 3, 'Adaptada'),
    (21, 4, 'Adaptada'),
    (21, 5, 'Adaptada'),
    (21, 7, 'Adaptada'),
    (21, 8, 'Adaptada'),
    (21, 12, 'Simulada'),
    (21, 13, 'Adaptada'),
    (21, 14, 'Adaptada'),
    (22, 1, 'Simulada'),
    (22, 2, 'Adaptada'),
    (22, 3, 'Adaptada'),
    (22, 12, 'Simulada'),
    (22, 13, 'Adaptada'),
    (22, 14, 'Adaptada'),
    (23, 1, 'Simulada'),
    (23, 2, 'Adaptada'),
    (23, 3, 'Adaptada'),
    (23, 5, 'Adaptada'),
    (23, 7, 'Adaptada'),
    (24, 3, 'Adaptada'),
    (24, 4, 'Adaptada'),
    (24, 5, 'Adaptada'),
    (24, 6, 'Adaptada'),
    (24, 7, 'Adaptada'),
    (24, 8, 'Adaptada'),
    (24, 9, 'Adaptada'),
    (24, 12, 'Simulada'),
    (25, 1, 'Simulada'),
    (25, 2, 'Adaptada'),
    (25, 3, 'Adaptada'),
    (25, 4, 'Adaptada'),
    (25, 5, 'Adaptada'),
    (25, 6, 'Adaptada'),
    (25, 9, 'Adaptada'),
    (25, 10, 'Adaptada'),
    (25, 11, 'Adaptada'),
    (25, 12, 'Simulada'),
    (25, 15, 'Adaptada'),
    (26, 1, 'Simulada'),
    (26, 2, 'Adaptada'),
    (26, 3, 'Adaptada'),
    (26, 4, 'Adaptada'),
    (26, 5, 'Adaptada'),
    (26, 6, 'Adaptada'),
    (26, 7, 'Adaptada'),
    (26, 8, 'Adaptada'),
    (26, 9, 'Adaptada'),
    (26, 10, 'Adaptada'),
    (26, 11, 'Adaptada'),
    (26, 12, 'Simulada'),
    (26, 15, 'Adaptada'),
    (27, 1, 'Simulada'),
    (27, 2, 'Adaptada'),
    (27, 3, 'Adaptada'),
    (27, 12, 'Simulada'),
    (27, 15, 'Adaptada'),
    (28, 1, 'Simulada'),
    (28, 2, 'Adaptada'),
    (28, 3, 'Adaptada'),
    (28, 5, 'Adaptada'),
    (28, 9, 'Adaptada'),
    (28, 10, 'Adaptada'),
    (28, 11, 'Adaptada'),
    (28, 15, 'Adaptada'),
    (29, 2, 'Adaptada'),
    (29, 4, 'Adaptada'),
    (29, 6, 'Adaptada'),
    (29, 8, 'Adaptada'),
    (29, 9, 'Adaptada'),
    (29, 12, 'Simulada'),
    (29, 14, 'Adaptada'),
    (29, 15, 'Adaptada'),
    (30, 1, 'Simulada'),
    (30, 10, 'Adaptada'),
    (30, 11, 'Adaptada'),
    (30, 12, 'Simulada'),
    (30, 14, 'Adaptada'),
    (31, 1, 'Simulada'),
    (31, 2, 'Adaptada'),
    (31, 5, 'Adaptada'),
    (31, 6, 'Adaptada'),
    (31, 9, 'Adaptada'),
    (31, 11, 'Adaptada'),
    (31, 12, 'Simulada'),
    (32, 1, 'Simulada'),
    (32, 2, 'Adaptada'),
    (32, 3, 'Adaptada'),
    (32, 7, 'Adaptada'),
    (32, 8, 'Adaptada'),
    (32, 11, 'Adaptada'),
    (32, 12, 'Simulada'),
    (32, 13, 'Adaptada'),
    (32, 14, 'Adaptada'),
    (33, 1, 'Simulada'),
    (33, 2, 'Adaptada'),
    (33, 3, 'Adaptada'),
    (33, 4, 'Adaptada'),
    (33, 5, 'Adaptada'),
    (33, 6, 'Adaptada'),
    (33, 8, 'Adaptada'),
    (33, 9, 'Adaptada'),
    (33, 10, 'Adaptada'),
    (33, 11, 'Adaptada'),
    (33, 13, 'Adaptada'),
    (33, 14, 'Adaptada'),
    (33, 15, 'Adaptada'),
    (34, 5, 'Adaptada'),
    (34, 6, 'Adaptada'),
    (34, 12, 'Simulada'),
    (35, 1, 'Simulada'),
    (35, 3, 'Adaptada'),
    (35, 6, 'Adaptada'),
    (35, 8, 'Adaptada'),
    (35, 9, 'Adaptada'),
    (35, 10, 'Adaptada'),
    (35, 11, 'Adaptada'),
    (35, 12, 'Simulada'),
    (36, 1, 'Simulada'),
    (36, 2, 'Adaptada'),
    (36, 3, 'Adaptada'),
    (36, 4, 'Adaptada'),
    (36, 5, 'Adaptada'),
    (36, 6, 'Adaptada'),
    (36, 12, 'Simulada'),
    (36, 13, 'Adaptada'),
    (36, 14, 'Adaptada'),
    (36, 15, 'Adaptada'),
    (37, 1, 'Simulada'),
    (37, 7, 'Adaptada'),
    (37, 8, 'Adaptada'),
    (37, 11, 'Adaptada'),
    (37, 12, 'Simulada'),
    (37, 13, 'Adaptada'),
    (37, 14, 'Adaptada'),
    (37, 15, 'Adaptada'),
    (38, 1, 'Simulada'),
    (38, 2, 'Adaptada'),
    (38, 3, 'Adaptada'),
    (38, 4, 'Adaptada'),
    (38, 5, 'Adaptada'),
    (38, 6, 'Adaptada'),
    (38, 7, 'Adaptada'),
    (38, 8, 'Adaptada'),
    (38, 9, 'Adaptada'),
    (38, 10, 'Adaptada'),
    (38, 11, 'Adaptada'),
    (38, 13, 'Adaptada'),
    (38, 14, 'Adaptada'),
    (39, 2, 'Adaptada'),
    (39, 3, 'Adaptada'),
    (39, 4, 'Adaptada'),
    (39, 5, 'Adaptada'),
    (39, 6, 'Adaptada'),
    (39, 12, 'Simulada'),
    (39, 13, 'Adaptada'),
    (39, 14, 'Adaptada'),
    (39, 15, 'Adaptada'),
    (40, 1, 'Simulada'),
    (40, 2, 'Adaptada'),
    (40, 3, 'Adaptada'),
    (40, 4, 'Adaptada'),
    (40, 5, 'Adaptada'),
    (40, 6, 'Adaptada'),
    (40, 12, 'Simulada'),
    (40, 13, 'Adaptada'),
    (40, 14, 'Adaptada'),
    (40, 15, 'Adaptada'),
    (41, 1, 'Simulada'),
    (41, 2, 'Adaptada'),
    (41, 3, 'Adaptada'),
    (41, 6, 'Adaptada'),
    (41, 7, 'Adaptada'),
    (41, 11, 'Adaptada'),
    (41, 12, 'Simulada'),
    (41, 13, 'Adaptada'),
    (41, 14, 'Adaptada'),
    (41, 15, 'Adaptada'),
    (42, 1, 'Simulada'),
    (42, 2, 'Adaptada'),
    (42, 3, 'Adaptada'),
    (42, 4, 'Adaptada'),
    (42, 5, 'Adaptada'),
    (42, 6, 'Adaptada'),
    (42, 8, 'Adaptada'),
    (42, 9, 'Adaptada'),
    (42, 10, 'Adaptada'),
    (42, 11, 'Adaptada'),
    (42, 12, 'Simulada'),
    (43, 1, 'Simulada'),
    (43, 2, 'Adaptada'),
    (43, 5, 'Adaptada'),
    (43, 13, 'Adaptada'),
    (44, 2, 'Adaptada'),
    (44, 3, 'Adaptada'),
    (44, 4, 'Adaptada'),
    (44, 5, 'Adaptada'),
    (44, 7, 'Adaptada'),
    (44, 10, 'Adaptada'),
    (44, 11, 'Adaptada'),
    (44, 12, 'Simulada'),
    (44, 13, 'Adaptada'),
    (44, 14, 'Adaptada'),
    (44, 15, 'Adaptada'),
    (45, 1, 'Simulada'),
    (45, 2, 'Adaptada'),
    (45, 3, 'Adaptada'),
    (45, 12, 'Simulada'),
    (45, 13, 'Adaptada'),
    (45, 14, 'Adaptada'),
    (45, 15, 'Adaptada'),
    (46, 1, 'Simulada'),
    (46, 8, 'Adaptada'),
    (46, 9, 'Adaptada'),
    (46, 10, 'Adaptada'),
    (46, 12, 'Simulada'),
    (47, 1, 'Simulada'),
    (47, 2, 'Adaptada'),
    (47, 3, 'Adaptada'),
    (47, 4, 'Adaptada'),
    (47, 6, 'Adaptada'),
    (47, 8, 'Adaptada'),
    (47, 9, 'Adaptada'),
    (47, 10, 'Adaptada'),
    (47, 11, 'Adaptada'),
    (47, 12, 'Simulada'),
    (47, 13, 'Adaptada'),
    (47, 14, 'Adaptada'),
    (47, 15, 'Adaptada'),
    (48, 1, 'Simulada'),
    (48, 2, 'Adaptada'),
    (48, 3, 'Adaptada'),
    (48, 4, 'Adaptada'),
    (48, 5, 'Adaptada'),
    (48, 6, 'Adaptada'),
    (48, 8, 'Adaptada'),
    (48, 9, 'Adaptada'),
    (48, 10, 'Adaptada'),
    (48, 11, 'Adaptada'),
    (49, 7, 'Adaptada'),
    (49, 8, 'Adaptada'),
    (49, 9, 'Adaptada'),
    (49, 12, 'Simulada'),
    (49, 13, 'Adaptada'),
    (49, 14, 'Adaptada'),
    (49, 15, 'Adaptada'),
    (50, 1, 'Simulada'),
    (50, 2, 'Simulada'),
    (50, 3, 'Simulada'),
    (50, 5, 'Simulada'),
    (50, 6, 'Simulada'),
    (50, 8, 'Simulada'),
    (50, 9, 'Simulada'),
    (50, 11, 'Simulada'),
    (50, 12, 'Simulada'),
    (50, 14, 'Simulada'),
    (50, 15, 'Simulada'),
    (51, 1, 'Simulada'),
    (51, 7, 'Adaptada'),
    (51, 9, 'Adaptada'),
    (51, 10, 'Adaptada'),
    (51, 11, 'Adaptada'),
    (51, 12, 'Simulada'),
    (51, 13, 'Adaptada'),
    (51, 14, 'Adaptada'),
    (52, 1, 'Simulada'),
    (52, 3, 'Simulada'),
    (52, 4, 'Simulada'),
    (52, 6, 'Simulada'),
    (52, 7, 'Simulada'),
    (52, 9, 'Simulada'),
    (52, 10, 'Simulada'),
    (52, 12, 'Simulada'),
    (52, 13, 'Simulada'),
    (52, 15, 'Simulada'),
    (53, 1, 'Simulada'),
    (53, 2, 'Adaptada'),
    (53, 3, 'Adaptada'),
    (53, 4, 'Adaptada'),
    (53, 5, 'Adaptada'),
    (53, 6, 'Adaptada'),
    (53, 7, 'Adaptada'),
    (53, 8, 'Adaptada'),
    (53, 9, 'Adaptada'),
    (54, 2, 'Adaptada'),
    (54, 6, 'Adaptada'),
    (54, 8, 'Adaptada'),
    (54, 9, 'Adaptada'),
    (54, 12, 'Simulada'),
    (54, 14, 'Adaptada'),
    (54, 15, 'Adaptada'),
    (55, 1, 'Simulada'),
    (55, 8, 'Adaptada'),
    (55, 9, 'Adaptada'),
    (55, 10, 'Adaptada'),
    (55, 11, 'Adaptada'),
    (55, 12, 'Simulada'),
    (55, 13, 'Adaptada'),
    (55, 14, 'Adaptada'),
    (55, 15, 'Adaptada'),
    (56, 1, 'Simulada'),
    (56, 7, 'Adaptada'),
    (56, 8, 'Adaptada'),
    (56, 9, 'Adaptada'),
    (56, 10, 'Adaptada'),
    (56, 11, 'Adaptada'),
    (56, 12, 'Simulada'),
    (56, 13, 'Adaptada'),
    (56, 14, 'Adaptada'),
    (56, 15, 'Adaptada'),
    (57, 1, 'Simulada'),
    (57, 2, 'Adaptada'),
    (57, 3, 'Adaptada'),
    (57, 12, 'Simulada'),
    (57, 13, 'Adaptada'),
    (57, 14, 'Adaptada'),
    (57, 15, 'Adaptada'),
    (58, 1, 'Simulada'),
    (58, 2, 'Adaptada'),
    (58, 3, 'Adaptada'),
    (58, 5, 'Adaptada'),
    (58, 6, 'Adaptada'),
    (58, 9, 'Adaptada'),
    (58, 10, 'Adaptada'),
    (58, 13, 'Adaptada'),
    (58, 14, 'Adaptada'),
    (58, 15, 'Adaptada'),
    (59, 2, 'Adaptada'),
    (59, 3, 'Adaptada'),
    (59, 4, 'Adaptada'),
    (59, 5, 'Adaptada'),
    (59, 6, 'Adaptada'),
    (59, 7, 'Adaptada'),
    (59, 8, 'Adaptada'),
    (59, 9, 'Adaptada'),
    (59, 10, 'Adaptada'),
    (59, 11, 'Adaptada'),
    (59, 12, 'Simulada'),
    (59, 13, 'Adaptada'),
    (59, 14, 'Adaptada'),
    (59, 15, 'Adaptada'),
    (60, 1, 'Simulada'),
    (60, 2, 'Adaptada'),
    (60, 3, 'Adaptada'),
    (60, 4, 'Adaptada'),
    (60, 5, 'Adaptada'),
    (60, 6, 'Adaptada'),
    (60, 7, 'Adaptada'),
    (60, 8, 'Adaptada'),
    (60, 9, 'Adaptada'),
    (60, 10, 'Adaptada'),
    (60, 11, 'Adaptada'),
    (60, 12, 'Simulada'),
    (60, 13, 'Adaptada'),
    (60, 14, 'Adaptada'),
    (60, 15, 'Adaptada'),
    (61, 1, 'Simulada'),
    (61, 2, 'Adaptada'),
    (61, 4, 'Adaptada'),
    (61, 5, 'Adaptada'),
    (61, 7, 'Adaptada'),
    (61, 8, 'Adaptada'),
    (61, 11, 'Adaptada'),
    (61, 12, 'Simulada'),
    (61, 14, 'Adaptada'),
    (61, 15, 'Adaptada'),
    (62, 1, 'Simulada'),
    (62, 2, 'Adaptada'),
    (62, 8, 'Adaptada'),
    (62, 9, 'Adaptada'),
    (62, 10, 'Adaptada'),
    (62, 11, 'Adaptada'),
    (62, 12, 'Simulada'),
    (62, 13, 'Adaptada'),
    (62, 14, 'Adaptada'),
    (63, 1, 'Simulada'),
    (63, 2, 'Adaptada'),
    (63, 4, 'Adaptada'),
    (63, 5, 'Adaptada'),
    (63, 6, 'Adaptada'),
    (63, 15, 'Adaptada'),
    (64, 6, 'Adaptada'),
    (64, 12, 'Simulada'),
    (64, 14, 'Adaptada'),
    (64, 15, 'Adaptada'),
    (65, 1, 'Simulada'),
    (65, 2, 'Simulada'),
    (65, 3, 'Simulada'),
    (65, 5, 'Simulada'),
    (65, 6, 'Simulada'),
    (65, 8, 'Simulada'),
    (65, 9, 'Simulada'),
    (65, 11, 'Simulada'),
    (65, 12, 'Simulada'),
    (65, 14, 'Simulada'),
    (65, 15, 'Simulada'),
    (66, 1, 'Simulada'),
    (66, 10, 'Adaptada'),
    (66, 11, 'Adaptada'),
    (66, 12, 'Simulada'),
    (66, 14, 'Adaptada'),
    (67, 1, 'Simulada'),
    (67, 2, 'Adaptada'),
    (67, 3, 'Adaptada'),
    (67, 12, 'Simulada'),
    (68, 1, 'Simulada'),
    (68, 8, 'Adaptada'),
    (68, 9, 'Adaptada'),
    (68, 10, 'Adaptada'),
    (68, 11, 'Adaptada'),
    (68, 13, 'Adaptada'),
    (68, 14, 'Adaptada'),
    (68, 15, 'Adaptada'),
    (69, 2, 'Adaptada'),
    (69, 3, 'Adaptada'),
    (69, 4, 'Adaptada'),
    (69, 5, 'Adaptada'),
    (69, 6, 'Adaptada'),
    (69, 7, 'Adaptada'),
    (69, 8, 'Adaptada'),
    (69, 9, 'Adaptada'),
    (69, 10, 'Adaptada'),
    (69, 11, 'Adaptada'),
    (69, 12, 'Simulada'),
    (69, 13, 'Adaptada'),
    (69, 14, 'Adaptada'),
    (69, 15, 'Adaptada'),
    (70, 1, 'Simulada'),
    (70, 8, 'Adaptada'),
    (70, 9, 'Adaptada'),
    (70, 10, 'Adaptada'),
    (70, 12, 'Simulada');

-- Verificación de los registros cargados.
SELECT origen, COUNT(*) AS total
FROM disponibilidades_representaciones
GROUP BY origen;

SELECT id_representacion, COUNT(*) AS actores_disponibles
FROM disponibilidades_representaciones
GROUP BY id_representacion
ORDER BY id_representacion;

-- Detectar personajes sin intérpretes disponibles.
-- CROSS JOIN genera todas las combinaciones
-- de representaciones y personajes.
-- LEFT JOIN permite detectar los casos sin disponibilidad.
-- HAVING filtra los personajes con cero candidatos.

SELECT
    r.id_representacion,
    r.fecha,
    r.hora,
    pe.nombre AS personaje,
    COUNT(dr.id_participante) AS candidatos
FROM representaciones AS r
CROSS JOIN personajes AS pe
LEFT JOIN actores_personajes AS ap
    ON pe.id_personaje = ap.id_personaje
LEFT JOIN disponibilidades_representaciones AS dr
    ON ap.id_participante = dr.id_participante
    AND r.id_representacion = dr.id_representacion
GROUP BY
    r.id_representacion,
    r.fecha,
    r.hora,
    pe.id_personaje,
    pe.nombre
HAVING COUNT(dr.id_participante) = 0
ORDER BY r.fecha, r.hora, pe.nombre;

-- Incorporación de disponibilidades simuladas
-- para cubrir personajes sin candidatos disponibles.
-- No supone una asignación definitiva del reparto.

INSERT INTO disponibilidades_representaciones
    (id_participante, id_representacion, origen)
VALUES
    (22, 6, 'Simulada'),  -- SANT MIQUEL
    (31, 7, 'Simulada'),  -- JOANAM
    (24, 13, 'Simulada'), -- JEPÓ
    (30, 13, 'Simulada'), -- JOANAM
    (27, 14, 'Simulada'); -- JEPÓ

-- Verificar el número de registros insertados.
SELECT ROW_COUNT() AS registros_insertados;

-- Verificación de la cobertura de personajes
-- después de incorporar las disponibilidades simuladas.

SELECT
    r.id_representacion,
    r.fecha,
    r.hora,
    pe.nombre AS personaje,
    COUNT(dr.id_participante) AS candidatos
FROM representaciones AS r
CROSS JOIN personajes AS pe
LEFT JOIN actores_personajes AS ap
    ON pe.id_personaje = ap.id_personaje
LEFT JOIN disponibilidades_representaciones AS dr
    ON ap.id_participante = dr.id_participante
    AND r.id_representacion = dr.id_representacion
GROUP BY
    r.id_representacion,
    r.fecha,
    r.hora,
    pe.id_personaje,
    pe.nombre
HAVING COUNT(dr.id_participante) = 0
ORDER BY r.fecha, r.hora, pe.nombre;

-- Obtener los candidatos disponibles para cada
-- personaje y representación.
-- Priorizar los personajes con menos candidatos
-- y los intérpretes con experiencia.

SELECT
    dr.id_representacion,
    pe.id_personaje,
    pe.nombre AS personaje,
    p.id_participante,
    p.nombre,
    p.apellido_1,
    p.apellido_2,
    ap.experiencia,
    dr.origen,
    COUNT(*) OVER (
        PARTITION BY dr.id_representacion, pe.id_personaje
    ) AS total_candidatos
FROM disponibilidades_representaciones AS dr
INNER JOIN actores_personajes AS ap
    ON dr.id_participante = ap.id_participante
INNER JOIN participantes AS p
    ON ap.id_participante = p.id_participante
INNER JOIN personajes AS pe
    ON ap.id_personaje = pe.id_personaje
ORDER BY
    dr.id_representacion,
    total_candidatos ASC,
    pe.nombre,
    ap.experiencia DESC,
    p.id_participante;

    USE pastorets_2026;

-- Detección de conflictos entre candidatos únicos.
-- La combinación GETSÉ / SIMEÓ está permitida.
-- La combinación ENVEJA / AVARÍCIA requiere corrección.

WITH candidatos_unicos AS (
    SELECT
        dr.id_representacion,
        ap.id_personaje,
        MIN(dr.id_participante) AS id_participante
    FROM disponibilidades_representaciones AS dr
    INNER JOIN actores_personajes AS ap
        ON dr.id_participante = ap.id_participante
    GROUP BY
        dr.id_representacion,
        ap.id_personaje
    HAVING COUNT(*) = 1
)
SELECT
    cu.id_representacion,
    cu.id_participante,
    GROUP_CONCAT(pe.nombre SEPARATOR ' / ') AS personajes,
    COUNT(*) AS total_personajes
FROM candidatos_unicos AS cu
INNER JOIN personajes AS pe
    ON cu.id_personaje = pe.id_personaje
GROUP BY
    cu.id_representacion,
    cu.id_participante
HAVING COUNT(*) > 1
ORDER BY cu.id_representacion;

-- Incorporar una disponibilidad simulada para
-- resolver el conflicto entre ENVEJA y AVARÍCIA
-- en la representación del 26 de diciembre.

INSERT INTO disponibilidades_representaciones
    (id_participante, id_representacion, origen)
VALUES
    (63, 7, 'Simulada');

-- =====================================================
-- PROPUESTA DE REPARTOS PARA LAS REPRESENTACIONES
-- =====================================================
-- Asignación provisional de actores y personajes.
-- Criterios: disponibilidad, experiencia, rotación
-- equilibrada y oportunidades para nuevos intérpretes.
-- Se respetan las incompatibilidades entre personajes
-- y la asignación conjunta de GETSÉ y SIMEÓ.
-- La propuesta se validará antes de incorporarla
-- a la tabla definitiva repartos.
-- =====================================================
   
SELECT
    dr.id_representacion,
    pe.id_personaje,
    pe.nombre AS personaje,
    p.id_participante,
    p.nombre,
    p.apellido_1,
    p.apellido_2,
    ap.experiencia,
    dr.origen,
    COUNT(*) OVER (
        PARTITION BY dr.id_representacion, pe.id_personaje
    ) AS total_candidatos
FROM disponibilidades_representaciones AS dr
INNER JOIN actores_personajes AS ap
    ON dr.id_participante = ap.id_participante
INNER JOIN participantes AS p
    ON ap.id_participante = p.id_participante
INNER JOIN personajes AS pe
    ON ap.id_personaje = pe.id_personaje
ORDER BY
    dr.id_representacion,
    total_candidatos ASC,
    pe.nombre,
    ap.experiencia DESC,
   p.id_participante
LIMIT 10000;

-- Propuesta provisional: no modifica repartos.
USE pastorets_2026;

CREATE TABLE propuesta_repartos LIKE repartos;

INSERT INTO propuesta_repartos
    (id_representacion, id_personaje, id_participante)
VALUES
    (1, 1, 3),
    (1, 2, 8),
    (1, 3, 12),
    (1, 4, 17),
    (1, 5, 21),
    (1, 6, 23),
    (1, 7, 27),
    (1, 8, 31),
    (1, 9, 32),
    (1, 10, 36),
    (1, 11, 25),
    (1, 12, 45),
    (1, 13, 45),
    (1, 14, 10),
    (1, 15, 51),
    (1, 16, 55),
    (1, 17, 48),
    (1, 18, 57),
    (1, 19, 30),
    (1, 20, 53),
    (1, 21, 60),
    (1, 22, 63),
    (1, 23, 66),
    (2, 1, 5),
    (2, 2, 9),
    (2, 3, 12),
    (2, 4, 7),
    (2, 5, 19),
    (2, 6, 23),
    (2, 7, 27),
    (2, 8, 31),
    (2, 9, 32),
    (2, 10, 40),
    (2, 11, 25),
    (2, 12, 43),
    (2, 13, 43),
    (2, 14, 39),
    (2, 15, 50),
    (2, 16, 53),
    (2, 17, 48),
    (2, 18, 57),
    (2, 19, 47),
    (2, 20, 54),
    (2, 21, 62),
    (2, 22, 63),
    (2, 23, 67),
    (3, 1, 3),
    (3, 2, 10),
    (3, 3, 12),
    (3, 4, 7),
    (3, 5, 22),
    (3, 6, 23),
    (3, 7, 27),
    (3, 8, 28),
    (3, 9, 32),
    (3, 10, 35),
    (3, 11, 24),
    (3, 12, 42),
    (3, 13, 42),
    (3, 14, 39),
    (3, 15, 50),
    (3, 16, 53),
    (3, 17, 48),
    (3, 18, 57),
    (3, 19, 47),
    (3, 20, 38),
    (3, 21, 60),
    (3, 22, 40),
    (3, 23, 67),
    (4, 1, 1),
    (4, 2, 9),
    (4, 3, 14),
    (4, 4, 18),
    (4, 5, 21),
    (4, 6, 13),
    (4, 7, 24),
    (4, 8, 29),
    (4, 9, 33),
    (4, 10, 36),
    (4, 11, 26),
    (4, 12, 42),
    (4, 13, 42),
    (4, 14, 39),
    (4, 15, 52),
    (4, 16, 53),
    (4, 17, 48),
    (4, 18, 59),
    (4, 19, 47),
    (4, 20, 38),
    (4, 21, 60),
    (4, 22, 63),
    (4, 23, 69),
    (5, 1, 1),
    (5, 2, 9),
    (5, 3, 15),
    (5, 4, 18),
    (5, 5, 21),
    (5, 6, 23),
    (5, 7, 25),
    (5, 8, 28),
    (5, 9, 34),
    (5, 10, 40),
    (5, 11, 26),
    (5, 12, 43),
    (5, 13, 43),
    (5, 14, 39),
    (5, 15, 50),
    (5, 16, 53),
    (5, 17, 48),
    (5, 18, 36),
    (5, 19, 61),
    (5, 20, 38),
    (5, 21, 58),
    (5, 22, 63),
    (5, 23, 65),
    (6, 1, 1),
    (6, 2, 6),
    (6, 3, 11),
    (6, 4, 18),
    (6, 5, 22),
    (6, 6, 13),
    (6, 7, 26),
    (6, 8, 29),
    (6, 9, 34),
    (6, 10, 40),
    (6, 11, 24),
    (6, 12, 42),
    (6, 13, 42),
    (6, 14, 39),
    (6, 15, 52),
    (6, 16, 54),
    (6, 17, 53),
    (6, 18, 36),
    (6, 19, 47),
    (6, 20, 38),
    (6, 21, 58),
    (6, 22, 63),
    (6, 23, 64),
    (7, 1, 2),
    (7, 2, 9),
    (7, 3, 11),
    (7, 4, 17),
    (7, 5, 21),
    (7, 6, 23),
    (7, 7, 24),
    (7, 8, 31),
    (7, 9, 20),
    (7, 10, 37),
    (7, 11, 41),
    (7, 12, 44),
    (7, 13, 44),
    (7, 14, 10),
    (7, 15, 52),
    (7, 16, 53),
    (7, 17, 56),
    (7, 18, 59),
    (7, 19, 61),
    (7, 20, 38),
    (7, 21, 60),
    (7, 22, 63),
    (7, 23, 69),
    (8, 1, 2),
    (8, 2, 7),
    (8, 3, 11),
    (8, 4, 16),
    (8, 5, 19),
    (8, 6, 18),
    (8, 7, 26),
    (8, 8, 29),
    (8, 9, 33),
    (8, 10, 37),
    (8, 11, 24),
    (8, 12, 46),
    (8, 13, 46),
    (8, 14, 35),
    (8, 15, 49),
    (8, 16, 54),
    (8, 17, 38),
    (8, 18, 59),
    (8, 19, 55),
    (8, 20, 62),
    (8, 21, 60),
    (8, 22, 61),
    (8, 23, 68),
    (9, 1, 4),
    (9, 2, 10),
    (9, 3, 15),
    (9, 4, 16),
    (9, 5, 20),
    (9, 6, 13),
    (9, 7, 26),
    (9, 8, 31),
    (9, 9, 33),
    (9, 10, 38),
    (9, 11, 24),
    (9, 12, 46),
    (9, 13, 46),
    (9, 14, 35),
    (9, 15, 49),
    (9, 16, 54),
    (9, 17, 56),
    (9, 18, 59),
    (9, 19, 47),
    (9, 20, 62),
    (9, 21, 58),
    (9, 22, 48),
    (9, 23, 70),
    (10, 1, 4),
    (10, 2, 8),
    (10, 3, 15),
    (10, 4, 16),
    (10, 5, 20),
    (10, 6, 13),
    (10, 7, 25),
    (10, 8, 28),
    (10, 9, 33),
    (10, 10, 35),
    (10, 11, 26),
    (10, 12, 46),
    (10, 13, 46),
    (10, 14, 10),
    (10, 15, 51),
    (10, 16, 55),
    (10, 17, 56),
    (10, 18, 59),
    (10, 19, 30),
    (10, 20, 62),
    (10, 21, 58),
    (10, 22, 48),
    (10, 23, 70),
    (11, 1, 2),
    (11, 2, 8),
    (11, 3, 15),
    (11, 4, 17),
    (11, 5, 20),
    (11, 6, 18),
    (11, 7, 25),
    (11, 8, 31),
    (11, 9, 32),
    (11, 10, 37),
    (11, 11, 26),
    (11, 12, 42),
    (11, 13, 42),
    (11, 14, 35),
    (11, 15, 51),
    (11, 16, 55),
    (11, 17, 56),
    (11, 18, 59),
    (11, 19, 30),
    (11, 20, 62),
    (11, 21, 60),
    (11, 22, 61),
    (11, 23, 68),
    (12, 1, 4),
    (12, 2, 7),
    (12, 3, 12),
    (12, 4, 17),
    (12, 5, 22),
    (12, 6, 11),
    (12, 7, 27),
    (12, 8, 31),
    (12, 9, 34),
    (12, 10, 35),
    (12, 11, 41),
    (12, 12, 44),
    (12, 13, 44),
    (12, 14, 37),
    (12, 15, 49),
    (12, 16, 55),
    (12, 17, 56),
    (12, 18, 57),
    (12, 19, 30),
    (12, 20, 54),
    (12, 21, 60),
    (12, 22, 61),
    (12, 23, 64),
    (13, 1, 1),
    (13, 2, 9),
    (13, 3, 14),
    (13, 4, 7),
    (13, 5, 19),
    (13, 6, 11),
    (13, 7, 24),
    (13, 8, 30),
    (13, 9, 32),
    (13, 10, 37),
    (13, 11, 41),
    (13, 12, 43),
    (13, 13, 43),
    (13, 14, 39),
    (13, 15, 51),
    (13, 16, 55),
    (13, 17, 56),
    (13, 18, 57),
    (13, 19, 47),
    (13, 20, 62),
    (13, 21, 58),
    (13, 22, 36),
    (13, 23, 68),
    (14, 1, 5),
    (14, 2, 6),
    (14, 3, 14),
    (14, 4, 8),
    (14, 5, 22),
    (14, 6, 11),
    (14, 7, 27),
    (14, 8, 29),
    (14, 9, 33),
    (14, 10, 40),
    (14, 11, 41),
    (14, 12, 45),
    (14, 13, 45),
    (14, 14, 39),
    (14, 15, 51),
    (14, 16, 54),
    (14, 17, 56),
    (14, 18, 57),
    (14, 19, 30),
    (14, 20, 62),
    (14, 21, 58),
    (14, 22, 61),
    (14, 23, 66),
    (15, 1, 5),
    (15, 2, 6),
    (15, 3, 14),
    (15, 4, 18),
    (15, 5, 20),
    (15, 6, 13),
    (15, 7, 27),
    (15, 8, 28),
    (15, 9, 33),
    (15, 10, 36),
    (15, 11, 41),
    (15, 12, 45),
    (15, 13, 45),
    (15, 14, 37),
    (15, 15, 52),
    (15, 16, 55),
    (15, 17, 56),
    (15, 18, 59),
    (15, 19, 47),
    (15, 20, 54),
    (15, 21, 58),
    (15, 22, 40),
    (15, 23, 64);

SELECT COUNT(*) AS total_asignaciones,
       COUNT(DISTINCT id_participante) AS total_interpretes
FROM propuesta_repartos;

-- Detectar asignaciones sin disponibilidad.
SELECT
    pr.id_representacion,
    pr.id_personaje,
    pr.id_participante
FROM propuesta_repartos AS pr
LEFT JOIN disponibilidades_representaciones AS dr
    ON pr.id_representacion = dr.id_representacion
    AND pr.id_participante = dr.id_participante
WHERE dr.id_participante IS NULL;

-- Validar intérpretes con varios personajes
-- en una misma representación.
-- Única combinación permitida: GETSÉ y SIMEÓ.

SELECT
    pr.id_representacion,
    pr.id_participante,
    GROUP_CONCAT(pe.nombre SEPARATOR ' / ') AS personajes,
    COUNT(*) AS total_personajes
FROM propuesta_repartos AS pr
INNER JOIN personajes AS pe
    ON pr.id_personaje = pe.id_personaje
GROUP BY
    pr.id_representacion,
    pr.id_participante
HAVING COUNT(*) > 1
ORDER BY pr.id_representacion;

-- Comprobar la distribución de representaciones
-- entre los intérpretes.
-- DISTINCT evita contabilizar dos veces
-- a quienes interpretan GETSÉ y SIMEÓ.

SELECT
    p.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS interprete,
    COUNT(DISTINCT pr.id_representacion) AS total_representaciones
FROM participantes AS p
INNER JOIN propuesta_repartos AS pr
    ON p.id_participante = pr.id_participante
GROUP BY
    p.id_participante,
    p.nombre,
    p.apellido_1,
    p.apellido_2
ORDER BY total_representaciones DESC, interprete;

-- Comparar las disponibilidades de cada intérprete
-- con las representaciones asignadas.

SELECT
    p.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS interprete,
    COUNT(DISTINCT dr.id_representacion) AS disponibles,
    COUNT(DISTINCT pr.id_representacion) AS asignadas
FROM participantes AS p
INNER JOIN disponibilidades_representaciones AS dr
    ON p.id_participante = dr.id_participante
LEFT JOIN propuesta_repartos AS pr
    ON dr.id_participante = pr.id_participante
    AND dr.id_representacion = pr.id_representacion
GROUP BY
    p.id_participante,
    p.nombre,
    p.apellido_1,
    p.apellido_2
ORDER BY asignadas ASC, disponibles DESC;

-- Revisar la distribución del personaje ANGELET.

SELECT
    pr.id_representacion,
    r.fecha,
    r.hora,
    p.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS interprete
FROM propuesta_repartos AS pr
INNER JOIN participantes AS p
    ON pr.id_participante = p.id_participante
INNER JOIN representaciones AS r
    ON pr.id_representacion = r.id_representacion
INNER JOIN personajes AS pe
    ON pr.id_personaje = pe.id_personaje
WHERE pe.nombre = 'ANGELET'
ORDER BY r.fecha, r.hora;

-- Buscar representaciones de ANGELET que Emma
-- podría asumir para equilibrar la rotación.

SELECT
    pr.id_representacion,
    r.fecha,
    r.hora,
    p.nombre,
    p.apellido_1,
    dr.origen
FROM propuesta_repartos AS pr
INNER JOIN disponibilidades_representaciones AS dr
    ON pr.id_representacion = dr.id_representacion
INNER JOIN representaciones AS r
    ON pr.id_representacion = r.id_representacion
INNER JOIN participantes AS p
    ON pr.id_participante = p.id_participante
WHERE pr.id_personaje = 23
    AND dr.id_participante = 65
    AND pr.id_participante IN (64, 68)
ORDER BY r.fecha, r.hora;

-- Reasignar una representación de Bruna a Emma
-- para equilibrar la rotación de ANGELET.

UPDATE propuesta_repartos
SET id_participante = 65
WHERE id_representacion = 6
    AND id_personaje = 23
    AND id_participante = 64
LIMIT 1;

-- Verificar el equilibrio del reparto de ANGELET
-- después de la reasignación.

SELECT
    p.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS interprete,
    COUNT(*) AS total_representaciones
FROM propuesta_repartos AS pr
INNER JOIN participantes AS p
    ON pr.id_participante = p.id_participante
WHERE pr.id_personaje = 23
GROUP BY
    p.id_participante,
    p.nombre,
    p.apellido_1,
    p.apellido_2
ORDER BY total_representaciones DESC, interprete;

-- Buscar representaciones de Josep que Ramon
-- podría asumir para equilibrar GETSÉ y SIMEÓ.

SELECT
    r.id_representacion,
    r.fecha,
    r.hora,
    dr.origen
FROM propuesta_repartos AS pr
INNER JOIN disponibilidades_representaciones AS dr
    ON pr.id_representacion = dr.id_representacion
INNER JOIN representaciones AS r
    ON pr.id_representacion = r.id_representacion
WHERE pr.id_personaje = 12
    AND pr.id_participante = 42
    AND dr.id_participante = 44
ORDER BY r.fecha, r.hora;

-- Reasignar conjuntamente GETSÉ y SIMEÓ
-- de Josep a Ramon para equilibrar la rotación.

UPDATE propuesta_repartos
SET id_participante = 44
WHERE id_representacion = 4
    AND id_personaje IN (12, 13)
    AND id_participante = 42
LIMIT 2;

-- Verificar el equilibrio de GETSÉ y SIMEÓ
-- después de la reasignación conjunta.

SELECT
    p.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS interprete,
    COUNT(DISTINCT pr.id_representacion) AS total_representaciones,
    COUNT(*) AS total_asignaciones
FROM propuesta_repartos AS pr
INNER JOIN participantes AS p
    ON pr.id_participante = p.id_participante
WHERE pr.id_personaje IN (12, 13)
GROUP BY
    p.id_participante,
    p.nombre,
    p.apellido_1,
    p.apellido_2
ORDER BY interprete;

-- Analizar la distribución de representaciones
-- por personaje e intérprete.

SELECT
    pe.nombre AS personaje,
    p.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS interprete,
    ap.experiencia,
    COUNT(pr.id_representacion) AS total_representaciones
FROM actores_personajes AS ap
INNER JOIN personajes AS pe
    ON ap.id_personaje = pe.id_personaje
INNER JOIN participantes AS p
    ON ap.id_participante = p.id_participante
LEFT JOIN propuesta_repartos AS pr
    ON ap.id_participante = pr.id_participante
    AND ap.id_personaje = pr.id_personaje
GROUP BY
    pe.nombre,
    p.id_participante,
    p.nombre,
    p.apellido_1,
    p.apellido_2,
    ap.experiencia
ORDER BY personaje, total_representaciones DESC, interprete;

-- Analizar las asignaciones según la experiencia
-- del intérprete en el personaje asignado.

SELECT
    CASE
        WHEN ap.experiencia = 1 THEN 'Con experiencia'
        ELSE 'Sin experiencia'
    END AS nivel_experiencia,
    COUNT(*) AS total_asignaciones,
    COUNT(DISTINCT pr.id_participante) AS total_interpretes
FROM propuesta_repartos AS pr
INNER JOIN actores_personajes AS ap
    ON pr.id_participante = ap.id_participante
    AND pr.id_personaje = ap.id_personaje
GROUP BY ap.experiencia;

-- Detectar intérpretes asignados a personajes
-- que no tienen registrados en actores_personajes.

SELECT
    pr.id_representacion,
    pr.id_participante,
    pr.id_personaje
FROM propuesta_repartos AS pr
LEFT JOIN actores_personajes AS ap
    ON pr.id_participante = ap.id_participante
    AND pr.id_personaje = ap.id_personaje
WHERE ap.id_participante IS NULL;

-- Detectar personajes sin asignación o con
-- más de un intérprete por representación.

SELECT
    r.id_representacion,
    r.fecha,
    r.hora,
    pe.nombre AS personaje,
    COUNT(pr.id_participante) AS total_interpretes
FROM representaciones AS r
CROSS JOIN personajes AS pe
LEFT JOIN propuesta_repartos AS pr
    ON r.id_representacion = pr.id_representacion
    AND pe.id_personaje = pr.id_personaje
GROUP BY
    r.id_representacion,
    r.fecha,
    r.hora,
    pe.id_personaje,
    pe.nombre
HAVING COUNT(pr.id_participante) <> 1
ORDER BY r.fecha, r.hora, personaje;

-- Detectar asignaciones simultáneas incompatibles.
-- Se excluye la combinación permitida GETSÉ y SIMEÓ.

SELECT
    pr.id_representacion,
    pr.id_participante,
    GROUP_CONCAT(pe.nombre SEPARATOR ' / ') AS personajes,
    COUNT(*) AS total_personajes
FROM propuesta_repartos AS pr
INNER JOIN personajes AS pe
    ON pr.id_personaje = pe.id_personaje
GROUP BY
    pr.id_representacion,
    pr.id_participante
HAVING COUNT(*) > 1
    AND NOT (
        COUNT(*) = 2
        AND COUNT(DISTINCT pr.id_personaje) = 2
        AND SUM(pr.id_personaje IN (12, 13)) = 2
    );

    -- Comprobar que GETSÉ y SIMEÓ son interpretados
-- por la misma persona en cada representación.

SELECT
    pr.id_representacion,
    COUNT(*) AS total_asignaciones,
    COUNT(DISTINCT pr.id_participante) AS total_interpretes
FROM propuesta_repartos AS pr
WHERE pr.id_personaje IN (12, 13)
GROUP BY pr.id_representacion
HAVING COUNT(*) <> 2
    OR COUNT(DISTINCT pr.id_participante) <> 1;

-- Validar nuevamente las disponibilidades
-- después de las reasignaciones realizadas
-- para equilibrar la rotación.

SELECT
    pr.id_representacion,
    pr.id_personaje,
    pr.id_participante
FROM propuesta_repartos AS pr
LEFT JOIN disponibilidades_representaciones AS dr
    ON pr.id_representacion = dr.id_representacion
    AND pr.id_participante = dr.id_participante
WHERE dr.id_participante IS NULL;

-- Incorporar las asignaciones artísticas
-- previamente validadas a la tabla definitiva.

INSERT INTO repartos (
    id_representacion,
    id_personaje,
    id_participante
)
SELECT
    id_representacion,
    id_personaje,
    id_participante
FROM propuesta_repartos;

-- Verificar los registros del reparto definitivo.

SELECT
    COUNT(*) AS total_asignaciones,
    COUNT(DISTINCT id_participante) AS total_interpretes,
    COUNT(DISTINCT id_representacion) AS total_representaciones,
    COUNT(DISTINCT id_personaje) AS total_personajes
FROM repartos;

-- =====================================================
-- PLANIFICACIÓN DEL REPARTO TÉCNICO
-- =====================================================

-- Contabilizar los técnicos por especialidad.

SELECT
    e.id_especialidad,
    e.nombre AS especialidad,
    COUNT(te.id_participante) AS total_tecnicos
FROM especialidades AS e
LEFT JOIN tecnicos_especialidades AS te
    ON e.id_especialidad = te.id_especialidad
GROUP BY
    e.id_especialidad,
    e.nombre
ORDER BY e.id_especialidad;

-- Identificar participantes que ejercen
-- funciones artísticas y técnicas.

SELECT id_participante
FROM actores_actrices

INTERSECT

SELECT id_participante
FROM tecnicos;

-- Identificar técnicos que no ejercen
-- funciones artísticas.

SELECT id_participante
FROM tecnicos

EXCEPT

SELECT id_participante
FROM actores_actrices;

-- Ampliar las disponibilidades a todos los participantes,
-- tanto actores como técnicos.
-- Sustituir la clave foránea existente.

ALTER TABLE disponibilidades_representaciones
    DROP FOREIGN KEY disponibilidades_representaciones_ibfk_1,
    ADD CONSTRAINT fk_disponibilidades_participantes
        FOREIGN KEY (id_participante)
        REFERENCES participantes (id_participante);

   -- Verificar la nueva estructura de disponibilidades.

SHOW CREATE TABLE disponibilidades_representaciones;

-- Comprobar que se conservan los registros existentes.

SELECT
    origen,
    COUNT(*) AS total_disponibilidades
FROM disponibilidades_representaciones
GROUP BY origen;     

-- Generar disponibilidades simuladas para los
-- participantes exclusivamente técnicos.
-- Excluir a quienes también son intérpretes.

INSERT INTO disponibilidades_representaciones (
    id_participante,
    id_representacion,
    origen
)
SELECT
    t.id_participante,
    r.id_representacion,
    'Simulada'
FROM tecnicos AS t
CROSS JOIN representaciones AS r
WHERE t.id_participante IN (
    SELECT id_participante
    FROM tecnicos

    EXCEPT

    SELECT id_participante
    FROM actores_actrices
);

-- Verificar las disponibilidades de cada técnico
-- después de incorporar los datos simulados.

SELECT
    t.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS tecnico,
    COUNT(dr.id_representacion) AS total_disponibilidades
FROM tecnicos AS t
INNER JOIN participantes AS p
    ON t.id_participante = p.id_participante
LEFT JOIN disponibilidades_representaciones AS dr
    ON t.id_participante = dr.id_participante
GROUP BY
    t.id_participante,
    p.nombre,
    p.apellido_1,
    p.apellido_2
ORDER BY t.id_participante;

-- Identificar candidatos técnicos disponibles
-- que no tengan asignaciones artísticas
-- en la misma representación.

WITH candidatos_tecnicos AS (
    SELECT
        dr.id_representacion,
        te.id_participante,
        te.id_especialidad
    FROM disponibilidades_representaciones AS dr
    INNER JOIN tecnicos_especialidades AS te
        ON dr.id_participante = te.id_participante
    LEFT JOIN repartos AS r
        ON dr.id_representacion = r.id_representacion
        AND dr.id_participante = r.id_participante
    WHERE r.id_participante IS NULL
)
SELECT
    ct.id_representacion,
    e.nombre AS especialidad,
    COUNT(*) AS total_candidatos
FROM candidatos_tecnicos AS ct
INNER JOIN especialidades AS e
    ON ct.id_especialidad = e.id_especialidad
GROUP BY
    ct.id_representacion,
    e.id_especialidad,
    e.nombre
ORDER BY
    ct.id_representacion,
    e.id_especialidad;

   -- Obtener los candidatos técnicos disponibles
-- sin conflictos con el reparto artístico.
-- Priorizar las especialidades con menos candidatos.

SELECT
    dr.id_representacion,
    te.id_especialidad,
    e.nombre AS especialidad,
    te.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS tecnico,
    dr.origen,
    COUNT(*) OVER (
        PARTITION BY dr.id_representacion, te.id_especialidad
    ) AS total_candidatos
FROM disponibilidades_representaciones AS dr
INNER JOIN tecnicos_especialidades AS te
    ON dr.id_participante = te.id_participante
INNER JOIN participantes AS p
    ON te.id_participante = p.id_participante
INNER JOIN especialidades AS e
    ON te.id_especialidad = e.id_especialidad
LEFT JOIN repartos AS r
    ON dr.id_representacion = r.id_representacion
    AND dr.id_participante = r.id_participante
WHERE r.id_participante IS NULL
ORDER BY
    total_candidatos,
    dr.id_representacion,
    te.id_especialidad,
    te.id_participante; 

    -- Crear una tabla provisional para preparar
-- y validar el reparto técnico.

CREATE TABLE propuesta_repartos_tecnicos (
    id_representacion INT NOT NULL,
    id_participante INT NOT NULL,
    id_especialidad INT NOT NULL,
    PRIMARY KEY (id_representacion, id_participante),
    FOREIGN KEY (id_representacion)
        REFERENCES representaciones (id_representacion),
    FOREIGN KEY (id_participante, id_especialidad)
        REFERENCES tecnicos_especialidades (
            id_participante, id_especialidad
        )
);

-- Generar una rotación equilibrada de los técnicos
-- de vestuario, luces y sonido.
-- FUNCIONES MATEMÁTICAS: PENDIENTES DE ESTUDIO
--
-- MOD(dividendo, divisor):
-- Devuelve el resto de una división.
-- Ejemplo: MOD(7, 3) = 1.
-- Permite generar ciclos de rotación: 0, 1, 2.
--
-- FLOOR(numero):
-- Redondea hacia abajo al entero más próximo.
-- Ejemplo: FLOOR(2.8) = 2.
-- Permite agrupar a los técnicos de vestuario
-- en parejas.
--
-- Aplicación en Pastorets:
-- Distribuir equitativamente los turnos técnicos
-- mediante una rotación cíclica.
--
-- Pendiente: estudiar y practicar ambas funciones.

INSERT INTO propuesta_repartos_tecnicos (
    id_representacion,
    id_participante,
    id_especialidad
)
SELECT
    dr.id_representacion,
    te.id_participante,
    te.id_especialidad
FROM disponibilidades_representaciones AS dr
INNER JOIN tecnicos_especialidades AS te
    ON dr.id_participante = te.id_participante
WHERE
    (
        te.id_especialidad = 1
        AND MOD(dr.id_representacion - 1, 3)
            = FLOOR((te.id_participante - 72) / 2)
    )
    OR (
        te.id_especialidad = 3
        AND MOD(dr.id_representacion - 1, 3)
            = te.id_participante - 80
    )
    OR (
        te.id_especialidad = 4
        AND MOD(dr.id_representacion - 1, 3)
            = te.id_participante - 83
    );

-- Verificar el equilibrio de los turnos técnicos.

SELECT
    e.nombre AS especialidad,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS tecnico,
    COUNT(*) AS total_representaciones
FROM propuesta_repartos_tecnicos AS prt
INNER JOIN participantes AS p
    ON prt.id_participante = p.id_participante
INNER JOIN especialidades AS e
    ON prt.id_especialidad = e.id_especialidad
GROUP BY
    e.nombre,
    p.id_participante,
    p.nombre,
    p.apellido_1,
    p.apellido_2
ORDER BY especialidad, tecnico;

-- Analizar la carga artística del personal de regiduría
-- para equilibrar posteriormente los turnos técnicos.

SELECT
    te.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS regidora,
    COUNT(DISTINCT r.id_representacion) AS total_artisticas
FROM tecnicos_especialidades AS te
INNER JOIN participantes AS p
    ON te.id_participante = p.id_participante
LEFT JOIN repartos AS r
    ON te.id_participante = r.id_participante
WHERE te.id_especialidad = 2
GROUP BY
    te.id_participante,
    p.nombre,
    p.apellido_1,
    p.apellido_2
ORDER BY total_artisticas DESC, regidora;

-- Obtener las regidoras disponibles para cada representación.
-- Excluir a las que tienen una asignación artística
-- en esa misma representación.

WITH candidatas_regidoria AS (
    SELECT
        dr.id_representacion,
        dr.id_participante
    FROM disponibilidades_representaciones AS dr
    INNER JOIN tecnicos_especialidades AS te
        ON dr.id_participante = te.id_participante
    WHERE te.id_especialidad = 2
        AND NOT EXISTS (
            SELECT 1
            FROM repartos AS r
            WHERE r.id_representacion = dr.id_representacion
                AND r.id_participante = dr.id_participante
        )
)
SELECT
    id_representacion,
    id_participante
FROM candidatas_regidoria
ORDER BY id_representacion, id_participante;

USE pastorets_2026;

-- PASO 55: Comprobar la asignación de SANT GABRIEL a REGIDURIA.
-- Cada representación debe contar con dos regidoras.
-- Una de ellas debe ser obligatoriamente la actriz
-- que interpreta a SANT GABRIEL.
-- Resultado esperado: 15 registros.
-- Esta consulta no modifica ningún dato.

SELECT
    prt.id_representacion,
    prt.id_participante,
    prt.id_especialidad
FROM propuesta_repartos_tecnicos AS prt
INNER JOIN repartos AS r
    ON prt.id_representacion = r.id_representacion
    AND prt.id_participante = r.id_participante
WHERE prt.id_especialidad = 2
    AND r.id_personaje = 15
ORDER BY prt.id_representacion;

USE pastorets_2026;

-- PASO 56: Asignar a SANT GABRIEL como regidora.
-- La actriz que interpreta a SANT GABRIEL
-- ejercerá también de regidora en esa representación.
-- Esta combinación artística y técnica está permitida
-- y es obligatoria según las reglas de negocio.
-- Resultado esperado: 15 registros insertados.

INSERT INTO propuesta_repartos_tecnicos (
    id_representacion,
    id_participante,
    id_especialidad
)
SELECT
    r.id_representacion,
    r.id_participante,
    te.id_especialidad
FROM repartos AS r
INNER JOIN tecnicos_especialidades AS te
    ON r.id_participante = te.id_participante
WHERE r.id_personaje = 15
    AND te.id_especialidad = 2;

-- PASO 57: Comprobar las asignaciones técnicas por especialidad.
-- Antes de incorporar la segunda regidora de cada representación.
-- Resultado esperado: 75 asignaciones técnicas.

SELECT
    e.nombre AS especialidad,
    COUNT(*) AS total_asignaciones
FROM propuesta_repartos_tecnicos AS prt
INNER JOIN especialidades AS e
    ON prt.id_especialidad = e.id_especialidad
GROUP BY e.id_especialidad, e.nombre
ORDER BY e.id_especialidad;

-- PASO 58: Comprobar la carga de trabajo de las regidoras.
-- Contabilizar las asignaciones artísticas y técnicas
-- para distribuir equilibradamente los turnos pendientes.
-- COALESCE() sustituye los valores NULL por 0.
-- Resultado esperado: 8 regidoras.

WITH carga_artistica AS (
    SELECT
        id_participante,
        COUNT(*) AS total
    FROM repartos
    GROUP BY id_participante
),
carga_tecnica AS (
    SELECT
        id_participante,
        COUNT(*) AS total
    FROM propuesta_repartos_tecnicos
    WHERE id_especialidad = 2
    GROUP BY id_participante
)
SELECT
    p.id_participante,
    p.nombre,
    COALESCE(ca.total, 0) AS asignaciones_artisticas,
    COALESCE(ct.total, 0) AS asignaciones_tecnicas,
    COALESCE(ca.total, 0) + COALESCE(ct.total, 0)
        AS total_asignaciones
FROM participantes AS p
INNER JOIN tecnicos_especialidades AS te
    ON p.id_participante = te.id_participante
LEFT JOIN carga_artistica AS ca
    ON p.id_participante = ca.id_participante
LEFT JOIN carga_tecnica AS ct
    ON p.id_participante = ct.id_participante
WHERE te.id_especialidad = 2
ORDER BY total_asignaciones DESC;

-- PASO 59: Asignar la segunda regidora de cada representación.
-- Respetar la disponibilidad y evitar coincidencias artísticas.
-- Priorizar a las regidoras con menor carga de trabajo.
-- Resultado esperado: 15 registros insertados.

INSERT INTO propuesta_repartos_tecnicos (
    id_representacion,
    id_participante,
    id_especialidad
)
VALUES
    (1, 50, 2),
    (2, 78, 2),
    (3, 79, 2),
    (4, 78, 2),
    (5, 79, 2),
    (6, 78, 2),
    (7, 49, 2),
    (8, 79, 2),
    (9, 78, 2),
    (10, 79, 2),
    (11, 78, 2),
    (12, 79, 2),
    (13, 78, 2),
    (14, 79, 2),
    (15, 78, 2);

    -- PASO 60: Validar la cobertura técnica por representación.
-- Cada representación debe tener:
-- 2 técnicos de vestuario.
-- 2 regidoras.
-- 1 técnico de luces.
-- 1 técnico de sonido.
-- Resultado esperado: 15 representaciones con 6 asignaciones.

SELECT
    r.id_representacion,
    r.fecha,
    r.hora,
    SUM(CASE WHEN prt.id_especialidad = 1 THEN 1 ELSE 0 END) AS vestuario,
    SUM(CASE WHEN prt.id_especialidad = 2 THEN 1 ELSE 0 END) AS regidoria,
    SUM(CASE WHEN prt.id_especialidad = 3 THEN 1 ELSE 0 END) AS luces,
    SUM(CASE WHEN prt.id_especialidad = 4 THEN 1 ELSE 0 END) AS sonido,
    COUNT(prt.id_participante) AS total_tecnicos
FROM representaciones AS r
LEFT JOIN propuesta_repartos_tecnicos AS prt
    ON r.id_representacion = prt.id_representacion
GROUP BY r.id_representacion, r.fecha, r.hora
ORDER BY r.fecha, r.hora;

-- PASO 61: Detectar incompatibilidades entre repartos
-- artísticos y técnicos en una misma representación.
-- Excluir la combinación permitida SANT GABRIEL y REGIDURIA.
-- Resultado esperado: 0 registros.

SELECT
    prt.id_representacion,
    prt.id_participante,
    p.nombre,
    pe.nombre AS personaje,
    e.nombre AS especialidad
FROM propuesta_repartos_tecnicos AS prt
INNER JOIN repartos AS r
    ON prt.id_representacion = r.id_representacion
    AND prt.id_participante = r.id_participante
INNER JOIN participantes AS p
    ON prt.id_participante = p.id_participante
INNER JOIN personajes AS pe
    ON r.id_personaje = pe.id_personaje
INNER JOIN especialidades AS e
    ON prt.id_especialidad = e.id_especialidad
WHERE NOT (
    r.id_personaje = 15
    AND prt.id_especialidad = 2
)
ORDER BY prt.id_representacion;

-- PASO 62: Verificar las dos regidoras por representación.
-- Una de ellas debe interpretar SANT GABRIEL.
-- Resultado esperado: 0 registros.

SELECT
    prt.id_representacion,
    COUNT(prt.id_participante) AS total_regidoras,
    SUM(
        CASE
            WHEN r.id_personaje = 15 THEN 1
            ELSE 0
        END
    ) AS sant_gabriel_regidora
FROM propuesta_repartos_tecnicos AS prt
LEFT JOIN repartos AS r
    ON prt.id_representacion = r.id_representacion
    AND prt.id_participante = r.id_participante
    AND r.id_personaje = 15
WHERE prt.id_especialidad = 2
GROUP BY prt.id_representacion
HAVING COUNT(prt.id_participante) <> 2
    OR SUM(
        CASE
            WHEN r.id_personaje = 15 THEN 1
            ELSE 0
        END
    ) <> 1
ORDER BY prt.id_representacion;

-- PASO 63: Auditoría final de la propuesta técnica.
-- Resultado esperado: 90 asignaciones y 15 representaciones.

SELECT
    COUNT(*) AS total_asignaciones,
    COUNT(DISTINCT id_representacion) AS total_representaciones,
    COUNT(DISTINCT id_participante) AS total_tecnicos
FROM propuesta_repartos_tecnicos;

-- PASO 64: Comprobar el estado de la tabla definitiva.

SELECT
    COUNT(*) AS total_asignaciones
FROM repartos_tecnicos;

-- PASO 65: Revisar la estructura de la tabla definitiva.

SHOW CREATE TABLE repartos_tecnicos;

-- PASO 66: Iniciar una transacción.
-- NOTA DE ESTUDIO:
-- START TRANSACTION, COMMIT y ROLLBACK son instrucciones
-- para gestionar transacciones en MySQL.
-- Permiten controlar un conjunto de operaciones DML.
-- START TRANSACTION: inicia la transacción.
-- COMMIT: confirma los cambios.
-- ROLLBACK: revierte los cambios no confirmados.
-- PENDIENTE: estudiar y practicar estas instrucciones en clase.
START TRANSACTION;

-- Insertar las 90 asignaciones técnicas validadas.
INSERT INTO repartos_tecnicos (
    id_representacion,
    id_participante,
    id_especialidad
)
SELECT
    id_representacion,
    id_participante,
    id_especialidad
FROM propuesta_repartos_tecnicos;

-- PASO 66: Verificar los registros insertados.

SELECT
    COUNT(*) AS total_asignaciones,
    COUNT(DISTINCT id_representacion) AS total_representaciones
FROM repartos_tecnicos;

-- NOTA DE ESTUDIO: GESTIÓN DE TRANSACCIONES.
-- Estas instrucciones se utilizan para controlar operaciones DML.
--
-- START TRANSACTION: inicia una transacción.
-- COMMIT: confirma definitivamente los cambios.
-- ROLLBACK: revierte los cambios no confirmados.
--
-- PENDIENTE DE ESTUDIO:
-- Repasar estas tres instrucciones con Rita.
-- No consta que se hayan explicado en clase.

-- PASO 67: Confirmar las asignaciones técnicas.
-- Los 90 registros han sido verificados.
COMMIT;

-- PASO 68: Verificación definitiva.

SELECT
    COUNT(*) AS total_asignaciones,
    COUNT(DISTINCT id_representacion) AS total_representaciones
FROM repartos_tecnicos;

-- =====================================================
-- MEJORA DE RESTRICCIONES DE INTEGRIDAD
-- =====================================================

-- Impedir nombres de personajes duplicados.
ALTER TABLE personajes
ADD CONSTRAINT uq_personajes_nombre UNIQUE (nombre);

-- Garantizar que la experiencia solo admita 0 o 1.
-- 0: sin experiencia en el personaje.
-- 1: con experiencia en el personaje.
ALTER TABLE actores_personajes
ADD CONSTRAINT chk_actores_personajes_experiencia
CHECK (experiencia IN (0, 1));

-- Impedir ensayos duplicados en fecha, hora y lugar.
-- Permitir ensayos simultáneos en lugares diferentes.
ALTER TABLE ensayos
ADD CONSTRAINT uq_ensayos_fecha_hora_lugar
UNIQUE (fecha, hora, lugar);

-- Eliminar la redundancia de nombres de personajes.
-- Registrar la causa real de la incompatibilidad.
UPDATE incompatibilidades_personajes
SET motivo = 'COMPARTEN ESCENA Y REQUIEREN INTÉRPRETES DIFERENTES'
WHERE (id_personaje_1, id_personaje_2)
IN ((2, 4), (2, 14), (3, 6));


-- Simplificar la clave primaria de repartos_tecnicos.s
-- Un técnico puede conocer varias especialidades,
-- pero solo desempeñar una por representación.
ALTER TABLE repartos_tecnicos
DROP PRIMARY KEY,
ADD PRIMARY KEY (id_representacion, id_participante);

-- Eliminar el índice UNIQUE redundante.
-- La clave primaria ya garantiza esta unicidad.
ALTER TABLE repartos_tecnicos
DROP INDEX id_representacion;

USE pastorets_2026;

-- =================================
-- VISTAS OBLIGATORIAS DE LA RÚBRICA
-- =================================

-- VISTA 1: Información de la estructura de las tablas.
-- Permite consultar el diccionario de datos del proyecto.
-- Facilita la documentación y revisión de la estructura
-- de la base de datos sin inspeccionar cada tabla.

CREATE OR REPLACE VIEW info_tablas AS
SELECT
    TABLE_NAME AS 'Tabla',
    COLUMN_NAME AS 'Campo',
    DATA_TYPE AS 'Tipo',
    CHARACTER_MAXIMUM_LENGTH AS 'Tamano',
    COLUMN_KEY AS 'Claves',
    COLUMN_COMMENT AS 'Comentarios del campo'
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'pastorets_2026';

-- VISTA 2: Número de registros de cada tabla.
-- Permite controlar el número exacto de registros
-- de las 19 tablas operativas y las 7 auxiliares.
-- Facilita la auditoría, la validación de los datos
-- y el cumplimiento del mínimo de registros de la rúbrica.
-- El recuento se actualiza al consultar la vista.

CREATE OR REPLACE VIEW registros_tablas AS
SELECT 'actores_actrices' AS tabla, COUNT(*) AS registros
FROM actores_actrices

UNION

SELECT 'actores_personajes', COUNT(*)
FROM actores_personajes

UNION

SELECT 'convocatorias_actores', COUNT(*)
FROM convocatorias_actores

UNION

SELECT 'convocatorias_tecnicos', COUNT(*)
FROM convocatorias_tecnicos

UNION

SELECT 'disponibilidades_representaciones', COUNT(*)
FROM disponibilidades_representaciones

UNION

SELECT 'ensayos', COUNT(*)
FROM ensayos

UNION

SELECT 'ensayos_escenas', COUNT(*)
FROM ensayos_escenas

UNION

SELECT 'escenas', COUNT(*)
FROM escenas

UNION

SELECT 'escenas_personajes', COUNT(*)
FROM escenas_personajes

UNION

SELECT 'especialidades', COUNT(*)
FROM especialidades

UNION

SELECT 'incompatibilidades_personajes', COUNT(*)
FROM incompatibilidades_personajes

UNION

SELECT 'participantes', COUNT(*)
FROM participantes

UNION

SELECT 'personajes', COUNT(*)
FROM personajes

UNION

SELECT 'preferencias_ensayos', COUNT(*)
FROM preferencias_ensayos

UNION

SELECT 'propuesta_convocatorias_revision', COUNT(*)
FROM propuesta_convocatorias_revision

UNION

SELECT 'propuesta_repartos', COUNT(*)
FROM propuesta_repartos

UNION

SELECT 'propuesta_repartos_tecnicos', COUNT(*)
FROM propuesta_repartos_tecnicos

UNION

SELECT 'repartos', COUNT(*)
FROM repartos

UNION

SELECT 'repartos_tecnicos', COUNT(*)
FROM repartos_tecnicos

UNION

SELECT 'representaciones', COUNT(*)
FROM representaciones

UNION

SELECT 'respaldo_convocatorias_validadas', COUNT(*)
FROM respaldo_convocatorias_validadas

UNION

SELECT 'respaldo_propuesta_convocatorias', COUNT(*)
FROM respaldo_propuesta_convocatorias

UNION

SELECT 'respaldo_propuesta_convocatorias_final', COUNT(*)
FROM respaldo_propuesta_convocatorias_final

UNION

SELECT 'respaldo_propuesta_convocatorias_v2', COUNT(*)
FROM respaldo_propuesta_convocatorias_v2

UNION

SELECT 'tecnicos', COUNT(*)
FROM tecnicos

UNION

SELECT 'tecnicos_especialidades', COUNT(*)
FROM tecnicos_especialidades;

-- VISTA 3: Estructura general de la base de datos.
-- Permite consultar los objetos existentes en el esquema.
-- Facilita la documentación, el mantenimiento y la auditoría.
-- Utiliza UNION para combinar la información del
-- diccionario de datos de MySQL.

CREATE OR REPLACE VIEW estructura_bbdd AS
SELECT
    TABLE_NAME AS Objeto,
    TABLE_TYPE AS Tipo
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'pastorets_2026'

UNION

SELECT
    TRIGGER_NAME,
    'TRIGGER'
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'pastorets_2026'

UNION

SELECT
    ROUTINE_NAME,
    ROUTINE_TYPE
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'pastorets_2026';

-- AJUSTE DE CONVOCATORIAS DE FÚRIES
-- Garantizar la participación de Nora Vila Font
-- respetando su disponibilidad y la cobertura de personajes.

-- Ensayo ordinario del 10/12: GOLOSIA.

UPDATE convocatorias_actores
SET id_participante = 60
WHERE id_ensayo = 12
    AND id_participante = 58
    AND id_personaje = (
        SELECT id_personaje
        FROM personajes
        WHERE nombre = 'GOLOSIA'
    );

-- Ensayo general del 15/12: GOLOSIA.
UPDATE convocatorias_actores
SET id_participante = 60
WHERE id_ensayo = 14
    AND id_participante = 36
    AND id_personaje = (
        SELECT id_personaje
        FROM personajes
        WHERE nombre = 'GOLOSIA'
    );

-- ==========================================
-- 15 CONSULTAS PARA LA PRESENTACIÓN
-- ==========================================

-- CONSULTA 1. Calendario de representaciones.
-- Mostrar las funciones ordenadas por fecha y hora.

SELECT
    id_representacion,
    fecha,
    hora,
    lugar
FROM representaciones
ORDER BY fecha, hora;

-- CONSULTA 2. Calendario de ensayos generales.
-- Mostrar únicamente los ensayos de tipo General.

SELECT
    id_ensayo,
    fecha,
    hora,
    lugar
FROM ensayos
WHERE tipo = 'General'
ORDER BY fecha, hora;

-- CONSULTA 3. Reparto artístico por representación.
-- Permite a dirección consultar el reparto de cada función.

SELECT
    r.id_representacion,
    r.fecha,
    r.hora,
    pe.nombre AS personaje,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS interprete
FROM repartos AS re
INNER JOIN representaciones AS r
    ON re.id_representacion = r.id_representacion
INNER JOIN personajes AS pe
    ON re.id_personaje = pe.id_personaje
INNER JOIN participantes AS p
    ON re.id_participante = p.id_participante
ORDER BY r.fecha, r.hora, pe.nombre;

-- CONSULTA 4. Reparto técnico por representación.
-- Permite consultar los responsables técnicos de cada función.

SELECT
    r.id_representacion,
    r.fecha,
    r.hora,
    e.nombre AS especialidad,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS tecnico
FROM repartos_tecnicos AS rt
INNER JOIN representaciones AS r
    ON rt.id_representacion = r.id_representacion
INNER JOIN especialidades AS e
    ON rt.id_especialidad = e.id_especialidad
INNER JOIN participantes AS p
    ON rt.id_participante = p.id_participante
ORDER BY r.fecha, r.hora, e.nombre, tecnico;

-- CONSULTA 5. Capacidades artísticas de cada intérprete.
-- Permite conocer las alternativas de reparto y sustitución.

SELECT
    p.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS interprete,
    GROUP_CONCAT(
        pe.nombre ORDER BY pe.nombre SEPARATOR ', '
    ) AS personajes,
    COUNT(ap.id_personaje) AS total_personajes
FROM actores_personajes AS ap
INNER JOIN participantes AS p
    ON ap.id_participante = p.id_participante
INNER JOIN personajes AS pe
    ON ap.id_personaje = pe.id_personaje
GROUP BY
    p.id_participante,
    p.nombre,
    p.apellido_1,
    p.apellido_2
ORDER BY p.apellido_1, p.apellido_2, p.nombre;

-- CONSULTA 6. Número de ensayos convocados por intérprete.
-- Permite controlar la carga de ensayos de cada actor.
-- DISTINCT evita contar dos veces un mismo ensayo
-- cuando el intérprete tiene varios personajes convocados.

SELECT
    p.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS interprete,
    COUNT(DISTINCT CASE
        WHEN e.tipo = 'Ordinario' THEN e.id_ensayo
    END) AS ordinarios,
    COUNT(DISTINCT CASE
        WHEN e.tipo = 'General' THEN e.id_ensayo
    END) AS generales,
    COUNT(DISTINCT e.id_ensayo) AS total_ensayos
FROM actores_actrices AS aa
INNER JOIN participantes AS p
    ON aa.id_participante = p.id_participante
LEFT JOIN convocatorias_actores AS ca
    ON aa.id_participante = ca.id_participante
LEFT JOIN ensayos AS e
    ON ca.id_ensayo = e.id_ensayo
GROUP BY
    p.id_participante,
    p.nombre,
    p.apellido_1,
    p.apellido_2
ORDER BY total_ensayos DESC, interprete;

-- CONSULTA 7. Tablas con mayor volumen de datos.
-- Utilizar la vista registros_tablas para analizar
-- el volumen de información almacenada.

SELECT
    tabla,
    registros
FROM registros_tablas
WHERE registros > 100
ORDER BY registros DESC;

-- CONSULTA 8. Participantes con doble función.
-- Identificar a quienes pertenecen a ambos subtipos.

SELECT
    p.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS participante
FROM participantes AS p
WHERE p.id_participante IN (
    SELECT id_participante
    FROM actores_actrices

    INTERSECT

    SELECT id_participante
    FROM tecnicos
)
ORDER BY participante;

-- CONSULTA 9. Participantes exclusivamente técnicos.
-- Identificar a los técnicos que no pertenecen
-- al subtipo actores_actrices.

SELECT
    p.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS participante
FROM participantes AS p
WHERE p.id_participante IN (
    SELECT id_participante
    FROM tecnicos

    EXCEPT

    SELECT id_participante
    FROM actores_actrices
)
ORDER BY participante;

-- CONSULTA 10. Control individual del mínimo de ensayos.
-- Aplicar las excepciones de ANGELETS y FÚRIES.
-- Los intérpretes mixtos mantienen el mínimo ordinario.

WITH requisitos AS (
    SELECT
        ap.id_participante,
        MAX(CASE
            WHEN pe.nombre IN (
                'AVARÍCIA', 'ENVEJA', 'GOLOSIA',
                'IRA', 'LUXÚRIA', 'PERESA', 'SUPÈRBIA',
                'ANGELET'
            ) THEN 0
            ELSE 3
        END) AS minimo_ordinarios
    FROM actores_personajes AS ap
    INNER JOIN personajes AS pe
        ON ap.id_personaje = pe.id_personaje
    GROUP BY ap.id_participante
)
SELECT
    p.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS interprete,
    r.minimo_ordinarios,
    COUNT(DISTINCT CASE
        WHEN e.tipo = 'Ordinario' THEN e.id_ensayo
    END) AS ordinarios,
    COUNT(DISTINCT CASE
        WHEN e.tipo = 'General' THEN e.id_ensayo
    END) AS generales
FROM requisitos AS r
INNER JOIN participantes AS p
    ON r.id_participante = p.id_participante
LEFT JOIN convocatorias_actores AS ca
    ON p.id_participante = ca.id_participante
LEFT JOIN ensayos AS e
    ON ca.id_ensayo = e.id_ensayo
GROUP BY
    p.id_participante,
    p.nombre,
    p.apellido_1,
    p.apellido_2,
    r.minimo_ordinarios
HAVING ordinarios < r.minimo_ordinarios
    OR generales < 1
ORDER BY interprete;

-- CONSULTA 11. Cobertura colectiva de FÚRIES.
-- Comprobar la presencia de los siete personajes
-- en cada ensayo desde el 7 de diciembre.

SELECT
    e.id_ensayo,
    e.fecha,
    e.tipo,
    COUNT(DISTINCT pe.id_personaje) AS total_furias,
    GROUP_CONCAT(
        DISTINCT pe.nombre ORDER BY pe.nombre SEPARATOR ', '
    ) AS furias
FROM ensayos AS e
LEFT JOIN convocatorias_actores AS ca
    ON e.id_ensayo = ca.id_ensayo
LEFT JOIN personajes AS pe
    ON ca.id_personaje = pe.id_personaje
    AND pe.nombre IN (
        'AVARÍCIA', 'ENVEJA', 'GOLOSIA',
        'IRA', 'LUXÚRIA', 'PERESA', 'SUPÈRBIA'
    )
WHERE e.fecha >= '2026-12-07'
GROUP BY e.id_ensayo, e.fecha, e.tipo
ORDER BY e.fecha;

-- CONSULTA 12. Cobertura técnica por representación.
-- Comprobar la distribución de las especialidades técnicas.

SELECT
    r.id_representacion,
    r.fecha,
    r.hora,
    SUM(CASE WHEN e.nombre = 'VESTUARI' THEN 1 ELSE 0 END) AS vestuario,
    SUM(CASE WHEN e.nombre = 'REGIDORIA' THEN 1 ELSE 0 END) AS regiduria,
    SUM(CASE WHEN e.nombre = 'LLUMS' THEN 1 ELSE 0 END) AS luces,
    SUM(CASE WHEN e.nombre = 'SO' THEN 1 ELSE 0 END) AS sonido,
    COUNT(rt.id_participante) AS total_tecnicos
FROM representaciones AS r
LEFT JOIN repartos_tecnicos AS rt
    ON r.id_representacion = rt.id_representacion
LEFT JOIN especialidades AS e
    ON rt.id_especialidad = e.id_especialidad
GROUP BY r.id_representacion, r.fecha, r.hora
ORDER BY r.fecha, r.hora;

-- CONSULTA 13. Candidatos disponibles por personaje.
-- Identificar personajes con pocas alternativas de reparto.
-- COUNT() OVER permite contar candidatos sin perder
-- el detalle individual de cada intérprete.

SELECT
    dr.id_representacion,
    pe.id_personaje,
    pe.nombre AS personaje,
    p.id_participante,
    CONCAT_WS(' ', p.nombre, p.apellido_1, p.apellido_2) AS interprete,
    ap.experiencia,
    COUNT(*) OVER (
        PARTITION BY dr.id_representacion, pe.id_personaje
    ) AS total_candidatos
FROM disponibilidades_representaciones AS dr
INNER JOIN actores_personajes AS ap
    ON dr.id_participante = ap.id_participante
INNER JOIN participantes AS p
    ON ap.id_participante = p.id_participante
INNER JOIN personajes AS pe
    ON ap.id_personaje = pe.id_personaje
ORDER BY
    dr.id_representacion,
    total_candidatos ASC,
    pe.nombre,
    ap.experiencia DESC,
    p.id_participante
LIMIT 10000;

-- CONSULTA 14. Conflictos entre candidatos únicos.
-- GETSÉ y SIMEÓ deben compartir intérprete
-- en una misma representación.
-- Esta coincidencia no constituye un conflicto.
WITH candidatos_unicos AS (
    SELECT
        dr.id_representacion,
        ap.id_personaje,
        MIN(dr.id_participante) AS id_participante
    FROM disponibilidades_representaciones AS dr
    INNER JOIN actores_personajes AS ap
        ON dr.id_participante = ap.id_participante
    GROUP BY dr.id_representacion, ap.id_personaje
    HAVING COUNT(*) = 1
)
SELECT
    cu.id_representacion,
    cu.id_participante,
    GROUP_CONCAT(pe.nombre SEPARATOR ' / ') AS personajes,
    COUNT(*) AS total_personajes
FROM candidatos_unicos AS cu
INNER JOIN personajes AS pe
    ON cu.id_personaje = pe.id_personaje
GROUP BY cu.id_representacion, cu.id_participante
HAVING COUNT(*) > 1
ORDER BY cu.id_representacion;

-- CONSULTA 15. Distribución del reparto según experiencia.
-- Analizar las oportunidades de interpretación
-- con y sin experiencia previa en el personaje.

SELECT
    CASE
        WHEN ap.experiencia = 1 THEN 'Con experiencia'
        ELSE 'Sin experiencia'
    END AS experiencia,
    COUNT(*) AS total_asignaciones,
    COUNT(DISTINCT r.id_participante) AS total_interpretes
FROM repartos AS r
INNER JOIN actores_personajes AS ap
    ON r.id_participante = ap.id_participante
    AND r.id_personaje = ap.id_personaje
GROUP BY ap.experiencia
ORDER BY ap.experiencia DESC;

USE pastorets_2026;

-- =====================================================
-- OBJETOS ALMACENADOS: FUNCIONES UDF
-- =====================================================

-- UDF 1: Obtener el nombre completo del participante.
-- CONCAT_WS permite omitir el segundo apellido si es NULL.

CREATE FUNCTION pastorets_2026.fx_nombre_completo(
    nombre VARCHAR(50),
    apellido_1 VARCHAR(50),
    apellido_2 VARCHAR(50)
)
RETURNS VARCHAR(152)
DETERMINISTIC
NO SQL
RETURN CONCAT_WS(' ', nombre, apellido_1, apellido_2);

SELECT
    p.id_participante,
    fx_nombre_completo(
        p.nombre,
        p.apellido_1,
        p.apellido_2
    ) AS nombre_completo
FROM participantes AS p
ORDER BY p.apellido_1, p.apellido_2;

-- Verificar la función sin segundo apellido.
SELECT pastorets_2026.fx_nombre_completo(
    'MARIA', 'BOSCH', NULL
) AS nombre_completo;


-- UDF 2: Obtener el total de representaciones de un actor.
-- DISTINCT evita contabilizar dos veces una representación
-- cuando el intérprete tiene asignados GETSÉ y SIMEÓ.

CREATE FUNCTION pastorets_2026.fx_total_representaciones(
    id_actor INT
)
RETURNS INT UNSIGNED
NOT DETERMINISTIC
READS SQL DATA
RETURN (
    SELECT COUNT(DISTINCT r.id_representacion)
    FROM repartos AS r
    WHERE r.id_participante = id_actor
);

-- Verificar el funcionamiento de la UDF 2.
-- Mostrar el nombre completo y el total de representaciones
-- asignadas a cada intérprete.

SELECT
    p.id_participante,
    fx_nombre_completo(
        p.nombre,
        p.apellido_1,
        p.apellido_2
    ) AS nombre_completo,
    fx_total_representaciones(
        p.id_participante
    ) AS total_representaciones
FROM participantes AS p
INNER JOIN actores_actrices AS a
    ON p.id_participante = a.id_participante
ORDER BY total_representaciones DESC, nombre_completo;

-- =====================================================
-- OBJETOS ALMACENADOS: STORED PROCEDURES
-- =====================================================

-- SP 1: Consultar los ensayos asignados a un participante.

DELIMITER $$

CREATE PROCEDURE pastorets_2026.sp_convocatorias_participante(
    IN id_actor INT
)
READS SQL DATA
BEGIN
    IF NOT EXISTS (
        SELECT p.id_participante
        FROM participantes AS p
        WHERE p.id_participante = id_actor
    ) THEN
        SELECT 'El participante no existe' AS mensaje;

    ELSEIF NOT EXISTS (
        SELECT ca.id_participante
        FROM convocatorias_actores AS ca
        WHERE ca.id_participante = id_actor
    ) THEN
        SELECT 'El participante no tiene convocatorias artísticas' AS mensaje;

    ELSE
        SELECT
            p.id_participante,
            fx_nombre_completo(
                p.nombre,
                p.apellido_1,
                p.apellido_2
            ) AS nombre_completo,
            e.fecha,
            e.hora,
            e.tipo,
            pe.nombre AS personaje
        FROM convocatorias_actores AS ca
        INNER JOIN participantes AS p
            ON ca.id_participante = p.id_participante
        INNER JOIN ensayos AS e
            ON ca.id_ensayo = e.id_ensayo
        INNER JOIN personajes AS pe
            ON ca.id_personaje = pe.id_personaje
        WHERE ca.id_participante = id_actor
        ORDER BY e.fecha, e.hora;
    END IF;
END;

DELIMITER ;

-- VERIFICACIONES DEL STORED PROCEDURE 1

-- Caso 1: Participante existente con convocatorias artísticas.
-- Resultado esperado: listado de ensayos asignados a Nora.
CALL pastorets_2026.sp_convocatorias_participante(60);

-- Caso 2: Participante existente sin convocatorias artísticas.
-- Resultado esperado: El participante no tiene convocatorias artísticas.
CALL pastorets_2026.sp_convocatorias_participante(72);

-- Caso 3: Participante inexistente.
-- Resultado esperado: El participante no existe.
CALL pastorets_2026.sp_convocatorias_participante(999);

-- =====================================================
-- OBJETOS ALMACENADOS: TRIGGERS
-- =====================================================

-- TRIGGER 1: Normalizar los nombres y apellidos
-- antes de insertar un nuevo participante.

DELIMITER $$

CREATE TRIGGER pastorets_2026.trg_participantes_insertar
BEFORE INSERT ON pastorets_2026.participantes
FOR EACH ROW
BEGIN
    SET NEW.nombre = UPPER(NEW.nombre);
    SET NEW.apellido_1 = UPPER(NEW.apellido_1);
    SET NEW.apellido_2 = UPPER(NEW.apellido_2);
END;

DELIMITER ;

-- VERIFICACIÓN DEL TRIGGER 1

-- Insertar un participante ficticio en minúsculas.

START TRANSACTION;

INSERT INTO participantes (
    nombre,
    apellido_1,
    apellido_2,
    movil
)
VALUES (
    'maria',
    'prueba',
    'trigger',
    '000000000'
);

-- Comprobar la conversión automática a mayúsculas.

SELECT
    p.id_participante,
    p.nombre,
    p.apellido_1,
    p.apellido_2
FROM participantes AS p
WHERE p.id_participante = LAST_INSERT_ID();

-- Deshacer la inserción de prueba.

ROLLBACK;

-- Verificar que conservamos los 84 participantes originales.
SELECT COUNT(p.id_participante) AS total_participantes
FROM participantes AS p;

-- =====================================================
-- TRIGGER 2: AUDITORÍA DE REPARTOS ARTÍSTICOS
-- =====================================================

-- JUSTIFICACIÓN DE LA TABLA DE AUDITORÍA
--
-- La tabla auditoria_repartos tiene como finalidad garantizar la trazabilidad de los cambios de intérprete en los repartos.
--
-- Sus registros se generan automáticamente mediante un trigger AFTER UPDATE cuando se modifica un intérprete.
--
-- Inicialmente contiene 0 registros porque todavía no se han realizado modificaciones definitivas en los repartos.
--
-- Se justifica la excepción al requisito mínimo de 15 registros por tratarse de una tabla de auditoría de crecimiento dinámico.
--
-- No se generan registros artificiales para alcanzar dicho mínimo, ya que se comprometería la fiabilidad del historial de cambios.
--
-- Su funcionamiento ha sido validado mediante una transacción de prueba y ROLLBACK, preservando los datos originales.

-- Crear una tabla para conservar el historial de cambios de intérpretes en los repartos de las representaciones.

CREATE TABLE auditoria_repartos (
    id_auditoria INT AUTO_INCREMENT PRIMARY KEY,
    id_representacion INT NOT NULL,
    id_personaje INT NOT NULL,
    id_participante_anterior INT NOT NULL,
    id_participante_nuevo INT NOT NULL,
    fecha_modificacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- TRIGGER 2: Registrar automáticamente los cambios
-- de intérprete en los repartos artísticos.
-- OLD contiene los valores anteriores a la modificación.
-- NEW contiene los nuevos valores.

DELIMITER $$

CREATE TRIGGER pastorets_2026.trg_auditoria_repartos
AFTER UPDATE ON pastorets_2026.repartos
FOR EACH ROW
BEGIN
    IF OLD.id_participante <> NEW.id_participante THEN
        INSERT INTO auditoria_repartos (
            id_representacion,
            id_personaje,
            id_participante_anterior,
            id_participante_nuevo
        )
        VALUES (
            NEW.id_representacion,
            NEW.id_personaje,
            OLD.id_participante,
            NEW.id_participante
        );
    END IF;
END;

DELIMITER ;

-- Buscar posibles sustitutos para verificar el trigger de auditoría.

SELECT
    r.id_representacion,
    r.id_personaje,
    pe.nombre AS personaje,
    r.id_participante AS interprete_actual,
    ap.id_participante AS posible_sustituto
FROM repartos AS r
INNER JOIN personajes AS pe
    ON r.id_personaje = pe.id_personaje
INNER JOIN actores_personajes AS ap
    ON r.id_personaje = ap.id_personaje
INNER JOIN disponibilidades_representaciones AS dr
    ON ap.id_participante = dr.id_participante
    AND r.id_representacion = dr.id_representacion
WHERE ap.id_participante <> r.id_participante
    AND pe.nombre NOT IN ('GETSÉ', 'SIMEÓ')
    AND NOT EXISTS (
        SELECT r2.id_participante
        FROM repartos AS r2
        WHERE r2.id_representacion = r.id_representacion
            AND r2.id_participante = ap.id_participante
    )
LIMIT 10;

-- Verificar que el sustituto no tiene un reparto técnico
-- en la misma representación.

SELECT
    rt.id_representacion,
    rt.id_participante,
    rt.id_especialidad
FROM repartos_tecnicos AS rt
WHERE rt.id_representacion = 6
    AND rt.id_participante = 64;

 -- VERIFICACIÓN DEL TRIGGER 2

-- Iniciar una transacción para realizar una prueba reversible.

START TRANSACTION;

-- Cambiar temporalmente el intérprete de ANGELET
-- en la representación 6.

UPDATE repartos
SET id_participante = 64
WHERE id_representacion = 6
    AND id_personaje = 23
    AND id_participante = 65;

-- Comprobar que el trigger ha registrado el cambio.

SELECT
    ar.id_auditoria,
    ar.id_representacion,
    ar.id_personaje,
    ar.id_participante_anterior,
    ar.id_participante_nuevo,
    ar.fecha_modificacion
FROM auditoria_repartos AS ar;

-- Deshacer el cambio y su registro de auditoría.

-- Deshacer el cambio y su registro de auditoría.

ROLLBACK;

-- Verificar que se ha recuperado el intérprete original.

SELECT
    r.id_representacion,
    r.id_personaje,
    r.id_participante
FROM repartos AS r
WHERE r.id_representacion = 6
    AND r.id_personaje = 23;

-- Verificar que la tabla de auditoría queda vacía.

SELECT COUNT(ar.id_auditoria) AS total_auditorias
FROM auditoria_repartos AS ar;

-- =====================================================
-- ACTUALIZACIÓN DE LA VISTA REGISTROS_TABLAS
-- =====================================================

-- Incorporar la nueva tabla auditoria_repartos.
-- La vista pasa de mostrar 26 a 27 tablas.

CREATE OR REPLACE VIEW registros_tablas AS
SELECT 'actores_actrices' AS tabla, COUNT(*) AS registros
FROM actores_actrices
UNION
SELECT 'actores_personajes', COUNT(*)
FROM actores_personajes
UNION
SELECT 'auditoria_repartos', COUNT(*)
FROM auditoria_repartos
UNION
SELECT 'convocatorias_actores', COUNT(*)
FROM convocatorias_actores
UNION
SELECT 'convocatorias_tecnicos', COUNT(*)
FROM convocatorias_tecnicos
UNION
SELECT 'disponibilidades_representaciones', COUNT(*)
FROM disponibilidades_representaciones
UNION
SELECT 'ensayos', COUNT(*)
FROM ensayos
UNION
SELECT 'ensayos_escenas', COUNT(*)
FROM ensayos_escenas
UNION
SELECT 'escenas', COUNT(*)
FROM escenas
UNION
SELECT 'escenas_personajes', COUNT(*)
FROM escenas_personajes
UNION
SELECT 'especialidades', COUNT(*)
FROM especialidades
UNION
SELECT 'incompatibilidades_personajes', COUNT(*)
FROM incompatibilidades_personajes
UNION
SELECT 'participantes', COUNT(*)
FROM participantes
UNION
SELECT 'personajes', COUNT(*)
FROM personajes
UNION
SELECT 'preferencias_ensayos', COUNT(*)
FROM preferencias_ensayos
UNION
SELECT 'propuesta_convocatorias_revision', COUNT(*)
FROM propuesta_convocatorias_revision
UNION
SELECT 'propuesta_repartos', COUNT(*)
FROM propuesta_repartos
UNION
SELECT 'propuesta_repartos_tecnicos', COUNT(*)
FROM propuesta_repartos_tecnicos
UNION
SELECT 'repartos', COUNT(*)
FROM repartos
UNION
SELECT 'repartos_tecnicos', COUNT(*)
FROM repartos_tecnicos
UNION
SELECT 'representaciones', COUNT(*)
FROM representaciones
UNION
SELECT 'respaldo_convocatorias_validadas', COUNT(*)
FROM respaldo_convocatorias_validadas
UNION
SELECT 'respaldo_propuesta_convocatorias', COUNT(*)
FROM respaldo_propuesta_convocatorias
UNION
SELECT 'respaldo_propuesta_convocatorias_final', COUNT(*)
FROM respaldo_propuesta_convocatorias_final
UNION
SELECT 'respaldo_propuesta_convocatorias_v2', COUNT(*)
FROM respaldo_propuesta_convocatorias_v2
UNION
SELECT 'tecnicos', COUNT(*)
FROM tecnicos
UNION
SELECT 'tecnicos_especialidades', COUNT(*)
FROM tecnicos_especialidades;


-- Verificar la actualización de la vista.

SELECT
    rt.tabla,
    rt.registros
FROM registros_tablas AS rt
ORDER BY rt.tabla;

USE pastorets_2026;

-- Ampliar el campo estado_asistencia e incorporar un nuevo estado
-- para gestionar las convocatorias pendientes de confirmación.

ALTER TABLE convocatorias_actores
    DROP CHECK convocatorias_actores_chk_1,
    MODIFY COLUMN estado_asistencia VARCHAR(25)
        NOT NULL DEFAULT 'prevista',
    ADD CONSTRAINT convocatorias_actores_chk_1
        CHECK (estado_asistencia IN (
            'prevista',
            'asistio',
            'ausente',
            'pendiente_confirmacion'
        ));

-- Verificar la modificación.

SHOW CREATE TABLE convocatorias_actores;

-- =====================================================
-- PROCEDIMIENTO ALMACENADO DE MANTENIMIENTO
-- =====================================================

-- JUSTIFICACIÓN:
-- Este procedimiento permite mantener actualizados los estados
-- de asistencia de las convocatorias artísticas.
--
-- Cuando un ensayo pertenece a una fecha anterior a la actual
-- y su asistencia continúa como prevista, se cambia su estado
-- a pendiente_confirmacion.
--
-- No se presupone la asistencia ni la ausencia del participante,
-- ya que ambas deben ser confirmadas por la organización.
--
-- Se utilizan transacciones para garantizar la integridad de
-- los datos y revertir los cambios si se produce algún error.
--
-- Este procedimiento podrá ejecutarse automáticamente mediante
-- un evento programado, evitando tareas manuales repetitivas.

DELIMITER $$

CREATE PROCEDURE pastorets_2026.sp_mantenimiento_convocatorias()
MODIFIES SQL DATA
BEGIN

    -- Gestionar posibles errores durante la transacción.
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Iniciar la transacción.
    START TRANSACTION;

    -- Actualizar las convocatorias pendientes de confirmación.
    UPDATE convocatorias_actores AS ca
    INNER JOIN ensayos AS e
        ON ca.id_ensayo = e.id_ensayo
    SET ca.estado_asistencia = 'pendiente_confirmacion'
    WHERE e.fecha < CURDATE()
        AND ca.estado_asistencia = 'prevista';

    -- Confirmar los cambios.
    COMMIT;

END;

DELIMITER ;

-- Comprobar las convocatorias pendientes de actualización.

SELECT
    COUNT(*) AS convocatorias_pendientes
FROM convocatorias_actores AS ca
INNER JOIN ensayos AS e
    ON ca.id_ensayo = e.id_ensayo
WHERE e.fecha < CURDATE()
    AND ca.estado_asistencia = 'prevista';

  -- Ejecutar el procedimiento de mantenimiento.

CALL pastorets_2026.sp_mantenimiento_convocatorias();

-- Verificar los estados de asistencia después del mantenimiento.

SELECT
    ca.estado_asistencia,
    COUNT(*) AS total_convocatorias
FROM convocatorias_actores AS ca
GROUP BY ca.estado_asistencia
ORDER BY ca.estado_asistencia;  

-- Verificar que una segunda ejecución no modifica
-- las convocatorias que ya han sido actualizadas.

CALL pastorets_2026.sp_mantenimiento_convocatorias();

SELECT
    ca.estado_asistencia,
    COUNT(*) AS total_convocatorias
FROM convocatorias_actores AS ca
GROUP BY ca.estado_asistencia
ORDER BY ca.estado_asistencia;

-- Confirmar la asistencia a los ensayos de días anteriores
-- según la información facilitada por la organización.

UPDATE convocatorias_actores AS ca
INNER JOIN ensayos AS e
    ON ca.id_ensayo = e.id_ensayo
SET ca.estado_asistencia = 'asistio'
WHERE e.fecha < CURDATE()
    AND ca.estado_asistencia = 'pendiente_confirmacion';

-- Verificar los estados de asistencia.

SELECT
    ca.estado_asistencia,
    COUNT(*) AS total_convocatorias
FROM convocatorias_actores AS ca
GROUP BY ca.estado_asistencia
ORDER BY ca.estado_asistencia;

-- PRUEBA DE ERROR SIMULADO
-- Se conserva comentada como evidencia de la prueba.
-- No debe ejecutarse durante la instalación integral
-- de la base de datos.

-- SIGNAL SQLSTATE '45000'
--     SET MESSAGE_TEXT = 'Error simulado para comprobar ROLLBACK';

USE pastorets_2026;

-- Comprobar si el programador de eventos está activado.
SHOW VARIABLES LIKE 'event_scheduler';

-- Comprobar los eventos existentes en nuestra base de datos.
SHOW EVENTS FROM pastorets_2026;

-- =====================================================
-- EVENTO PROGRAMADO: MANTENIMIENTO DE CONVOCATORIAS
-- =====================================================

-- Ejecutar diariamente a las 08:00 el procedimiento de mantenimiento de convocatorias.
-- Permite detectar asistencias pendientes de confirmar de ensayos ya celebrados, sin alterar las confirmadas.
-- NOTA PARA LA EVALUACIÓN DEL PROYECTO:
-- Evento creado y verificado el 13/12/2026.
-- Fecha de entrega del proyecto: 14/12/2026.
-- Primera ejecución programada: 14/12/2026 a las 08:00.
-- El evento se ejecutará diariamente a las 08:00, siempre que el servidor MySQL esté activo y el programador de eventos (event_scheduler) esté en ON.
--
-- En caso de instalar la BBDD en otro servidor, la primera ejecución se programará para el día siguiente a su creación.
--
-- Los resultados del mantenimiento pueden variar según la fecha en la que se evalúe el proyecto, debido al uso de la función CURDATE().

CREATE EVENT pastorets_2026.ev_mantenimiento_convocatorias
ON SCHEDULE EVERY 1 DAY
STARTS TIMESTAMP(CURDATE() + INTERVAL 1 DAY, '08:00:00')
ENABLE
DO
    CALL pastorets_2026.sp_mantenimiento_convocatorias();

 SHOW EVENTS FROM pastorets_2026;   

 -- Verificar la definición completa del evento.

SHOW CREATE EVENT pastorets_2026.ev_mantenimiento_convocatorias;

-- Verificar la configuración y el estado del evento.

SELECT
    e.event_name,
    e.event_definition,
    e.status,
    e.interval_value,
    e.interval_field,
    e.starts,
    e.last_executed
FROM information_schema.EVENTS AS e
WHERE e.event_schema = 'pastorets_2026';

-- =====================================================
-- VERIFICACIÓN FINAL DE PROCEDIMIENTOS Y EVENTOS
-- Fecha: 13/12/2026
-- =====================================================

USE pastorets_2026;

SHOW PROCEDURE STATUS
WHERE Db = 'pastorets_2026';

SHOW CREATE PROCEDURE pastorets_2026.sp_mantenimiento_convocatorias;

SHOW EVENTS FROM pastorets_2026;

SELECT
    e.event_name,
    e.event_definition,
    e.status,
    e.starts,
    e.last_executed
FROM information_schema.EVENTS AS e
WHERE e.event_schema = 'pastorets_2026';

SHOW VARIABLES LIKE 'event_scheduler';

SHOW CREATE TABLE convocatorias_actores;

-- RESULTADOS DE LA VALIDACIÓN:
-- Dos procedimientos almacenados creados correctamente.
-- Procedimiento de mantenimiento con gestión de transacciones.
-- Evento ev_mantenimiento_convocatorias creado y habilitado.
-- Frecuencia de ejecución: cada 1 día.
-- Inicio programado: 14/12/2026.
-- El evento llama a sp_mantenimiento_convocatorias().
-- Planificador de eventos: ON.
-- Primera ejecución automática pendiente.
-- Pendiente confirmar COMMIT en el procedimiento.
-- Verificaciones realizadas en MySQL Workbench.

-- =====================================================
-- REVISIÓN DE NORMALIZACIÓN: TABLAS AUXILIARES
-- =====================================================

-- Tabla: propuesta_convocatorias_revision.
-- Tabla auxiliar utilizada durante la planificación
-- y validación de las convocatorias de ensayos.
-- Contiene 488 registros.
-- No dispone de claves primarias ni foráneas.
-- Los campos fecha y tipo proceden de ensayos.
-- No forma parte del modelo relacional definitivo.
-- Se conserva como evidencia del proceso de desarrollo.
-- Se mantiene en el esquema original como evidencia
-- del proceso de desarrollo y validación.
-- No forma parte del modelo relacional operativo.

-- Tabla: propuesta_repartos.
-- Tabla auxiliar de planificación del reparto artístico.
-- Contiene 345 registros.
-- Dispone de clave primaria compuesta.
-- No dispone de claves foráneas.
-- Las asignaciones se incorporaron a repartos
-- después de su validación.
-- Se conserva como evidencia del desarrollo.
-- Se mantiene en el esquema original como evidencia
-- del proceso de desarrollo y validación.
-- No forma parte del modelo relacional operativo.

-- Tabla: propuesta_repartos_tecnicos.
-- Tabla auxiliar de planificación del reparto técnico.
-- Contiene 90 registros.
-- Dispone de clave primaria compuesta y dos claves
-- foráneas que garantizan la integridad referencial.
-- Las asignaciones se incorporaron a repartos_tecnicos
-- después de su validación.
-- Se conserva como evidencia del desarrollo.
-- Se mantiene en el esquema original como evidencia
-- del proceso de desarrollo y validación.
-- No forma parte del modelo relacional operativo.

-- Tabla: respaldo_convocatorias_validadas.
-- Copia de seguridad de las convocatorias validadas.
-- Contiene 488 registros.
-- No dispone de claves primarias ni foráneas.
-- Los campos fecha y tipo proceden de ensayos.
-- Se conserva como respaldo del desarrollo.
-- Se mantiene en el esquema original como evidencia
-- del proceso de desarrollo y validación.
-- No forma parte del modelo relacional operativo.

-- Tabla: respaldo_propuesta_convocatorias.
-- Copia de seguridad de una versión de las convocatorias.
-- Contiene 486 registros.
-- No dispone de claves primarias ni foráneas.
-- Los campos fecha y tipo proceden de ensayos.
-- No forma parte del modelo relacional definitivo.
-- Se conserva como evidencia del desarrollo.
-- Se mantiene en el esquema original como evidencia
-- del proceso de desarrollo y validación.
-- No forma parte del modelo relacional operativo.

-- Tabla: respaldo_propuesta_convocatorias_final.
-- Copia de seguridad de una fase de planificación.
-- Contiene 493 registros.
-- No dispone de claves primarias ni foráneas.
-- Los campos fecha y tipo proceden de ensayos.
-- No forma parte del modelo relacional definitivo.
-- Se conserva como evidencia del desarrollo.
-- Se mantiene en el esquema original como evidencia
-- del proceso de desarrollo y validación.
-- No forma parte del modelo relacional operativo.

-- Tabla: respaldo_propuesta_convocatorias_v2.
-- Copia de seguridad de una versión intermedia.
-- Contiene 485 registros.
-- No dispone de claves primarias ni foráneas.
-- Se conserva como evidencia del desarrollo.
-- Se mantiene en el esquema original como evidencia
-- del proceso de desarrollo y validación.
-- No forma parte del modelo relacional operativo.

-- =====================================================
-- PRUEBA DE ACTUALIZACIÓN SEGURA
-- =====================================================

-- Antes de ejecutar un UPDATE o DELETE,S
-- comprobar mediante SELECT los registros afectados.

-- Ejemplo práctico sobre datos ya insertados.
-- Se mantiene comentado para evitar modificaciones
-- accidentales.

/*

-- PASO 1: Comprobar el registro antes de modificarlo.

SELECT *
FROM participantes
WHERE id_participante = 5;

-- PASO 2: Actualizar el móvil utilizando la clave primaria.

UPDATE participantes
SET movil = '600123456'
WHERE id_participante = 5;

-- PASO 3: Verificar el resultado de la actualización.

SELECT *
FROM participantes
WHERE id_participante = 5;

*/
