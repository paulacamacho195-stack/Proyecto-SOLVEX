-- =====================================================================
--  Solvex Service Platform  ·  Base de datos MySQL / MariaDB
--  Importar desde phpMyAdmin:  Importar > Elegir archivo > solvex.sql > Continuar
--  (el script crea la base "solvex" si no existe)
--  Equivale a ejecutar:  php artisan migrate --seed
-- =====================================================================
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
SET time_zone = '-05:00';

CREATE DATABASE IF NOT EXISTS `solvex` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `solvex`;

DROP TABLE IF EXISTS `audit_events`, `negative_reports`, `complaints`, `reviews`, `chat_messages`,
  `service_request_photos`, `service_requests`, `job_offers`, `technician_documents`, `technician_profiles`,
  `services`, `personal_access_tokens`, `sessions`, `password_reset_tokens`, `users`, `cache`, `cache_locks`,
  `jobs`, `job_batches`, `failed_jobs`, `migrations`;

CREATE TABLE `users` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `login_id` varchar(30) NOT NULL,
  `code` varchar(20) NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `role` varchar(20) NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'Activo',
  `city` varchar(80) NOT NULL DEFAULT 'Bogotá',
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `last_access_at` timestamp NULL DEFAULT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_login_id_unique` (`login_id`),
  UNIQUE KEY `users_code_unique` (`code`),
  UNIQUE KEY `users_email_unique` (`email`),
  KEY `users_role_index` (`role`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text,
  `payload` longtext NOT NULL,
  `last_activity` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sessions_user_id_index` (`user_id`),
  KEY `sessions_last_activity_index` (`last_activity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_locks_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint unsigned NOT NULL,
  `reserved_at` int unsigned DEFAULT NULL,
  `available_at` int unsigned NOT NULL,
  `created_at` int unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `jobs_queue_index` (`queue`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int NOT NULL,
  `pending_jobs` int NOT NULL,
  `failed_jobs` int NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext,
  `cancelled_at` int DEFAULT NULL,
  `created_at` int NOT NULL,
  `finished_at` int DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `failed_jobs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `personal_access_tokens` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint unsigned NOT NULL,
  `name` text NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  KEY `personal_access_tokens_expires_at_index` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `services` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(60) NOT NULL,
  `description` varchar(255) NOT NULL,
  `items` json NOT NULL,
  `image_url` varchar(500) DEFAULT NULL,
  `image_alt` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `services_name_unique` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `technician_profiles` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` bigint unsigned NOT NULL,
  `specialty` varchar(60) NOT NULL,
  `initials` varchar(4) DEFAULT NULL,
  `coverage` varchar(255) NOT NULL DEFAULT 'Ciudad Bolívar',
  `coverage_detail` varchar(255) DEFAULT NULL,
  `description` text,
  `rating` decimal(2,1) DEFAULT NULL,
  `reviews_count` int unsigned NOT NULL DEFAULT 0,
  `availability` varchar(20) NOT NULL DEFAULT 'Disponible',
  `verification` varchar(20) NOT NULL DEFAULT 'Pendiente',
  `account_status` varchar(40) NOT NULL DEFAULT 'Pendiente de activación',
  `reports_count` int unsigned NOT NULL DEFAULT 0,
  `observation` text,
  `tools` json DEFAULT NULL,
  `photos` json DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `technician_profiles_user_id_unique` (`user_id`),
  KEY `technician_profiles_specialty_index` (`specialty`),
  KEY `technician_profiles_verification_index` (`verification`),
  CONSTRAINT `technician_profiles_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `technician_documents` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `technician_profile_id` bigint unsigned NOT NULL,
  `name` varchar(255) NOT NULL,
  `file_path` varchar(255) DEFAULT NULL,
  `uploaded_at` date DEFAULT NULL,
  `status` varchar(30) NOT NULL DEFAULT 'Pendiente',
  `required` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `technician_documents_technician_profile_id_foreign` (`technician_profile_id`),
  CONSTRAINT `technician_documents_technician_profile_id_foreign` FOREIGN KEY (`technician_profile_id`) REFERENCES `technician_profiles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `job_offers` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `category` varchar(60) NOT NULL,
  `address` varchar(255) NOT NULL,
  `description` text NOT NULL,
  `availability` varchar(20) NOT NULL DEFAULT 'Disponible',
  `schedule` varchar(255) DEFAULT NULL,
  `latitude` decimal(10,7) NOT NULL,
  `longitude` decimal(10,7) NOT NULL,
  `rating` decimal(2,1) NOT NULL DEFAULT 0.0,
  `reviews_count` int unsigned NOT NULL DEFAULT 0,
  `latest_review` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `service_requests` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(30) NOT NULL,
  `group_id` varchar(30) NOT NULL,
  `client_id` bigint unsigned NOT NULL,
  `technician_id` bigint unsigned DEFAULT NULL,
  `service` varchar(60) NOT NULL,
  `description` text NOT NULL,
  `address` varchar(255) NOT NULL,
  `latitude` decimal(10,7) NOT NULL,
  `longitude` decimal(10,7) NOT NULL,
  `contact_phone` varchar(30) DEFAULT NULL,
  `contact_email` varchar(255) DEFAULT NULL,
  `status` varchar(40) NOT NULL DEFAULT 'Pendiente de revisión',
  `feedback` text,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `service_requests_code_unique` (`code`),
  KEY `service_requests_group_id_index` (`group_id`),
  KEY `service_requests_status_index` (`status`),
  KEY `service_requests_client_id_foreign` (`client_id`),
  KEY `service_requests_technician_id_foreign` (`technician_id`),
  CONSTRAINT `service_requests_client_id_foreign` FOREIGN KEY (`client_id`) REFERENCES `users` (`id`),
  CONSTRAINT `service_requests_technician_id_foreign` FOREIGN KEY (`technician_id`) REFERENCES `technician_profiles` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `service_request_photos` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `service_request_id` bigint unsigned NOT NULL,
  `url` longtext NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `service_request_photos_service_request_id_foreign` (`service_request_id`),
  CONSTRAINT `service_request_photos_service_request_id_foreign` FOREIGN KEY (`service_request_id`) REFERENCES `service_requests` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `chat_messages` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `service_request_id` bigint unsigned NOT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `sender_role` varchar(20) NOT NULL,
  `body` text NOT NULL,
  `attachment` text,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `chat_messages_service_request_id_foreign` (`service_request_id`),
  KEY `chat_messages_user_id_foreign` (`user_id`),
  CONSTRAINT `chat_messages_service_request_id_foreign` FOREIGN KEY (`service_request_id`) REFERENCES `service_requests` (`id`) ON DELETE CASCADE,
  CONSTRAINT `chat_messages_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `reviews` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `technician_profile_id` bigint unsigned DEFAULT NULL,
  `service_request_id` bigint unsigned DEFAULT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `author_name` varchar(120) NOT NULL,
  `initials` varchar(4) DEFAULT NULL,
  `rating` tinyint unsigned NOT NULL,
  `title` varchar(255) DEFAULT NULL,
  `comment` text NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `reviews_technician_profile_id_foreign` (`technician_profile_id`),
  KEY `reviews_service_request_id_foreign` (`service_request_id`),
  KEY `reviews_user_id_foreign` (`user_id`),
  CONSTRAINT `reviews_technician_profile_id_foreign` FOREIGN KEY (`technician_profile_id`) REFERENCES `technician_profiles` (`id`) ON DELETE SET NULL,
  CONSTRAINT `reviews_service_request_id_foreign` FOREIGN KEY (`service_request_id`) REFERENCES `service_requests` (`id`) ON DELETE SET NULL,
  CONSTRAINT `reviews_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `complaints` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(30) NOT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `type` varchar(30) NOT NULL DEFAULT 'Queja',
  `order_number` varchar(30) DEFAULT NULL,
  `subject` varchar(255) NOT NULL,
  `details` text NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'Recibido',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `complaints_code_unique` (`code`),
  KEY `complaints_user_id_foreign` (`user_id`),
  CONSTRAINT `complaints_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `negative_reports` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(20) NOT NULL,
  `client_id` bigint unsigned DEFAULT NULL,
  `technician_profile_id` bigint unsigned DEFAULT NULL,
  `client_name` varchar(120) NOT NULL,
  `technician_name` varchar(120) NOT NULL,
  `service_code` varchar(30) NOT NULL,
  `reason` varchar(255) NOT NULL,
  `priority` varchar(10) NOT NULL DEFAULT 'Media',
  `status` varchar(20) NOT NULL DEFAULT 'Nuevo',
  `notes` text,
  `reported_at` date NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `negative_reports_code_unique` (`code`),
  KEY `negative_reports_service_code_index` (`service_code`),
  KEY `negative_reports_client_id_foreign` (`client_id`),
  KEY `negative_reports_technician_profile_id_foreign` (`technician_profile_id`),
  CONSTRAINT `negative_reports_client_id_foreign` FOREIGN KEY (`client_id`) REFERENCES `users` (`id`) ON DELETE SET NULL,
  CONSTRAINT `negative_reports_technician_profile_id_foreign` FOREIGN KEY (`technician_profile_id`) REFERENCES `technician_profiles` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `audit_events` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(30) NOT NULL,
  `user_id` bigint unsigned DEFAULT NULL,
  `event_type` varchar(255) NOT NULL,
  `record` varchar(40) NOT NULL,
  `status` varchar(30) NOT NULL,
  `occurred_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `audit_events_code_unique` (`code`),
  KEY `audit_events_user_id_foreign` (`user_id`),
  CONSTRAINT `audit_events_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `migrations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) NOT NULL,
  `batch` int NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `migrations` (`migration`, `batch`) VALUES
  ('0001_01_01_000000_create_users_table', 1),
  ('0001_01_01_000001_create_cache_table', 1),
  ('0001_01_01_000002_create_jobs_table', 1),
  ('2026_11_22_000001_create_personal_access_tokens_table', 1),
  ('2026_11_22_000002_create_catalog_tables', 1),
  ('2026_11_22_000003_create_service_requests_tables', 1),
  ('2026_11_22_000004_create_feedback_and_audit_tables', 1);

-- ------------------------------ DATOS INICIALES ------------------------------
INSERT INTO `services` (`name`, `description`, `items`, `image_url`, `image_alt`, `created_at`, `updated_at`) VALUES
  ('Electricidad', 'Soluciones eléctricas seguras para cada espacio de tu hogar.', '["Reparación de cortocircuitos", "Cambio de breakers", "Iluminación LED", "Acometidas y tableros eléctricos"]', 'https://images.unsplash.com/photo-1544724569-5f546fd6f2b5?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=85&w=900', 'Tablero eléctrico profesional con breakers y cableado organizado', '2026-11-22 00:00:00', '2026-11-22 00:00:00'),
  ('Gas', 'Instalación, diagnóstico y certificación para tu tranquilidad.', '["Detección y reparación de fugas", "Mantenimiento de calentadores y boilers", "Conversión de redes de gas", "Certificación de redes residenciales"]', 'https://images.unsplash.com/photo-1676210134188-4c05dd172f89?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=85&w=900', 'Técnico realizando mantenimiento profesional a una red de gas', '2026-11-22 00:00:00', '2026-11-22 00:00:00'),
  ('Cerrajería', 'Acceso y protección profesional para tu vivienda o negocio.', '["Apertura de puertas", "Cambio de guarda o bombín", "Cerraduras inteligentes", "Duplicado de llaves"]', 'https://images.unsplash.com/flagged/photo-1564767609213-c75ee685263a?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=85&w=900', 'Cerrajero instalando una manija y cerradura de seguridad', '2026-11-22 00:00:00', '2026-11-22 00:00:00');

INSERT INTO `users` (`id`, `login_id`, `code`, `name`, `email`, `phone`, `password`, `role`, `status`, `city`, `created_at`, `updated_at`, `last_access_at`) VALUES
  (1, '1985412478', 'CLI-0101', 'Carlos Ramírez', 'carlos@email.co', '310 555 0198', '$2y$12$K8HtSdr0MJhw8oUVuajpyOabV4Ce6dez5aJHQXoNngF4NvNVso.HS', 'cliente', 'Activo', 'Bogotá', '2025-06-12 08:30:00', '2025-06-12 08:30:00', '2026-11-22 00:00:00'),
  (2, 'CLI-0102', 'CLI-0102', 'Laura Martínez', 'laura@email.co', NULL, '$2y$12$wtGZ7BLrYIx1vTZRyO49rewUKajYwGeHgylvzAD.fGdgGlwWsSDDK', 'cliente', 'Activo', 'Bogotá', '2025-06-10 14:10:00', '2025-06-10 14:10:00', '2025-06-16 09:00:00'),
  (3, 'CLI-0103', 'CLI-0103', 'Andrés Gómez', 'andres@email.co', NULL, '$2y$12$wtGZ7BLrYIx1vTZRyO49rewUKajYwGeHgylvzAD.fGdgGlwWsSDDK', 'cliente', 'Inactivo', 'Bogotá', '2025-05-02 11:40:00', '2025-05-02 11:40:00', NULL),
  (4, '0354', 'GER-0001', 'Laura Mendoza', 'gerencia@solvex.co', NULL, '$2y$12$Q75e62cpuenLxPq2.J36nu6dC9l1pDvK1iMaFNq4xiDD0sHjfFS3a', 'gerente', 'Activo', 'Bogotá', '2025-01-01 08:00:00', '2025-01-01 08:00:00', NULL),
  (5, '1254654874', 'TEC-0241', 'Javier Moreno', 'javier@solvex.co', '310 456 7821', '$2y$12$5OoqyR5Uz56pMyS5UiL.her8BAl2.8rD0niMsyYEooKhOXrHpns62', 'técnico', 'Activo', 'Bogotá', '2025-06-08 09:20:00', '2025-06-08 09:20:00', NULL),
  (6, 'TEC-0242', 'TEC-0242', 'María Vega', 'maria@solvex.co', '315 803 1149', '$2y$12$wtGZ7BLrYIx1vTZRyO49rewUKajYwGeHgylvzAD.fGdgGlwWsSDDK', 'técnico', 'Activo', 'Bogotá', '2025-06-16 15:45:00', '2025-06-16 15:45:00', NULL),
  (7, 'TEC-0243', 'TEC-0243', 'Luis Herrera', 'luis@solvex.co', '300 228 9012', '$2y$12$wtGZ7BLrYIx1vTZRyO49rewUKajYwGeHgylvzAD.fGdgGlwWsSDDK', 'técnico', 'Activo', 'Bogotá', '2025-05-03 10:05:00', '2025-05-03 10:05:00', NULL);

INSERT INTO `technician_profiles` (`id`, `user_id`, `specialty`, `initials`, `coverage`, `coverage_detail`, `description`, `rating`, `reviews_count`, `availability`, `verification`, `account_status`, `reports_count`, `observation`, `tools`, `photos`, `created_at`, `updated_at`) VALUES
  (1, 5, 'Electricidad', 'JM', 'Lucero Alto', 'Lucero Alto y barrios cercanos', 'Técnico electricista certificado con 9 años de experiencia en instalaciones residenciales, tableros y diagnóstico de fallas.', 4.9, 32, 'Disponible', 'Aprobado', 'Activo', 0, '', '["Multímetro digital", "Pinza amperimétrica", "Taladro percutor", "Detector de voltaje"]', '[0, 1, 3]', '2026-11-22 00:00:00', '2026-11-22 00:00:00'),
  (2, 6, 'Gas', 'MV', 'Candelaria La Nueva', 'Candelaria La Nueva y Arborizadora', 'Especialista en redes internas, detección de fugas y mantenimiento preventivo de calentadores.', 4.8, 27, 'En Ruta', 'Pendiente', 'Pendiente de activación', 0, '', '["Detector de fugas", "Manómetro", "Llaves de tubería", "Analizador de combustión"]', '[2, 1, 0]', '2026-11-22 00:00:00', '2026-11-22 00:00:00'),
  (3, 7, 'Cerrajería', 'LH', 'San Francisco', 'San Francisco y Meissen', 'Cerrajero profesional para aperturas, cambios de guardas e instalación de cerraduras de seguridad.', 4.7, 19, 'Ocupado', 'Rechazado', 'Pendiente de activación', 2, 'Certificado pendiente de corrección.', '["Kit de ganzúas", "Extractor de cilindros", "Taladro inalámbrico", "Duplicadora portátil"]', '[3, 0, 2]', '2026-11-22 00:00:00', '2026-11-22 00:00:00');

INSERT INTO `technician_documents` (`technician_profile_id`, `name`, `uploaded_at`, `status`, `required`, `created_at`, `updated_at`) VALUES
  (1, 'Documento de identidad', '2025-06-08', 'Válido', 1, '2026-11-22 00:00:00', '2026-11-22 00:00:00'),
  (1, 'Certificado profesional', '2025-06-08', 'Válido', 1, '2026-11-22 00:00:00', '2026-11-22 00:00:00'),
  (2, 'Documento de identidad', '2025-06-16', 'Pendiente', 1, '2026-11-22 00:00:00', '2026-11-22 00:00:00'),
  (2, 'Certificado profesional', '2025-06-16', 'Pendiente', 1, '2026-11-22 00:00:00', '2026-11-22 00:00:00'),
  (3, 'Documento de identidad', '2025-05-03', 'Válido', 1, '2026-11-22 00:00:00', '2026-11-22 00:00:00'),
  (3, 'Certificado profesional', NULL, 'Pendiente', 1, '2026-11-22 00:00:00', '2026-11-22 00:00:00');

INSERT INTO `job_offers` (`id`, `category`, `address`, `description`, `availability`, `schedule`, `latitude`, `longitude`, `rating`, `reviews_count`, `latest_review`, `created_at`, `updated_at`) VALUES
  (1, 'Electricidad', 'Lucero Alto', 'Se fue la luz de la cocina y los tomacorrientes producen chispas.', 'Disponible', 'Hoy, 2:00–5:00 p. m.', 4.5507, -74.1458, 4.9, 42, 'Excelente comunicación, información clara y trato respetuoso.', '2026-11-22 00:00:00', '2026-11-22 00:00:00'),
  (2, 'Gas', 'Candelaria La Nueva', 'El calentador no enciende y necesito revisión preventiva de la red.', 'En Ruta', 'Mañana, 8:00–11:00 a. m.', 4.5658, -74.1512, 4.7, 28, 'Todo estaba preparado y el servicio se pudo realizar a tiempo.', '2026-11-22 00:00:00', '2026-11-22 00:00:00'),
  (3, 'Cerrajería', 'Arborizadora Alta', 'Necesito cambiar la guarda principal e instalar una cerradura digital.', 'Ocupado', 'Sábado, 9:00 a. m.', 4.5732, -74.1595, 4.5, 17, 'Cliente verificado, amable y puntual durante la visita.', '2026-11-22 00:00:00', '2026-11-22 00:00:00');

INSERT INTO `service_requests` (`id`, `code`, `group_id`, `client_id`, `technician_id`, `service`, `description`, `address`, `latitude`, `longitude`, `contact_phone`, `contact_email`, `status`, `created_at`, `updated_at`) VALUES
  (1, 'SVX-2025-0152', 'SVX-2025-0152', 1, 1, 'Electricidad', 'El breaker principal se baja cuando conecto la lavadora y se percibe olor a cable caliente cerca del tablero.', 'Barrio Lucero Alto, Calle 70 Sur #18-24', 4.5507, -74.1458, '310 555 0198', 'carlos@email.co', 'Pendiente de revisión', '2025-06-18 10:42:00', '2025-06-18 10:42:00');

INSERT INTO `service_request_photos` (`service_request_id`, `url`, `created_at`, `updated_at`) VALUES
  (1, 'https://images.unsplash.com/photo-1544724569-5f546fd6f2b5?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=80&w=700', '2026-11-22 00:00:00', '2026-11-22 00:00:00');

INSERT INTO `reviews` (`technician_profile_id`, `author_name`, `initials`, `rating`, `comment`, `created_at`, `updated_at`) VALUES
  (1, 'Laura Martínez', 'LM', 5, 'Excelente servicio, muy puntual y profesional. Explicó la reparación y dejó todo limpio.', '2025-06-12 00:00:00', '2025-06-12 00:00:00'),
  (1, 'Andrés Gómez', 'AG', 5, 'Solucionó el problema del tablero rápidamente. La comunicación fue clara desde el inicio.', '2025-06-08 00:00:00', '2025-06-08 00:00:00'),
  (1, 'Camila Ruiz', 'CR', 4, 'Buen trabajo y atención amable. Volvería a contratar el servicio para futuros mantenimientos.', '2025-05-29 00:00:00', '2025-05-29 00:00:00'),
  (1, 'Pedro Sánchez', 'PS', 5, 'Muy recomendado. Llegó a tiempo y el precio final coincidió con lo acordado.', '2025-05-18 00:00:00', '2025-05-18 00:00:00');

INSERT INTO `negative_reports` (`code`, `client_id`, `technician_profile_id`, `client_name`, `technician_name`, `service_code`, `reason`, `priority`, `status`, `notes`, `reported_at`, `created_at`, `updated_at`) VALUES
  ('REP-0081', 2, 3, 'Laura Martínez', 'Luis Herrera', 'SVX-2025-0141', 'Servicio incompleto', 'Alta', 'Nuevo', '', '2025-06-17', '2026-11-22 00:00:00', '2026-11-22 00:00:00'),
  ('REP-0079', 1, 3, 'Carlos Ramírez', 'Luis Herrera', 'SVX-2025-0133', 'Comunicación inadecuada', 'Media', 'En revisión', 'Se solicitó respuesta al técnico.', '2025-06-10', '2026-11-22 00:00:00', '2026-11-22 00:00:00'),
  ('REP-0074', NULL, 2, 'Camila Ruiz', 'María Vega', 'SVX-2025-0120', 'Cobro diferente al acordado', 'Baja', 'Resuelto', 'Acuerdo aclarado por ambas partes.', '2025-06-02', '2026-11-22 00:00:00', '2026-11-22 00:00:00');

INSERT INTO `audit_events` (`code`, `event_type`, `record`, `status`, `occurred_at`, `created_at`, `updated_at`) VALUES
  ('AUD-101', 'Solicitud recibida', 'SVX-2025-0152', 'Pendiente', '2025-06-18 10:42:00', '2026-11-22 00:00:00', '2026-11-22 00:00:00'),
  ('AUD-100', 'Reporte negativo recibido', 'REP-0081', 'Nuevo', '2025-06-17 16:18:00', '2026-11-22 00:00:00', '2026-11-22 00:00:00'),
  ('AUD-099', 'Nuevo técnico registrado', 'TEC-0242', 'Pendiente', '2025-06-16 15:45:00', '2026-11-22 00:00:00', '2026-11-22 00:00:00'),
  ('AUD-098', 'Nuevo cliente registrado', 'CLI-0101', 'Activo', '2025-06-12 08:30:00', '2026-11-22 00:00:00', '2026-11-22 00:00:00');

SET FOREIGN_KEY_CHECKS = 1;
