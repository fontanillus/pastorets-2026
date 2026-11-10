-- =====================================================
-- PROYECTO: ELS PASTORETS 2026
-- Base de datos para la gestión de una obra teatral
-- Autoría: Yolanda Fontanillas
-- Motor: MySQL 8.4
-- =====================================================

CREATE DATABASE IF NOT EXISTS pastorets_2026;

USE pastorets_2026;

-- TABLA PARTICIPANTES
CREATE TABLE participantes(
id_participante INT AUTO_INCREMENT PRIMARY KEY,
nombre VARCHAR(50) NOT NULL,
apellido_1 VARCHAR(50) NOT NULL,
apellido_2 VARCHAR(50) null,
movil VARCHAR(15) NOT NULL
);