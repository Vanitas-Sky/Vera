-- --------------------------------------------------------
-- Host:                         127.0.0.1
-- Versión del servidor:         8.0.30 - MySQL Community Server - GPL
-- SO del servidor:              Win64
-- HeidiSQL Versión:             12.1.0.6537
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


-- Volcando estructura de base de datos para vera
DROP DATABASE IF EXISTS `vera`;
CREATE DATABASE IF NOT EXISTS `vera` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `vera`;

-- Volcando estructura para tabla vera.bank_transactions
DROP TABLE IF EXISTS `bank_transactions`;
CREATE TABLE IF NOT EXISTS `bank_transactions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `transaction_date` date NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `withdrawal` decimal(12,2) NOT NULL DEFAULT '0.00',
  `deposit` decimal(12,2) NOT NULL DEFAULT '0.00',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `bank_transactions_company_id_foreign` (`company_id`),
  CONSTRAINT `bank_transactions_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.bank_transactions: ~0 rows (aproximadamente)

-- Volcando estructura para tabla vera.cfdis
DROP TABLE IF EXISTS `cfdis`;
CREATE TABLE IF NOT EXISTS `cfdis` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `uuid` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `rfc_issuer` varchar(13) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name_issuer` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `rfc_receiver` varchar(13) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name_receiver` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `invoice_type` enum('I','E','N') COLLATE utf8mb4_unicode_ci NOT NULL,
  `issue_date` datetime NOT NULL,
  `subtotal` decimal(12,2) NOT NULL,
  `vat_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `vat_retention` decimal(12,2) NOT NULL DEFAULT '0.00',
  `isr_retention` decimal(12,2) NOT NULL DEFAULT '0.00',
  `total` decimal(12,2) NOT NULL,
  `payment_method_code` varchar(5) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `payment_form_code` varchar(5) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `cfdi_use_code` varchar(5) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `deductibility_status` enum('VERDE','AMARILLO','ROJO') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'VERDE',
  `raw_xml_path` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `cfdis_uuid_unique` (`uuid`),
  KEY `cfdis_payment_method_code_foreign` (`payment_method_code`),
  KEY `cfdis_payment_form_code_foreign` (`payment_form_code`),
  KEY `cfdis_cfdi_use_code_foreign` (`cfdi_use_code`),
  KEY `idx_cfdis_company_date` (`company_id`,`issue_date`),
  KEY `idx_cfdis_deductibility` (`company_id`,`deductibility_status`),
  CONSTRAINT `cfdis_cfdi_use_code_foreign` FOREIGN KEY (`cfdi_use_code`) REFERENCES `sat_cfdi_uses` (`code`),
  CONSTRAINT `cfdis_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cfdis_payment_form_code_foreign` FOREIGN KEY (`payment_form_code`) REFERENCES `sat_payment_forms` (`code`),
  CONSTRAINT `cfdis_payment_method_code_foreign` FOREIGN KEY (`payment_method_code`) REFERENCES `sat_payment_methods` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.cfdis: ~0 rows (aproximadamente)

-- Volcando estructura para tabla vera.cfdi_items
DROP TABLE IF EXISTS `cfdi_items`;
CREATE TABLE IF NOT EXISTS `cfdi_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `cfdi_id` bigint unsigned NOT NULL,
  `sat_product_service_code` varchar(8) COLLATE utf8mb4_unicode_ci NOT NULL,
  `item_number` int NOT NULL,
  `original_description` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `nlp_interpreted_category` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `quantity` decimal(10,4) NOT NULL,
  `unit_price` decimal(12,2) NOT NULL,
  `subtotal` decimal(12,2) NOT NULL,
  `vat_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `deductibility_status` enum('VERDE','AMARILLO','ROJO') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'VERDE',
  PRIMARY KEY (`id`),
  KEY `cfdi_items_cfdi_id_foreign` (`cfdi_id`),
  KEY `idx_cfdi_items_prod_service` (`sat_product_service_code`),
  CONSTRAINT `cfdi_items_cfdi_id_foreign` FOREIGN KEY (`cfdi_id`) REFERENCES `cfdis` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cfdi_items_sat_product_service_code_foreign` FOREIGN KEY (`sat_product_service_code`) REFERENCES `sat_product_services` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.cfdi_items: ~0 rows (aproximadamente)

-- Volcando estructura para tabla vera.companies
DROP TABLE IF EXISTS `companies`;
CREATE TABLE IF NOT EXISTS `companies` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `rfc` varchar(13) COLLATE utf8mb4_unicode_ci NOT NULL,
  `legal_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `trade_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `postal_code` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tax_regime_code` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `pac_api_key_sandbox` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `companies_rfc_unique` (`rfc`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.companies: ~1 rows (aproximadamente)
INSERT INTO `companies` (`id`, `rfc`, `legal_name`, `trade_name`, `postal_code`, `tax_regime_code`, `pac_api_key_sandbox`, `created_at`, `updated_at`) VALUES
	(1, 'BIM011108DJ5', 'BIMBO', 'Vera AI', '29200', '601', NULL, '2026-08-01 05:08:56', '2026-08-05 03:02:19');

-- Volcando estructura para tabla vera.company_economic_activities
DROP TABLE IF EXISTS `company_economic_activities`;
CREATE TABLE IF NOT EXISTS `company_economic_activities` (
  `company_id` bigint unsigned NOT NULL,
  `sat_economic_activity_id` bigint unsigned NOT NULL,
  PRIMARY KEY (`company_id`,`sat_economic_activity_id`),
  KEY `company_economic_activities_sat_economic_activity_id_foreign` (`sat_economic_activity_id`),
  CONSTRAINT `company_economic_activities_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `company_economic_activities_sat_economic_activity_id_foreign` FOREIGN KEY (`sat_economic_activity_id`) REFERENCES `sat_economic_activities` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.company_economic_activities: ~1 rows (aproximadamente)
INSERT INTO `company_economic_activities` (`company_id`, `sat_economic_activity_id`) VALUES
	(1, 1);

-- Volcando estructura para tabla vera.employees
DROP TABLE IF EXISTS `employees`;
CREATE TABLE IF NOT EXISTS `employees` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `rfc` varchar(13) COLLATE utf8mb4_unicode_ci NOT NULL,
  `curp` varchar(18) COLLATE utf8mb4_unicode_ci NOT NULL,
  `full_name` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `position` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `cp` varchar(5) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `nss` varchar(11) COLLATE utf8mb4_unicode_ci NOT NULL,
  `clabe` varchar(18) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `hire_date` date DEFAULT NULL,
  `base_salary` decimal(10,2) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `employees_company_id_foreign` (`company_id`),
  CONSTRAINT `employees_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.employees: ~1 rows (aproximadamente)
INSERT INTO `employees` (`id`, `company_id`, `rfc`, `curp`, `full_name`, `email`, `position`, `cp`, `nss`, `clabe`, `hire_date`, `base_salary`, `is_active`, `created_at`, `updated_at`) VALUES
	(1, 1, 'CACX7605101P8', 'GOVG750311HMCTRM00', 'Alberto Gomez Vazquez', 'albertouchiha34@gmail.com', 'Contador', '29930', '27133501059', '012180001234567890', '2026-04-01', 40000.00, 1, '2026-08-02 03:01:25', '2026-08-02 03:01:25');

-- Volcando estructura para tabla vera.employee_deductions
DROP TABLE IF EXISTS `employee_deductions`;
CREATE TABLE IF NOT EXISTS `employee_deductions` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `employee_id` bigint unsigned NOT NULL,
  `sat_key` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount_type` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` decimal(10,4) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `employee_deductions_employee_id_foreign` (`employee_id`),
  CONSTRAINT `employee_deductions_employee_id_foreign` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.employee_deductions: ~2 rows (aproximadamente)
INSERT INTO `employee_deductions` (`id`, `employee_id`, `sat_key`, `description`, `amount_type`, `amount`, `is_active`, `created_at`, `updated_at`) VALUES
	(3, 1, '019', 'Sindicato', 'percentage_gross', 1.0000, 1, '2026-08-05 04:28:29', '2026-08-05 04:38:02'),
	(4, 1, '007', 'Pensión alimenticia', 'percentage_net', 25.0000, 1, '2026-08-05 04:30:38', '2026-08-05 04:38:33');

-- Volcando estructura para tabla vera.failed_jobs
DROP TABLE IF EXISTS `failed_jobs`;
CREATE TABLE IF NOT EXISTS `failed_jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.failed_jobs: ~0 rows (aproximadamente)

-- Volcando estructura para tabla vera.fixed_expenses
DROP TABLE IF EXISTS `fixed_expenses`;
CREATE TABLE IF NOT EXISTS `fixed_expenses` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `provider_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category` enum('RENTA','SEGURO','SERVICIO','OTRO') COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `monthly_amount` decimal(10,2) NOT NULL,
  `due_day` tinyint unsigned NOT NULL,
  `contract_start_date` date DEFAULT NULL,
  `contract_end_date` date DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fixed_expenses_company_id_foreign` (`company_id`),
  CONSTRAINT `fixed_expenses_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.fixed_expenses: ~2 rows (aproximadamente)
INSERT INTO `fixed_expenses` (`id`, `company_id`, `provider_name`, `category`, `description`, `monthly_amount`, `due_day`, `contract_start_date`, `contract_end_date`, `is_active`, `created_at`, `updated_at`) VALUES
	(1, 1, 'Telmex Fibra', 'SERVICIO', 'Servicio de Internet 90Mbs', 389.00, 3, '2026-05-07', NULL, 1, '2026-08-02 02:44:36', '2026-08-02 02:44:36'),
	(2, 1, 'GNP Seguros', 'SEGURO', 'Seguro general', 20000.00, 10, '2026-06-09', NULL, 1, '2026-08-02 05:00:26', '2026-08-02 05:00:26');

-- Volcando estructura para tabla vera.indispensability_matrices
DROP TABLE IF EXISTS `indispensability_matrices`;
CREATE TABLE IF NOT EXISTS `indispensability_matrices` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `sat_product_service_code` varchar(8) COLLATE utf8mb4_unicode_ci NOT NULL,
  `deductibility_status` enum('DEDUCIBLE','RIESGO','NO_DEDUCIBLE') COLLATE utf8mb4_unicode_ci NOT NULL,
  `notes` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_company_prod_service` (`company_id`,`sat_product_service_code`),
  KEY `indispensability_matrices_sat_product_service_code_foreign` (`sat_product_service_code`),
  CONSTRAINT `indispensability_matrices_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `indispensability_matrices_sat_product_service_code_foreign` FOREIGN KEY (`sat_product_service_code`) REFERENCES `sat_product_services` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.indispensability_matrices: ~5 rows (aproximadamente)
INSERT INTO `indispensability_matrices` (`id`, `company_id`, `sat_product_service_code`, `deductibility_status`, `notes`, `created_at`, `updated_at`) VALUES
	(1, 1, '81111500', 'DEDUCIBLE', 'Gasto fundamental para la operación del negocio.', '2026-08-01 05:08:56', '2026-08-01 05:08:56'),
	(2, 1, '43211500', 'DEDUCIBLE', 'Herramienta de trabajo estrictamente indispensable.', '2026-08-01 05:08:56', '2026-08-01 05:08:56'),
	(3, 1, '90101500', 'RIESGO', 'Evaluar si fue viático (a más de 50km) o gasto de representación.', '2026-08-01 05:08:56', '2026-08-01 05:08:56'),
	(4, 1, '50202300', 'NO_DEDUCIBLE', 'Gasto personal inconsistente con el giro tecnológico.', '2026-08-01 05:08:56', '2026-08-01 05:08:56'),
	(5, 1, '53101500', 'NO_DEDUCIBLE', 'Vestimenta no catalogada como uniforme oficial.', '2026-08-01 05:08:56', '2026-08-01 05:08:56');

-- Volcando estructura para tabla vera.invoices
DROP TABLE IF EXISTS `invoices`;
CREATE TABLE IF NOT EXISTS `invoices` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `uuid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `issuer_rfc` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `receiver_rfc` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(1) COLLATE utf8mb4_unicode_ci NOT NULL,
  `issue_date` datetime NOT NULL,
  `subtotal` decimal(12,2) NOT NULL,
  `iva` decimal(12,2) NOT NULL DEFAULT '0.00',
  `total` decimal(12,2) NOT NULL,
  `is_canceled` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `serie` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `folio` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `moneda` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'MXN',
  `metodo_pago` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `forma_pago` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `uso_cfdi` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `issuer_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `issuer_regimen` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `issuer_cp` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `receiver_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `receiver_regimen` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `receiver_cp` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `items` json DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `invoices_uuid_unique` (`uuid`),
  KEY `invoices_company_id_foreign` (`company_id`),
  CONSTRAINT `invoices_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.invoices: ~2 rows (aproximadamente)
INSERT INTO `invoices` (`id`, `company_id`, `uuid`, `issuer_rfc`, `receiver_rfc`, `type`, `issue_date`, `subtotal`, `iva`, `total`, `is_canceled`, `created_at`, `updated_at`, `serie`, `folio`, `moneda`, `metodo_pago`, `forma_pago`, `uso_cfdi`, `issuer_name`, `issuer_regimen`, `issuer_cp`, `receiver_name`, `receiver_regimen`, `receiver_cp`, `items`) VALUES
	(5, 1, '23668c11-5eae-44ca-a6fe-0457f123e0e7', 'EKU9003173C9', 'CACX7605101P8', 'I', '2026-08-01 20:47:13', 7500.00, 1200.00, 8700.00, 0, '2026-08-02 02:47:13', '2026-08-02 02:47:13', NULL, NULL, 'MXN', 'PUE', '01', 'G01', 'Vera Tech S.A. de C.V.', '601', '29950', 'TILIN', '605', '29950', '[{"unidad": "Pieza", "importe": 7500, "cantidad": "1", "descripcion": "Balón de futbol", "valor_unitario": "7500.00", "clave_prod_serv": "80111600"}]'),
	(6, 1, 'r80e2a98-039a-4507-9243-2846284e42d5', 'URE180429TM6', 'EKU9003173C9', 'E', '2026-08-01 17:47:20', 100.00, 16.00, 116.00, 0, '2026-08-02 03:04:48', '2026-08-02 03:04:48', NULL, NULL, 'MXN', 'PPD', '99', 'G01', 'ESCUELA KEMPER URGATE', NULL, NULL, 'UNIVERSIDAD ROBOTICA ESPAÑOLA', NULL, NULL, '[{"unidad": "Pieza", "importe": 100, "cantidad": 5, "descripcion": "Sabrita", "valor_unitario": 20, "clave_prod_serv": "50211503"}]');

-- Volcando estructura para tabla vera.llm_consultant_reports
DROP TABLE IF EXISTS `llm_consultant_reports`;
CREATE TABLE IF NOT EXISTS `llm_consultant_reports` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `period_year` int NOT NULL,
  `period_month` int NOT NULL,
  `executive_summary` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `recommendations_json` json NOT NULL,
  `generated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_company_period_llm` (`company_id`,`period_year`,`period_month`),
  CONSTRAINT `llm_consultant_reports_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.llm_consultant_reports: ~0 rows (aproximadamente)

-- Volcando estructura para tabla vera.migrations
DROP TABLE IF EXISTS `migrations`;
CREATE TABLE IF NOT EXISTS `migrations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.migrations: ~39 rows (aproximadamente)
INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
	(1, '2014_10_12_000000_create_users_table', 1),
	(2, '2014_10_12_100000_create_password_reset_tokens_table', 1),
	(3, '2019_08_19_000000_create_failed_jobs_table', 1),
	(4, '2019_12_14_000001_create_personal_access_tokens_table', 1),
	(5, '2026_07_25_030606_create_roles_table', 1),
	(6, '2026_07_25_030607_create_companies_table', 1),
	(7, '2026_07_25_030607_create_user_companies_table', 1),
	(8, '2026_07_25_030700_add_vera_fields_to_users_table', 1),
	(9, '2026_07_26_224318_create_sat_economic_activities_table', 1),
	(10, '2026_07_26_224318_create_sat_tax_regimes_table', 1),
	(11, '2026_07_26_224319_create_sat_cfdi_uses_table', 1),
	(12, '2026_07_26_224319_create_sat_payment_forms_table', 1),
	(13, '2026_07_26_224319_create_sat_payment_methods_table', 1),
	(14, '2026_07_26_224319_create_sat_product_services_table', 1),
	(15, '2026_07_26_231803_create_company_economic_activities_table', 1),
	(16, '2026_07_26_231815_create_indispensability_matrices_table', 1),
	(17, '2026_07_26_232650_create_cfdis_table', 1),
	(18, '2026_07_26_232651_create_cfdi_items_table', 1),
	(19, '2026_07_26_233143_create_employees_table', 1),
	(20, '2026_07_26_233144_create_fixed_expenses_table', 1),
	(21, '2026_07_26_233144_create_payroll_periods_table', 1),
	(22, '2026_07_26_233145_create_payroll_details_table', 1),
	(23, '2026_07_26_234800_create_notifications_table', 1),
	(24, '2026_07_26_234801_create_llm_consultant_reports_table', 1),
	(25, '2026_07_26_234801_create_risk_evaluations_table', 1),
	(26, '2026_07_26_235749_create_simulated_invoices_table', 1),
	(27, '2026_07_26_235800_add_idx_cfdis_company_date', 1),
	(28, '2026_07_26_235801_add_remaining_indices', 1),
	(29, '2026_07_27_220535_create_invoices_table', 1),
	(30, '2026_07_27_225324_add_details_to_invoices_table', 1),
	(31, '2026_07_28_220153_add_cfdi40_fields_to_invoices_table', 1),
	(32, '2026_07_29_193624_add_is_canceled_to_invoices_table', 1),
	(33, '2026_07_29_231225_create_bank_transactions_table', 1),
	(34, '2026_07_30_210521_add_professional_fields_to_employees_table', 1),
	(35, '2026_07_31_000001_add_cp_to_employees_table', 1),
	(36, '2026_08_01_212742_add_profile_fields_to_users_table', 2),
	(37, '2026_08_03_225448_create_employee_deductions_table', 3),
	(38, '2026_08_03_232156_add_custom_deductions_to_payroll_details_table', 4),
	(40, '2026_08_04_215847_update_amount_types_in_employee_deductions_table', 5);

-- Volcando estructura para tabla vera.notifications
DROP TABLE IF EXISTS `notifications`;
CREATE TABLE IF NOT EXISTS `notifications` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `alert_type` enum('VENCIMIENTO','DISCREPANCIA','ERROR_FORMA') COLLATE utf8mb4_unicode_ci NOT NULL,
  `priority` enum('BAJA','MEDIA','ALTA') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'MEDIA',
  `title` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `message` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_notifications_unread` (`company_id`,`is_read`),
  CONSTRAINT `notifications_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.notifications: ~0 rows (aproximadamente)

-- Volcando estructura para tabla vera.password_reset_tokens
DROP TABLE IF EXISTS `password_reset_tokens`;
CREATE TABLE IF NOT EXISTS `password_reset_tokens` (
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.password_reset_tokens: ~0 rows (aproximadamente)

-- Volcando estructura para tabla vera.payroll_details
DROP TABLE IF EXISTS `payroll_details`;
CREATE TABLE IF NOT EXISTS `payroll_details` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `payroll_period_id` bigint unsigned NOT NULL,
  `employee_id` bigint unsigned NOT NULL,
  `gross_salary` decimal(10,2) NOT NULL,
  `isr_retention` decimal(10,2) NOT NULL,
  `imss_employee` decimal(10,2) NOT NULL,
  `total_custom_deductions` decimal(10,2) NOT NULL DEFAULT '0.00',
  `custom_deductions_breakdown` json DEFAULT NULL,
  `net_salary` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `payroll_details_payroll_period_id_foreign` (`payroll_period_id`),
  KEY `payroll_details_employee_id_foreign` (`employee_id`),
  CONSTRAINT `payroll_details_employee_id_foreign` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`id`) ON DELETE CASCADE,
  CONSTRAINT `payroll_details_payroll_period_id_foreign` FOREIGN KEY (`payroll_period_id`) REFERENCES `payroll_periods` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.payroll_details: ~1 rows (aproximadamente)
INSERT INTO `payroll_details` (`id`, `payroll_period_id`, `employee_id`, `gross_salary`, `isr_retention`, `imss_employee`, `total_custom_deductions`, `custom_deductions_breakdown`, `net_salary`) VALUES
	(17, 17, 1, 40000.00, 6755.82, 1121.93, 8430.56, '[{"amount": 400, "sat_key": "019", "description": "Sindicato"}, {"amount": 8030.56, "sat_key": "007", "description": "Pensión alimenticia"}]', 23691.69);

-- Volcando estructura para tabla vera.payroll_periods
DROP TABLE IF EXISTS `payroll_periods`;
CREATE TABLE IF NOT EXISTS `payroll_periods` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `period_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `total_gross` decimal(12,2) NOT NULL,
  `total_isr_retention` decimal(12,2) NOT NULL,
  `total_imss_employee` decimal(12,2) NOT NULL,
  `total_imss_employer` decimal(12,2) NOT NULL,
  `total_net` decimal(12,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `payroll_periods_company_id_foreign` (`company_id`),
  CONSTRAINT `payroll_periods_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.payroll_periods: ~1 rows (aproximadamente)
INSERT INTO `payroll_periods` (`id`, `company_id`, `period_name`, `start_date`, `end_date`, `total_gross`, `total_isr_retention`, `total_imss_employee`, `total_imss_employer`, `total_net`, `created_at`, `updated_at`) VALUES
	(17, 1, 'Nómina - Agosto 2026', '2026-08-01', '2026-08-31', 40000.00, 6755.82, 1121.93, 0.00, 23691.69, '2026-08-05 05:19:19', '2026-08-05 05:19:19');

-- Volcando estructura para tabla vera.personal_access_tokens
DROP TABLE IF EXISTS `personal_access_tokens`;
CREATE TABLE IF NOT EXISTS `personal_access_tokens` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` bigint unsigned NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text COLLATE utf8mb4_unicode_ci,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.personal_access_tokens: ~0 rows (aproximadamente)

-- Volcando estructura para tabla vera.risk_evaluations
DROP TABLE IF EXISTS `risk_evaluations`;
CREATE TABLE IF NOT EXISTS `risk_evaluations` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `period_year` int NOT NULL,
  `period_month` int NOT NULL,
  `risk_score` tinyint unsigned NOT NULL,
  `anomalies_detected_json` json DEFAULT NULL,
  `evaluated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_company_period_risk` (`company_id`,`period_year`,`period_month`),
  CONSTRAINT `risk_evaluations_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.risk_evaluations: ~0 rows (aproximadamente)

-- Volcando estructura para tabla vera.roles
DROP TABLE IF EXISTS `roles`;
CREATE TABLE IF NOT EXISTS `roles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `roles_name_unique` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.roles: ~4 rows (aproximadamente)
INSERT INTO `roles` (`id`, `name`, `description`, `created_at`, `updated_at`) VALUES
	(1, 'SUPER_ADMIN', 'Acceso total a la plataforma y todas las empresas.', '2026-08-01 05:08:55', '2026-08-01 05:08:55'),
	(2, 'ADMIN_PYME', 'Administrador de la empresa (PyME) registrada.', '2026-08-01 05:08:55', '2026-08-01 05:08:55'),
	(3, 'ACCOUNTANT', 'Contador; puede modificar la Matriz de Indispensabilidad y calcular nominas.', '2026-08-01 05:08:55', '2026-08-01 05:08:55'),
	(4, 'OPERATOR', 'Capturista con acceso limitado a carga de informacion.', '2026-08-01 05:08:55', '2026-08-01 05:08:55');

-- Volcando estructura para tabla vera.sat_cfdi_uses
DROP TABLE IF EXISTS `sat_cfdi_uses`;
CREATE TABLE IF NOT EXISTS `sat_cfdi_uses` (
  `code` varchar(5) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.sat_cfdi_uses: ~5 rows (aproximadamente)
INSERT INTO `sat_cfdi_uses` (`code`, `description`) VALUES
	('G01', 'Adquisición de mercancías'),
	('G03', 'Gastos en general'),
	('I04', 'Equipo de computo y accesorios'),
	('I08', 'Otra maquinaria y equipo'),
	('P01', 'Por definir');

-- Volcando estructura para tabla vera.sat_economic_activities
DROP TABLE IF EXISTS `sat_economic_activities`;
CREATE TABLE IF NOT EXISTS `sat_economic_activities` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id`),
  UNIQUE KEY `sat_economic_activities_code_unique` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.sat_economic_activities: ~3 rows (aproximadamente)
INSERT INTO `sat_economic_activities` (`id`, `code`, `name`, `description`) VALUES
	(1, '541510', 'Servicios de diseño de sistemas de cómputo y servicios relacionados', 'Desarrollo de software y consultoría IT.'),
	(2, '541211', 'Servicios de contabilidad y auditoría', 'Despachos contables.'),
	(3, '722510', 'Servicios de preparación de alimentos y bebidas', 'Restaurantes y cafeterías.');

-- Volcando estructura para tabla vera.sat_payment_forms
DROP TABLE IF EXISTS `sat_payment_forms`;
CREATE TABLE IF NOT EXISTS `sat_payment_forms` (
  `code` varchar(5) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.sat_payment_forms: ~5 rows (aproximadamente)
INSERT INTO `sat_payment_forms` (`code`, `description`) VALUES
	('01', 'Efectivo'),
	('03', 'Transferencia electrónica de fondos'),
	('04', 'Tarjeta de crédito'),
	('28', 'Tarjeta de débito'),
	('99', 'Por definir');

-- Volcando estructura para tabla vera.sat_payment_methods
DROP TABLE IF EXISTS `sat_payment_methods`;
CREATE TABLE IF NOT EXISTS `sat_payment_methods` (
  `code` varchar(5) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.sat_payment_methods: ~2 rows (aproximadamente)
INSERT INTO `sat_payment_methods` (`code`, `description`) VALUES
	('PPD', 'Pago en parcialidades o diferido'),
	('PUE', 'Pago en una sola exhibición');

-- Volcando estructura para tabla vera.sat_product_services
DROP TABLE IF EXISTS `sat_product_services`;
CREATE TABLE IF NOT EXISTS `sat_product_services` (
  `code` varchar(8) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `similar_words` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.sat_product_services: ~5 rows (aproximadamente)
INSERT INTO `sat_product_services` (`code`, `description`, `similar_words`) VALUES
	('43211500', 'Computadoras', 'pc, laptop, ordenador, macbook, equipo'),
	('50202300', 'Bebidas no alcohólicas', 'agua, refresco, despensa, supermercado'),
	('53101500', 'Prendas de vestir', 'ropa, camisa, pantalon, zapatos'),
	('81111500', 'Servicios de ingeniería de software o hardware', 'desarrollo, programacion, codigo, app, web'),
	('90101500', 'Establecimientos para comer y beber', 'restaurante, viaticos, comida, cena, consumo');

-- Volcando estructura para tabla vera.sat_tax_regimes
DROP TABLE IF EXISTS `sat_tax_regimes`;
CREATE TABLE IF NOT EXISTS `sat_tax_regimes` (
  `code` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.sat_tax_regimes: ~3 rows (aproximadamente)
INSERT INTO `sat_tax_regimes` (`code`, `description`) VALUES
	('601', 'General de Ley Personas Morales'),
	('612', 'Personas Físicas con Actividades Empresariales y Profesionales'),
	('626', 'Régimen Simplificado de Confianza (RESICO)');

-- Volcando estructura para tabla vera.simulated_invoices
DROP TABLE IF EXISTS `simulated_invoices`;
CREATE TABLE IF NOT EXISTS `simulated_invoices` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `company_id` bigint unsigned NOT NULL,
  `test_uuid` varchar(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `receiver_rfc` varchar(13) COLLATE utf8mb4_unicode_ci NOT NULL,
  `receiver_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `receiver_postal_code` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `receiver_tax_regime_code` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `cfdi_use_code` varchar(5) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `payment_method_code` varchar(5) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `payment_form_code` varchar(5) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `total` decimal(12,2) NOT NULL,
  `pdf_sandbox_path` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `xml_sandbox_path` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `simulated_invoices_company_id_foreign` (`company_id`),
  KEY `simulated_invoices_cfdi_use_code_foreign` (`cfdi_use_code`),
  KEY `simulated_invoices_payment_method_code_foreign` (`payment_method_code`),
  KEY `simulated_invoices_payment_form_code_foreign` (`payment_form_code`),
  CONSTRAINT `simulated_invoices_cfdi_use_code_foreign` FOREIGN KEY (`cfdi_use_code`) REFERENCES `sat_cfdi_uses` (`code`),
  CONSTRAINT `simulated_invoices_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `simulated_invoices_payment_form_code_foreign` FOREIGN KEY (`payment_form_code`) REFERENCES `sat_payment_forms` (`code`),
  CONSTRAINT `simulated_invoices_payment_method_code_foreign` FOREIGN KEY (`payment_method_code`) REFERENCES `sat_payment_methods` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.simulated_invoices: ~0 rows (aproximadamente)

-- Volcando estructura para tabla vera.users
DROP TABLE IF EXISTS `users`;
CREATE TABLE IF NOT EXISTS `users` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `role_id` bigint unsigned DEFAULT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `job_title` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `timezone` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'America/Mexico_City',
  `profile_photo_path` varchar(2048) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `full_name` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `remember_token` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`),
  KEY `users_role_id_foreign` (`role_id`),
  CONSTRAINT `users_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.users: ~2 rows (aproximadamente)
INSERT INTO `users` (`id`, `role_id`, `name`, `email`, `phone`, `job_title`, `timezone`, `profile_photo_path`, `full_name`, `is_active`, `email_verified_at`, `password`, `remember_token`, `created_at`, `updated_at`) VALUES
	(1, 1, 'Admin Vera', 'albertouchiha34@gmail.com', '9615901403', 'Administrador Total', 'America/Mexico_City', 'profile-photos/PU16TvJ2uw2U.jpg', NULL, 1, '2026-08-02 04:20:13', '$2y$12$fAhcX8ezcuYTPIbPpDUsXOPFR43qoD0j6bcmOb7qGKMS5ZHhFm6jC', NULL, '2026-08-01 05:08:55', '2026-08-02 04:20:13'),
	(2, 3, 'Contador Pruebas', 'contador@despacho.com', NULL, NULL, 'America/Mexico_City', NULL, NULL, 1, NULL, '$2y$12$l08idA60b7qGvZUuJlPmv.lwz/eUyee.84rcwhNmoxwB37TwPiwGe', NULL, '2026-08-01 05:08:56', '2026-08-01 05:08:56');

-- Volcando estructura para tabla vera.user_companies
DROP TABLE IF EXISTS `user_companies`;
CREATE TABLE IF NOT EXISTS `user_companies` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `company_id` bigint unsigned NOT NULL,
  `role_in_company` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'ACCOUNTANT',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_companies_user_id_company_id_unique` (`user_id`,`company_id`),
  KEY `user_companies_company_id_foreign` (`company_id`),
  CONSTRAINT `user_companies_company_id_foreign` FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CONSTRAINT `user_companies_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Volcando datos para la tabla vera.user_companies: ~1 rows (aproximadamente)
INSERT INTO `user_companies` (`id`, `user_id`, `company_id`, `role_in_company`, `created_at`, `updated_at`) VALUES
	(1, 1, 1, 'SUPER_ADMIN', NULL, NULL);

/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;
