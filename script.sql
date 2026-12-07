-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 02-12-2026 a las 04:33:53
-- Versión del servidor: 10.11.16-MariaDB
-- Versión de PHP: 8.3.36

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `swift_invoice_db`
--

DELIMITER $$
--
-- Procedimientos
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_buscar_facturas` (IN `tipoBusqueda` VARCHAR(20), IN `valorBusqueda` VARCHAR(100))   BEGIN

    SELECT 
        i.id, 
        i.invoice_number, 
        i.invoice_date, 
        i.created_at, 
        s.total, 
        s.client_type,

        CASE 
            WHEN s.client_type = 'person'
                THEN CONCAT(c.last_name, ' ', c.first_name)

            WHEN s.client_type = 'company'
                THEN co.business_name

            ELSE 'Desconocido'
        END AS client_name

    FROM invoices i

    JOIN sales s 
        ON i.sale_id = s.id

    LEFT JOIN clients c 
        ON s.client_type = 'person' 
        AND s.client_id = c.id

    LEFT JOIN companies co 
        ON s.client_type = 'company' 
        AND s.client_id = co.id

    WHERE
        (
            tipoBusqueda = 'folio'
            AND i.invoice_number LIKE CONCAT('%', valorBusqueda, '%')
        )

        OR

        (
            tipoBusqueda = 'fecha'
            AND DATE(i.invoice_date) = valorBusqueda
        )

    ORDER BY i.invoice_date DESC;

END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `audit_log`
--

CREATE TABLE `audit_log` (
  `id_audit` int(11) NOT NULL,
  `table_name` varchar(100) DEFAULT NULL,
  `action_type` enum('INSERT','UPDATE','DELETE') DEFAULT NULL,
  `record_id` int(11) DEFAULT NULL,
  `old_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`old_data`)),
  `new_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`new_data`)),
  `modified_by` varchar(100) DEFAULT NULL,
  `modification_date` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `audit_log`
--

INSERT INTO `audit_log` (`id_audit`, `table_name`, `action_type`, `record_id`, `old_data`, `new_data`, `modified_by`, `modification_date`) VALUES
(28, 'clients', 'INSERT', 11, NULL, '{\"first_name\": \"MARIA GRACIELA\", \"last_name\": \"LOPEZ\", \"mother_last_name\": \"BELTRAN\", \"phone\": \"6611245500\", \"email\": \"M.Graciela@gmail.com\", \"rfc\": \"LOBM721222LR1\", \"address\": \"CALLE DE LOS OLIVOS #421\", \"tax_regime_id\": 3, \"tax_regime_name\": \"Régimen de Incorporación Fiscal\"}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:01:25'),
(29, 'sales', 'INSERT', 45, NULL, '{\"client_id\": 11, \"client_name\": \"MARIA GRACIELA LOPEZ\", \"sale_date\": \"2026-11-29\", \"subtotal\": 2030.00, \"tax_percentage\": 16.00, \"tax_amount\": 324.80, \"total\": 2354.80, \"client_type\": \"person\"}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:05:36'),
(30, 'sale_details', 'INSERT', 125, NULL, '{\"sale_id\": 45, \"product_id\": 73, \"product_name\": \"Adaptador Ethernet USB-C\", \"quantity\": 2, \"unit_price\": 340.00, \"subtotal\": 680.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:05:36'),
(31, 'sale_details', 'INSERT', 126, NULL, '{\"sale_id\": 45, \"product_id\": 48, \"product_name\": \"SSD NVMe M.2 1TB\", \"quantity\": 1, \"unit_price\": 1350.00, \"subtotal\": 1350.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:05:36'),
(32, 'sales', 'INSERT', 46, NULL, '{\"client_id\": 11, \"client_name\": \"MARIA GRACIELA LOPEZ\", \"sale_date\": \"2026-11-29\", \"subtotal\": 1615.00, \"tax_percentage\": 16.00, \"tax_amount\": 258.40, \"total\": 1873.40, \"client_type\": \"person\"}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:06:47'),
(33, 'sale_details', 'INSERT', 127, NULL, '{\"sale_id\": 46, \"product_id\": 43, \"product_name\": \"Teclado mecánico inalámbrico\", \"quantity\": 1, \"unit_price\": 1450.00, \"subtotal\": 1450.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:06:47'),
(34, 'sale_details', 'INSERT', 128, NULL, '{\"sale_id\": 46, \"product_id\": 72, \"product_name\": \"Aire comprimido 400ml\", \"quantity\": 1, \"unit_price\": 165.00, \"subtotal\": 165.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:06:47'),
(35, 'sales', 'UPDATE', 45, '{\"client_id\": 11, \"client_name\": \"MARIA GRACIELA LOPEZ\", \"sale_date\": \"2026-11-29\", \"subtotal\": 2030.00, \"tax_percentage\": 16.00, \"tax_amount\": 324.80, \"total\": 2354.80, \"client_type\": \"person\"}', '{\"client_id\": 11, \"client_name\": \"MARIA GRACIELA LOPEZ\", \"sale_date\": \"2026-11-29\", \"subtotal\": 3480.00, \"tax_percentage\": 16.00, \"tax_amount\": 556.80, \"total\": 4036.80, \"client_type\": \"person\"}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:07:27'),
(36, 'sale_details', 'DELETE', 125, '{\"sale_id\": 45, \"product_id\": 73, \"product_name\": \"Adaptador Ethernet USB-C\", \"quantity\": 2, \"unit_price\": 340.00, \"subtotal\": 680.00, \"tax_rate\": 16.00}', NULL, 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:07:27'),
(37, 'sale_details', 'DELETE', 126, '{\"sale_id\": 45, \"product_id\": 48, \"product_name\": \"SSD NVMe M.2 1TB\", \"quantity\": 1, \"unit_price\": 1350.00, \"subtotal\": 1350.00, \"tax_rate\": 16.00}', NULL, 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:07:27'),
(38, 'sale_details', 'INSERT', 129, NULL, '{\"sale_id\": 45, \"product_id\": 73, \"product_name\": \"Adaptador Ethernet USB-C\", \"quantity\": 2, \"unit_price\": 340.00, \"subtotal\": 680.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:07:27'),
(39, 'sale_details', 'INSERT', 130, NULL, '{\"sale_id\": 45, \"product_id\": 48, \"product_name\": \"SSD NVMe M.2 1TB\", \"quantity\": 1, \"unit_price\": 1350.00, \"subtotal\": 1350.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:07:27'),
(40, 'sale_details', 'INSERT', 131, NULL, '{\"sale_id\": 45, \"product_id\": 43, \"product_name\": \"Teclado mecánico inalámbrico\", \"quantity\": 1, \"unit_price\": 1450.00, \"subtotal\": 1450.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:07:27'),
(41, 'clients', 'UPDATE', 11, '{\"first_name\": \"MARIA GRACIELA\", \"last_name\": \"LOPEZ\", \"mother_last_name\": \"BELTRAN\", \"phone\": \"6611245500\", \"email\": \"M.Graciela@gmail.com\", \"rfc\": \"LOBM721222LR1\", \"address\": \"CALLE DE LOS OLIVOS #421\", \"tax_regime_id\": 3, \"tax_regime_name\": \"Régimen de Incorporación Fiscal\"}', '{\"first_name\": \"MARIA GRACIELA\", \"last_name\": \"LOPEZ\", \"mother_last_name\": \"BELTRAN\", \"phone\": \"6611245501\", \"email\": \"M.Graciela@gmail.com\", \"rfc\": \"LOBM721222LR1\", \"address\": \"CALLE DE LOS OLIVOS #421\", \"tax_regime_id\": 3, \"tax_regime_name\": \"Régimen de Incorporación Fiscal\"}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:15:22'),
(42, 'sales', 'INSERT', 47, NULL, '{\"client_id\": 5, \"client_name\": null, \"sale_date\": \"2026-11-30\", \"subtotal\": 13000.00, \"tax_percentage\": 16.00, \"tax_amount\": 2080.00, \"total\": 15080.00, \"client_type\": \"company\"}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 05:12:58'),
(43, 'sale_details', 'INSERT', 132, NULL, '{\"sale_id\": 47, \"product_id\": 48, \"product_name\": \"SSD NVMe M.2 1TB\", \"quantity\": 4, \"unit_price\": 1350.00, \"subtotal\": 5400.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 05:12:58'),
(44, 'sale_details', 'INSERT', 133, NULL, '{\"sale_id\": 47, \"product_id\": 51, \"product_name\": \"Impresora multifuncional\", \"quantity\": 2, \"unit_price\": 3800.00, \"subtotal\": 7600.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 05:12:58'),
(45, 'sales', 'INSERT', 48, NULL, '{\"client_id\": 11, \"client_name\": \"MARIA GRACIELA LOPEZ\", \"sale_date\": \"2026-11-30\", \"subtotal\": 5420.00, \"tax_percentage\": 16.00, \"tax_amount\": 867.20, \"total\": 6287.20, \"client_type\": \"person\"}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 05:19:44'),
(46, 'sale_details', 'INSERT', 134, NULL, '{\"sale_id\": 48, \"product_id\": 79, \"product_name\": \"Configuración de red y Wi-Fi\", \"quantity\": 1, \"unit_price\": 650.00, \"subtotal\": 650.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 05:19:44'),
(47, 'sale_details', 'INSERT', 135, NULL, '{\"sale_id\": 48, \"product_id\": 47, \"product_name\": \"Disco duro externo 2TB\", \"quantity\": 3, \"unit_price\": 1590.00, \"subtotal\": 4770.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 05:19:44'),
(48, 'sales', 'INSERT', 49, NULL, '{\"client_id\": 11, \"client_name\": \"MARIA GRACIELA LOPEZ\", \"sale_date\": \"2026-11-30\", \"subtotal\": 1035.00, \"tax_percentage\": 16.00, \"tax_amount\": 165.60, \"total\": 1200.60, \"client_type\": \"person\"}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 05:27:37'),
(49, 'sale_details', 'INSERT', 136, NULL, '{\"sale_id\": 49, \"product_id\": 85, \"product_name\": \"Capacitación de software de ventas\", \"quantity\": 1, \"unit_price\": 900.00, \"subtotal\": 900.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 05:27:37'),
(50, 'sale_details', 'INSERT', 137, NULL, '{\"sale_id\": 49, \"product_id\": 53, \"product_name\": \"Resma papel bond carta\", \"quantity\": 1, \"unit_price\": 135.00, \"subtotal\": 135.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 05:27:37'),
(51, 'sale_details', 'DELETE', 136, '{\"sale_id\": 49, \"product_id\": 85, \"product_name\": \"Capacitación de software de ventas\", \"quantity\": 1, \"unit_price\": 900.00, \"subtotal\": 900.00, \"tax_rate\": 16.00}', NULL, 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 05:28:22'),
(52, 'sale_details', 'DELETE', 137, '{\"sale_id\": 49, \"product_id\": 53, \"product_name\": \"Resma papel bond carta\", \"quantity\": 1, \"unit_price\": 135.00, \"subtotal\": 135.00, \"tax_rate\": 16.00}', NULL, 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 05:28:22'),
(53, 'sales', 'DELETE', 49, '{\"client_id\": 11, \"client_name\": \"MARIA GRACIELA LOPEZ\", \"sale_date\": \"2026-11-30\", \"subtotal\": 1035.00, \"tax_percentage\": 16.00, \"tax_amount\": 165.60, \"total\": 1200.60, \"client_type\": \"person\"}', NULL, 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 05:28:22'),
(54, 'clients', 'INSERT', 12, NULL, '{\"first_name\": \"JESUS GUILLERMO\", \"last_name\": \"OXNARD\", \"mother_last_name\": \"PALACIOS\", \"phone\": \"5553517659\", \"email\": \"J.Palacios@hotmail.com\", \"rfc\": \"PAOJ840317AL0\", \"address\": \"CALLE APATZINGAN #15, COL. LOPEZ MATEOS\", \"tax_regime_id\": 2, \"tax_regime_name\": \"RESICO\"}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 06:12:38'),
(55, 'sales', 'INSERT', 50, NULL, '{\"client_id\": 12, \"client_name\": \"JESUS GUILLERMO OXNARD\", \"sale_date\": \"2026-07-01\", \"subtotal\": 10825.00, \"tax_percentage\": 14.90, \"tax_amount\": 1612.80, \"total\": 12437.80, \"client_type\": \"person\"}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 06:15:08'),
(56, 'sale_details', 'INSERT', 138, NULL, '{\"sale_id\": 50, \"product_id\": 57, \"product_name\": \"Base refrigerante para laptop\", \"quantity\": 1, \"unit_price\": 490.00, \"subtotal\": 490.00, \"tax_rate\": 8.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 06:15:08'),
(57, 'sale_details', 'INSERT', 139, NULL, '{\"sale_id\": 50, \"product_id\": 64, \"product_name\": \"Power bank 20000mAh\", \"quantity\": 2, \"unit_price\": 740.00, \"subtotal\": 1480.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 06:15:08'),
(58, 'sale_details', 'INSERT', 140, NULL, '{\"sale_id\": 50, \"product_id\": 82, \"product_name\": \"Eliminación de malware y virus\", \"quantity\": 2, \"unit_price\": 500.00, \"subtotal\": 1000.00, \"tax_rate\": 8.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 06:15:08'),
(59, 'sale_details', 'INSERT', 141, NULL, '{\"sale_id\": 50, \"product_id\": 90, \"product_name\": \"Actualización de RAM y SSD\", \"quantity\": 2, \"unit_price\": 480.00, \"subtotal\": 960.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 06:15:08'),
(60, 'sale_details', 'INSERT', 142, NULL, '{\"sale_id\": 50, \"product_id\": 77, \"product_name\": \"Instalación de sistema operativo\", \"quantity\": 1, \"unit_price\": 450.00, \"subtotal\": 450.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 06:15:08'),
(61, 'sale_details', 'INSERT', 143, NULL, '{\"sale_id\": 50, \"product_id\": 53, \"product_name\": \"Resma papel bond carta\", \"quantity\": 3, \"unit_price\": 135.00, \"subtotal\": 405.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 06:15:08'),
(62, 'sale_details', 'INSERT', 144, NULL, '{\"sale_id\": 50, \"product_id\": 71, \"product_name\": \"Limpiador de pantallas 250ml\", \"quantity\": 3, \"unit_price\": 150.00, \"subtotal\": 450.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 06:15:08'),
(63, 'sale_details', 'INSERT', 145, NULL, '{\"sale_id\": 50, \"product_id\": 43, \"product_name\": \"Teclado mecánico inalámbrico\", \"quantity\": 1, \"unit_price\": 1450.00, \"subtotal\": 1450.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 06:15:08'),
(64, 'sale_details', 'INSERT', 146, NULL, '{\"sale_id\": 50, \"product_id\": 59, \"product_name\": \"Tapete XL para escritorio\", \"quantity\": 1, \"unit_price\": 320.00, \"subtotal\": 320.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 06:15:08'),
(65, 'sale_details', 'INSERT', 147, NULL, '{\"sale_id\": 50, \"product_id\": 56, \"product_name\": \"Silla ergonómica de malla\", \"quantity\": 1, \"unit_price\": 3490.00, \"subtotal\": 3490.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 06:15:08'),
(66, 'sale_details', 'INSERT', 148, NULL, '{\"sale_id\": 50, \"product_id\": 72, \"product_name\": \"Aire comprimido 400ml\", \"quantity\": 2, \"unit_price\": 165.00, \"subtotal\": 330.00, \"tax_rate\": 16.00}', 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 06:15:08');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auth_login_attempts`
--

CREATE TABLE `auth_login_attempts` (
  `ip_hash` char(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  `attempts` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  `window_started_at` datetime NOT NULL,
  `locked_until` datetime DEFAULT NULL,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `business_types`
--

CREATE TABLE `business_types` (
  `id` int(11) NOT NULL,
  `name` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `business_types`
--

INSERT INTO `business_types` (`id`, `name`) VALUES
(1, 'S.A. de C.V.'),
(2, 'S. de R.L.'),
(3, 'S. de R.L. de C.V.'),
(4, 'S.C.'),
(5, 'A.C.'),
(6, 'S.N.C.'),
(7, 'S.A.P.I. de C.V.'),
(8, 'S.A.'),
(9, 'S.R.L.'),
(10, 'Cooperativa');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `clients`
--

CREATE TABLE `clients` (
  `id` int(11) NOT NULL,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `mother_last_name` varchar(50) DEFAULT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `rfc` varchar(13) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `tax_regime_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `clients`
--

INSERT INTO `clients` (`id`, `first_name`, `last_name`, `mother_last_name`, `phone`, `email`, `rfc`, `address`, `tax_regime_id`, `created_at`) VALUES
(11, 'MARIA GRACIELA', 'LOPEZ', 'BELTRAN', '6611245501', 'M.Graciela@gmail.com', 'LOBM721222LR1', 'CALLE DE LOS OLIVOS #421', 3, '2026-11-29 08:01:25'),
(12, 'JESUS GUILLERMO', 'OXNARD', 'PALACIOS', '5553517659', 'J.Palacios@hotmail.com', 'PAOJ840317AL0', 'CALLE APATZINGAN #15, COL. LOPEZ MATEOS', 2, '2026-11-30 06:12:38');

--
-- Disparadores `clients`
--
DELIMITER $$
CREATE TRIGGER `trg_clients_delete` AFTER DELETE ON `clients` FOR EACH ROW BEGIN

    DECLARE regimen_nombre VARCHAR(255);

    SELECT name
    INTO regimen_nombre
    FROM tax_regimes
    WHERE id = OLD.tax_regime_id
    LIMIT 1;

    INSERT INTO audit_log (
        table_name,
        action_type,
        record_id,
        old_data,
        modified_by
    )
    VALUES (
        'clients',
        'DELETE',
        OLD.id,

        JSON_OBJECT(
            'first_name', OLD.first_name,
            'last_name', OLD.last_name,
            'mother_last_name', OLD.mother_last_name,
            'phone', OLD.phone,
            'email', OLD.email,
            'rfc', OLD.rfc,
            'address', OLD.address,
            'tax_regime_id', OLD.tax_regime_id,
            'tax_regime_name', regimen_nombre
        ),

        (
            SELECT username
            FROM current_audit_user
            ORDER BY id DESC
            LIMIT 1
        )
    );

END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_clients_insert` AFTER INSERT ON `clients` FOR EACH ROW BEGIN

    DECLARE regimen_nombre VARCHAR(255);

    SELECT name
    INTO regimen_nombre
    FROM tax_regimes
    WHERE id = NEW.tax_regime_id
    LIMIT 1;

    INSERT INTO audit_log (
        table_name,
        action_type,
        record_id,
        new_data,
        modified_by
    )
    VALUES (
        'clients',
        'INSERT',
        NEW.id,

        JSON_OBJECT(
            'first_name', NEW.first_name,
            'last_name', NEW.last_name,
            'mother_last_name', NEW.mother_last_name,
            'phone', NEW.phone,
            'email', NEW.email,
            'rfc', NEW.rfc,
            'address', NEW.address,
            'tax_regime_id', NEW.tax_regime_id,
            'tax_regime_name', regimen_nombre
        ),

        (
            SELECT username
            FROM current_audit_user
            ORDER BY id DESC
            LIMIT 1
        )
    );

END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_clients_update` AFTER UPDATE ON `clients` FOR EACH ROW BEGIN

    DECLARE regimen_old VARCHAR(255);
    DECLARE regimen_new VARCHAR(255);

    SELECT name
    INTO regimen_old
    FROM tax_regimes
    WHERE id = OLD.tax_regime_id
    LIMIT 1;

    SELECT name
    INTO regimen_new
    FROM tax_regimes
    WHERE id = NEW.tax_regime_id
    LIMIT 1;

    INSERT INTO audit_log (
        table_name,
        action_type,
        record_id,
        old_data,
        new_data,
        modified_by
    )
    VALUES (
        'clients',
        'UPDATE',
        NEW.id,

        JSON_OBJECT(
            'first_name', OLD.first_name,
            'last_name', OLD.last_name,
            'mother_last_name', OLD.mother_last_name,
            'phone', OLD.phone,
            'email', OLD.email,
            'rfc', OLD.rfc,
            'address', OLD.address,
            'tax_regime_id', OLD.tax_regime_id,
            'tax_regime_name', regimen_old
        ),

        JSON_OBJECT(
            'first_name', NEW.first_name,
            'last_name', NEW.last_name,
            'mother_last_name', NEW.mother_last_name,
            'phone', NEW.phone,
            'email', NEW.email,
            'rfc', NEW.rfc,
            'address', NEW.address,
            'tax_regime_id', NEW.tax_regime_id,
            'tax_regime_name', regimen_new
        ),

        (
            SELECT username
            FROM current_audit_user
            ORDER BY id DESC
            LIMIT 1
        )
    );

END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `companies`
--

CREATE TABLE `companies` (
  `id` int(11) NOT NULL,
  `business_name` varchar(100) NOT NULL,
  `rfc` varchar(13) NOT NULL,
  `fiscal_address` text NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `legal_representative` varchar(100) DEFAULT NULL,
  `logo_path` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `business_type_id` int(11) DEFAULT NULL,
  `tax_regime_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `companies`
--

INSERT INTO `companies` (`id`, `business_name`, `rfc`, `fiscal_address`, `phone`, `email`, `legal_representative`, `logo_path`, `created_at`, `business_type_id`, `tax_regime_id`) VALUES
(5, 'COMPUCENTER', 'COM220320RA1', 'BLVD. DE LA TECNOLOGIA, #172, TIJUANA B.C.', '6641822451', 'compucenter@gmail.com', 'RODOLFO CAÑEZ OROZCO', NULL, '2026-11-30 05:11:12', 1, 1);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `current_audit_user`
--

CREATE TABLE `current_audit_user` (
  `id` int(11) NOT NULL,
  `username` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `current_audit_user`
--

INSERT INTO `current_audit_user` (`id`, `username`, `created_at`) VALUES
(11, 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:01:25'),
(12, 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:05:36'),
(13, 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:06:47'),
(14, 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:07:27'),
(15, 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-29 08:15:22'),
(16, 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 05:12:58'),
(17, 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 05:19:44'),
(18, 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 05:27:37'),
(19, 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 05:28:22'),
(20, 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 06:12:38'),
(21, 'u_d465c71bc6803cd6b8dece05c2a2f872', '2026-11-30 06:15:08');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `invoices`
--

CREATE TABLE `invoices` (
  `id` int(11) NOT NULL,
  `sale_id` int(11) NOT NULL,
  `invoice_number` varchar(20) NOT NULL,
  `simulation_chain` varchar(255) NOT NULL,
  `invoice_date` date NOT NULL,
  `pdf_path` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `invoices`
--

INSERT INTO `invoices` (`id`, `sale_id`, `invoice_number`, `simulation_chain`, `invoice_date`, `pdf_path`, `created_at`) VALUES
(10, 47, 'M001-0001', '||SWIFT-DEMO|SIN-VALIDEZ-FISCAL|FOLIO=M001-0001|TOKEN=8B03970EEC8711F191A160CF84629A9E||', '2026-11-29', NULL, '2026-11-30 05:13:08'),
(11, 46, 'F001-0011', '||SWIFT-DEMO|SIN-VALIDEZ-FISCAL|FOLIO=F001-0011|TOKEN=8B039859EC8711F191A160CF84629A9E||', '2026-11-29', NULL, '2026-11-30 05:21:41'),
(12, 50, 'F001-0012', '||SWIFT-DEMO|SIN-VALIDEZ-FISCAL|FOLIO=F001-0012|TOKEN=8B039896EC8711F191A160CF84629A9E||', '2026-11-29', NULL, '2026-11-30 06:15:46');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `products`
--

CREATE TABLE `products` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` text DEFAULT NULL,
  `type` enum('Producto','Servicio') NOT NULL DEFAULT 'Producto',
  `price` decimal(10,2) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `products`
--

INSERT INTO `products` (`id`, `name`, `description`, `type`, `price`, `created_at`) VALUES
(41, 'Laptop Pro 14', 'Laptop con procesador de 8 núcleos, 16GB RAM y 512GB SSD', 'Producto', 19500.00, '2026-11-29 08:04:37'),
(42, 'Monitor IPS 27 pulgadas', 'Monitor Full HD 100Hz con entrada HDMI y DisplayPort', 'Producto', 4200.00, '2026-11-29 08:04:37'),
(43, 'Teclado mecánico inalámbrico', 'Teclado compact 75% con switches táctiles y retroiluminación', 'Producto', 1450.00, '2026-11-29 08:04:37'),
(44, 'Mouse ergonómico vertical', 'Mouse inalámbrico recargable con ajuste de DPI hasta 4000', 'Producto', 680.00, '2026-11-29 08:04:37'),
(45, 'Audífonos con cancelación de ruido', 'Diadema Bluetooth con micrófono integrado y 30h de batería', 'Producto', 2390.00, '2026-11-29 08:04:37'),
(46, 'Webcam Full HD 1080p', 'Cámara web con enfoque automático y doble micrófono', 'Producto', 890.00, '2026-11-29 08:04:37'),
(47, 'Disco duro externo 2TB', 'Almacenamiento portátil USB 3.2 de alta velocidad', 'Producto', 1590.00, '2026-11-29 08:04:37'),
(48, 'SSD NVMe M.2 1TB', 'Unidad de estado sólido interna de lectura rápida', 'Producto', 1350.00, '2026-11-29 08:04:37'),
(49, 'Memoria USB 128GB', 'Unidad flash metálica USB 3.1', 'Producto', 240.00, '2026-11-29 08:04:37'),
(50, 'Hub USB-C 7 en 1', 'Adaptador multipuerto con HDMI 4K, USB 3.0 y lector SD', 'Producto', 750.00, '2026-11-29 08:04:37'),
(51, 'Impresora multifuncional', 'Impresora de tinta continua con Wi-Fi para oficina y hogar', 'Producto', 3800.00, '2026-11-29 08:04:37'),
(52, 'Tinta negra botella 100ml', 'Botella de tinta original para impresora de tanque', 'Producto', 210.00, '2026-11-29 08:04:37'),
(53, 'Resma papel bond carta', 'Paquete con 500 hojas blancas de 75g/m2', 'Producto', 135.00, '2026-11-29 08:04:37'),
(54, 'Router Wi-Fi 6 doble banda', 'Router inalámbrico de alto alcance para múltiples dispositivos', 'Producto', 1650.00, '2026-11-29 08:04:37'),
(55, 'No-Break UPS 1000VA', 'Respaldo de energía y supresor de picos con 6 contactos', 'Producto', 2150.00, '2026-11-29 08:04:37'),
(56, 'Silla ergonómica de malla', 'Silla de oficina con soporte lumbar ajustable y reposacabezas', 'Producto', 3490.00, '2026-11-29 08:04:37'),
(57, 'Base refrigerante para laptop', 'Soporte metálico con dos ventiladores silenciosos', 'Producto', 490.00, '2026-11-29 08:04:37'),
(58, 'Cable HDMI 2.1 trenzado 2m', 'Soporta resoluciones hasta 4K a 120Hz y 8K a 60Hz', 'Producto', 220.00, '2026-11-29 08:04:37'),
(59, 'Tapete XL para escritorio', 'Superficie antideslizante de tela con bordes cosidos', 'Producto', 320.00, '2026-11-29 08:04:37'),
(60, 'Cámara de seguridad Wi-Fi', 'Cámara interior con visión nocturna, audio bidireccional y app', 'Producto', 790.00, '2026-11-29 08:04:37'),
(61, 'Tablet 10.5 pulgadas 128GB', 'Tablet con pantalla LCD, Wi-Fi y batería de larga duración', 'Producto', 5400.00, '2026-11-29 08:04:37'),
(62, 'Funda protectora para tablet', 'Cubierta rígida con soporte ajustable en varios ángulos', 'Producto', 380.00, '2026-11-29 08:04:37'),
(63, 'Cargador rápido GaN 65W', 'Adaptador compacto con puertos USB-C y USB-A', 'Producto', 620.00, '2026-11-29 08:04:37'),
(64, 'Power bank 20000mAh', 'Batería portátil de carga rápida con indicador LED', 'Producto', 740.00, '2026-11-29 08:04:37'),
(65, 'Micrófono de condensador USB', 'Micrófono de escritorio con filtro antipop para streaming y llamadas', 'Producto', 1290.00, '2026-11-29 08:04:37'),
(66, 'Anillo de luz LED 12 pulgadas', 'Iluminación regulable con trípode ajustable para video', 'Producto', 550.00, '2026-11-29 08:04:37'),
(67, 'Lector de código de barras USB', 'Escáner de mano rápido para punto de venta', 'Producto', 980.00, '2026-11-29 08:04:37'),
(68, 'Cajón de dinero para POS', 'Cajón metálico con cerradura y apertura RJ11', 'Producto', 1420.00, '2026-11-29 08:04:37'),
(69, 'Rollo térmico 80mm', 'Paquete de 5 rollos de papel térmico para ticketera', 'Producto', 180.00, '2026-11-29 08:04:37'),
(70, 'Candado de seguridad para laptop', 'Cable de acero con combinación numérica', 'Producto', 290.00, '2026-11-29 08:04:37'),
(71, 'Limpiador de pantallas 250ml', 'Solución sin alcohol con paño de microfibra incluido', 'Producto', 150.00, '2026-11-29 08:04:37'),
(72, 'Aire comprimido 400ml', 'Limpiador en aerosol para teclados y equipo de cómputo', 'Producto', 165.00, '2026-11-29 08:04:37'),
(73, 'Adaptador Ethernet USB-C', 'Conversor de red cableada Gigabit RJ45', 'Producto', 340.00, '2026-11-29 08:04:37'),
(74, 'Bocina Bluetooth portátil', 'Altavoz resistente a salpicaduras con 12h de reproducción', 'Producto', 950.00, '2026-11-29 08:04:37'),
(75, 'Brazo articulado para monitor', 'Soporte de escritorio VESA para pantallas de 17 a 32 pulgadas', 'Producto', 870.00, '2026-11-29 08:04:37'),
(76, 'Mantenimiento preventivo de PC', 'Limpieza interna, cambio de pasta térmica y optimización del sistema', 'Servicio', 550.00, '2026-11-29 08:04:37'),
(77, 'Instalación de sistema operativo', 'Instalación limpia, controladores y configuración inicial', 'Servicio', 450.00, '2026-11-29 08:04:37'),
(78, 'Respaldo y recuperación de datos', 'Copia de seguridad y recuperación de archivos en unidades locales', 'Servicio', 800.00, '2026-11-29 08:04:37'),
(79, 'Configuración de red y Wi-Fi', 'Instalación de router, repetidores y segmentación de red', 'Servicio', 650.00, '2026-11-29 08:04:37'),
(80, 'Soporte técnico remoto por hora', 'Asesoría y solución de incidencias vía conexión remota', 'Servicio', 350.00, '2026-11-29 08:04:37'),
(81, 'Soporte técnico en sitio', 'Visita técnica para diagnóstico y reparación en domicilio o empresa', 'Servicio', 750.00, '2026-11-29 08:04:37'),
(82, 'Eliminación de malware y virus', 'Análisis profundo, limpieza de amenazas y ajuste de seguridad', 'Servicio', 500.00, '2026-11-29 08:04:37'),
(83, 'Armado de computadora a medida', 'Ensamblaje de componentes, gestión de cables y pruebas de estrés', 'Servicio', 700.00, '2026-11-29 08:04:37'),
(84, 'Instalación de cámara de seguridad', 'Montaje, cableado básico y enlace a aplicación móvil', 'Servicio', 600.00, '2026-11-29 08:04:37'),
(85, 'Capacitación de software de ventas', 'Sesión práctica de uso del sistema de facturación e inventario', 'Servicio', 900.00, '2026-11-29 08:04:37'),
(86, 'Póliza mensual de soporte', 'Atención prioritaria y revisiones preventivas mensuales', 'Servicio', 2500.00, '2026-11-29 08:04:37'),
(87, 'Migración de correo y archivos', 'Traslado de cuentas, correos y documentos a nuevo equipo', 'Servicio', 580.00, '2026-11-29 08:04:37'),
(88, 'Configuración de impresora en red', 'Conexión compartida para múltiples equipos y dispositivos móviles', 'Servicio', 320.00, '2026-11-29 08:04:37'),
(89, 'Diagnóstico de hardware', 'Revisión completa de componentes y reporte de fallas', 'Servicio', 300.00, '2026-11-29 08:04:37'),
(90, 'Actualización de RAM y SSD', NULL, 'Servicio', 480.00, '2026-11-29 08:04:37');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `sales`
--

CREATE TABLE `sales` (
  `id` int(11) NOT NULL,
  `client_id` int(11) NOT NULL,
  `sale_date` date NOT NULL,
  `subtotal` decimal(10,2) NOT NULL,
  `tax_percentage` decimal(5,2) NOT NULL,
  `tax_amount` decimal(10,2) NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `client_type` enum('person','company') NOT NULL DEFAULT 'person',
  `payment_method` enum('cash','digital_transfer') NOT NULL DEFAULT 'cash'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `sales`
--

INSERT INTO `sales` (`id`, `client_id`, `sale_date`, `subtotal`, `tax_percentage`, `tax_amount`, `total`, `created_at`, `client_type`, `payment_method`) VALUES
(45, 11, '2026-11-29', 3480.00, 16.00, 556.80, 4036.80, '2026-11-29 08:05:36', 'person', 'cash'),
(46, 11, '2026-11-29', 1615.00, 16.00, 258.40, 1873.40, '2026-11-29 08:06:47', 'person', 'cash'),
(47, 5, '2026-11-30', 13000.00, 16.00, 2080.00, 15080.00, '2026-11-30 05:12:58', 'company', 'cash'),
(48, 11, '2026-11-30', 5420.00, 16.00, 867.20, 6287.20, '2026-11-30 05:19:44', 'person', 'cash'),
(50, 12, '2026-07-01', 10825.00, 14.90, 1612.80, 12437.80, '2026-11-30 06:15:08', 'person', 'digital_transfer');

--
-- Disparadores `sales`
--
DELIMITER $$
CREATE TRIGGER `trg_sales_delete` AFTER DELETE ON `sales` FOR EACH ROW BEGIN

    DECLARE cliente_nombre VARCHAR(255);

    SELECT CONCAT(first_name, ' ', last_name)
    INTO cliente_nombre
    FROM clients
    WHERE id = OLD.client_id
    LIMIT 1;

    INSERT INTO audit_log (
        table_name,
        action_type,
        record_id,
        old_data,
        modified_by
    )
    VALUES (
        'sales',
        'DELETE',
        OLD.id,

        JSON_OBJECT(
            'client_id', OLD.client_id,
            'client_name', cliente_nombre,
            'sale_date', OLD.sale_date,
            'subtotal', OLD.subtotal,
            'tax_percentage', OLD.tax_percentage,
            'tax_amount', OLD.tax_amount,
            'total', OLD.total,
            'client_type', OLD.client_type
        ),

        (
            SELECT username
            FROM current_audit_user
            ORDER BY id DESC
            LIMIT 1
        )
    );

END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_sales_insert` AFTER INSERT ON `sales` FOR EACH ROW BEGIN

    DECLARE cliente_nombre VARCHAR(255);

    SELECT CONCAT(first_name, ' ', last_name)
    INTO cliente_nombre
    FROM clients
    WHERE id = NEW.client_id
    LIMIT 1;

    INSERT INTO audit_log (
        table_name,
        action_type,
        record_id,
        new_data,
        modified_by
    )
    VALUES (
        'sales',
        'INSERT',
        NEW.id,

        JSON_OBJECT(
            'client_id', NEW.client_id,
            'client_name', cliente_nombre,
            'sale_date', NEW.sale_date,
            'subtotal', NEW.subtotal,
            'tax_percentage', NEW.tax_percentage,
            'tax_amount', NEW.tax_amount,
            'total', NEW.total,
            'client_type', NEW.client_type
        ),

        (
            SELECT username
            FROM current_audit_user
            ORDER BY id DESC
            LIMIT 1
        )
    );

END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_sales_update` AFTER UPDATE ON `sales` FOR EACH ROW BEGIN

    DECLARE cliente_nombre_old VARCHAR(255);
    DECLARE cliente_nombre_new VARCHAR(255);

    SELECT CONCAT(first_name, ' ', last_name)
    INTO cliente_nombre_old
    FROM clients
    WHERE id = OLD.client_id
    LIMIT 1;

    SELECT CONCAT(first_name, ' ', last_name)
    INTO cliente_nombre_new
    FROM clients
    WHERE id = NEW.client_id
    LIMIT 1;

    INSERT INTO audit_log (
        table_name,
        action_type,
        record_id,
        old_data,
        new_data,
        modified_by
    )
    VALUES (
        'sales',
        'UPDATE',
        NEW.id,

        JSON_OBJECT(
            'client_id', OLD.client_id,
            'client_name', cliente_nombre_old,
            'sale_date', OLD.sale_date,
            'subtotal', OLD.subtotal,
            'tax_percentage', OLD.tax_percentage,
            'tax_amount', OLD.tax_amount,
            'total', OLD.total,
            'client_type', OLD.client_type
        ),

        JSON_OBJECT(
            'client_id', NEW.client_id,
            'client_name', cliente_nombre_new,
            'sale_date', NEW.sale_date,
            'subtotal', NEW.subtotal,
            'tax_percentage', NEW.tax_percentage,
            'tax_amount', NEW.tax_amount,
            'total', NEW.total,
            'client_type', NEW.client_type
        ),

        (
            SELECT username
            FROM current_audit_user
            ORDER BY id DESC
            LIMIT 1
        )
    );

END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `sale_details`
--

CREATE TABLE `sale_details` (
  `id` int(11) NOT NULL,
  `sale_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `unit_price` decimal(10,2) NOT NULL,
  `tax_rate` decimal(4,2) NOT NULL DEFAULT 0.00,
  `subtotal` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `sale_details`
--

INSERT INTO `sale_details` (`id`, `sale_id`, `product_id`, `quantity`, `unit_price`, `tax_rate`, `subtotal`) VALUES
(127, 46, 43, 1, 1450.00, 16.00, 1450.00),
(128, 46, 72, 1, 165.00, 16.00, 165.00),
(129, 45, 73, 2, 340.00, 16.00, 680.00),
(130, 45, 48, 1, 1350.00, 16.00, 1350.00),
(131, 45, 43, 1, 1450.00, 16.00, 1450.00),
(132, 47, 48, 4, 1350.00, 16.00, 5400.00),
(133, 47, 51, 2, 3800.00, 16.00, 7600.00),
(134, 48, 79, 1, 650.00, 16.00, 650.00),
(135, 48, 47, 3, 1590.00, 16.00, 4770.00),
(138, 50, 57, 1, 490.00, 8.00, 490.00),
(139, 50, 64, 2, 740.00, 16.00, 1480.00),
(140, 50, 82, 2, 500.00, 8.00, 1000.00),
(141, 50, 90, 2, 480.00, 16.00, 960.00),
(142, 50, 77, 1, 450.00, 16.00, 450.00),
(143, 50, 53, 3, 135.00, 16.00, 405.00),
(144, 50, 71, 3, 150.00, 16.00, 450.00),
(145, 50, 43, 1, 1450.00, 16.00, 1450.00),
(146, 50, 59, 1, 320.00, 16.00, 320.00),
(147, 50, 56, 1, 3490.00, 16.00, 3490.00),
(148, 50, 72, 2, 165.00, 16.00, 330.00);

--
-- Disparadores `sale_details`
--
DELIMITER $$
CREATE TRIGGER `trg_sale_details_delete` AFTER DELETE ON `sale_details` FOR EACH ROW BEGIN

    DECLARE producto_nombre VARCHAR(255);

    SELECT name
    INTO producto_nombre
    FROM products
    WHERE id = OLD.product_id
    LIMIT 1;

    INSERT INTO audit_log (
        table_name,
        action_type,
        record_id,
        old_data,
        modified_by
    )
    VALUES (
        'sale_details',
        'DELETE',
        OLD.id,

        JSON_OBJECT(
            'sale_id', OLD.sale_id,
            'product_id', OLD.product_id,
            'product_name', producto_nombre,
            'quantity', OLD.quantity,
            'unit_price', OLD.unit_price,
            'subtotal', OLD.subtotal,
            'tax_rate', OLD.tax_rate
        ),

        (
            SELECT username
            FROM current_audit_user
            ORDER BY id DESC
            LIMIT 1
        )
    );

END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_sale_details_insert` AFTER INSERT ON `sale_details` FOR EACH ROW BEGIN

    DECLARE producto_nombre VARCHAR(255);

    SELECT name
    INTO producto_nombre
    FROM products
    WHERE id = NEW.product_id
    LIMIT 1;

    INSERT INTO audit_log (
        table_name,
        action_type,
        record_id,
        new_data,
        modified_by
    )
    VALUES (
        'sale_details',
        'INSERT',
        NEW.id,

        JSON_OBJECT(
            'sale_id', NEW.sale_id,
            'product_id', NEW.product_id,
            'product_name', producto_nombre,
            'quantity', NEW.quantity,
            'unit_price', NEW.unit_price,
            'subtotal', NEW.subtotal,
            'tax_rate', NEW.tax_rate
        ),

        (
            SELECT username
            FROM current_audit_user
            ORDER BY id DESC
            LIMIT 1
        )
    );

END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_sale_details_update` AFTER UPDATE ON `sale_details` FOR EACH ROW BEGIN

    DECLARE producto_old VARCHAR(255);
    DECLARE producto_new VARCHAR(255);

    SELECT name
    INTO producto_old
    FROM products
    WHERE id = OLD.product_id
    LIMIT 1;

    SELECT name
    INTO producto_new
    FROM products
    WHERE id = NEW.product_id
    LIMIT 1;

    INSERT INTO audit_log (
        table_name,
        action_type,
        record_id,
        old_data,
        new_data,
        modified_by
    )
    VALUES (
        'sale_details',
        'UPDATE',
        NEW.id,

        JSON_OBJECT(
            'sale_id', OLD.sale_id,
            'product_id', OLD.product_id,
            'product_name', producto_old,
            'quantity', OLD.quantity,
            'unit_price', OLD.unit_price,
            'subtotal', OLD.subtotal,
            'tax_rate', OLD.tax_rate
        ),

        JSON_OBJECT(
            'sale_id', NEW.sale_id,
            'product_id', NEW.product_id,
            'product_name', producto_new,
            'quantity', NEW.quantity,
            'unit_price', NEW.unit_price,
            'subtotal', NEW.subtotal,
            'tax_rate', NEW.tax_rate
        ),

        (
            SELECT username
            FROM current_audit_user
            ORDER BY id DESC
            LIMIT 1
        )
    );

END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tax_regimes`
--

CREATE TABLE `tax_regimes` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `tax_regimes`
--

INSERT INTO `tax_regimes` (`id`, `name`) VALUES
(1, 'General de Ley Personas Morales'),
(2, 'RESICO'),
(3, 'Régimen de Incorporación Fiscal'),
(4, 'Régimen de Actividades Empresariales y Profesionales'),
(5, 'Régimen de Sueldos y Salarios'),
(6, 'Régimen de Arrendamiento'),
(7, 'Régimen de Personas Morales con Fines no Lucrativos'),
(8, 'Régimen de Enajenación de Bienes'),
(9, 'Régimen de Dividendos'),
(10, 'Régimen de Plataformas Digitales');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(100) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Volcado de datos para la tabla `users`
--

INSERT INTO `users` (`id`, `username`, `password`, `first_name`, `last_name`, `phone`, `email`, `created_at`) VALUES
(8, 'Isbac', '$2y$10$tZlJN6.sBiHMhoep8Z3Rme7rGKVHJB0JAkw3V.5CHDsmDZaIbICgq', 'MANUEL ISBAC M', 'CHAVEZ VEGA', '6649998877', 'L21211077@tectijuana.edu.mx', '2026-11-04 22:07:03'),
(10, 'u_d465c71bc6803cd6b8dece05c2a2f872', '$2y$10$LstNsb3XVqtXV2F91mcHheSKJB88Fsqy5qwzR.n2IS/ZJDDQHMCx6', 'Usuario', '', NULL, 'administrador@swiftinvoice.com', '2026-11-29 07:59:31');

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `audit_log`
--
ALTER TABLE `audit_log`
  ADD PRIMARY KEY (`id_audit`);

--
-- Indices de la tabla `auth_login_attempts`
--
ALTER TABLE `auth_login_attempts`
  ADD PRIMARY KEY (`ip_hash`),
  ADD KEY `idx_auth_login_attempts_updated_at` (`updated_at`);

--
-- Indices de la tabla `business_types`
--
ALTER TABLE `business_types`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `clients`
--
ALTER TABLE `clients`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_email` (`email`),
  ADD UNIQUE KEY `unique_rfc` (`rfc`);

--
-- Indices de la tabla `companies`
--
ALTER TABLE `companies`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_business_type` (`business_type_id`),
  ADD KEY `fk_tax_regime` (`tax_regime_id`);

--
-- Indices de la tabla `current_audit_user`
--
ALTER TABLE `current_audit_user`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `invoices`
--
ALTER TABLE `invoices`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `invoice_number` (`invoice_number`),
  ADD KEY `sale_id` (`sale_id`);

--
-- Indices de la tabla `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `sales`
--
ALTER TABLE `sales`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `sale_details`
--
ALTER TABLE `sale_details`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sale_id` (`sale_id`),
  ADD KEY `product_id` (`product_id`);

--
-- Indices de la tabla `tax_regimes`
--
ALTER TABLE `tax_regimes`
  ADD PRIMARY KEY (`id`);

--
-- Indices de la tabla `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `audit_log`
--
ALTER TABLE `audit_log`
  MODIFY `id_audit` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=67;

--
-- AUTO_INCREMENT de la tabla `business_types`
--
ALTER TABLE `business_types`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `clients`
--
ALTER TABLE `clients`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT de la tabla `companies`
--
ALTER TABLE `companies`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de la tabla `current_audit_user`
--
ALTER TABLE `current_audit_user`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;

--
-- AUTO_INCREMENT de la tabla `invoices`
--
ALTER TABLE `invoices`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT de la tabla `products`
--
ALTER TABLE `products`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=91;

--
-- AUTO_INCREMENT de la tabla `sales`
--
ALTER TABLE `sales`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=51;

--
-- AUTO_INCREMENT de la tabla `sale_details`
--
ALTER TABLE `sale_details`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=149;

--
-- AUTO_INCREMENT de la tabla `tax_regimes`
--
ALTER TABLE `tax_regimes`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `companies`
--
ALTER TABLE `companies`
  ADD CONSTRAINT `fk_business_type` FOREIGN KEY (`business_type_id`) REFERENCES `business_types` (`id`),
  ADD CONSTRAINT `fk_tax_regime` FOREIGN KEY (`tax_regime_id`) REFERENCES `tax_regimes` (`id`);

--
-- Filtros para la tabla `invoices`
--
ALTER TABLE `invoices`
  ADD CONSTRAINT `invoices_ibfk_1` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`id`);

--
-- Filtros para la tabla `sale_details`
--
ALTER TABLE `sale_details`
  ADD CONSTRAINT `sale_details_ibfk_1` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`id`),
  ADD CONSTRAINT `sale_details_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
