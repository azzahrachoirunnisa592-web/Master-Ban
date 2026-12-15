CREATE DATABASE IF NOT EXISTS `Masterban_metro`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `Masterban_metro`;

CREATE TABLE IF NOT EXISTS users (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  username VARCHAR(40) NOT NULL,
  display_name VARCHAR(100) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  role ENUM('admin', 'member') NOT NULL DEFAULT 'member',
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS products (
  code VARCHAR(32) NOT NULL,
  brand VARCHAR(80) NOT NULL,
  name VARCHAR(120) NOT NULL,
  size VARCHAR(30) NOT NULL,
  type ENUM('Tubeless', 'Tube Type') NOT NULL,
  price INT UNSIGNED NOT NULL,
  durability TINYINT UNSIGNED NOT NULL,
  comfort TINYINT UNSIGNED NOT NULL,
  grip TINYINT UNSIGNED NOT NULL,
  stock INT UNSIGNED NOT NULL DEFAULT 0,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (code),
  KEY ix_products_active_size (is_active, size),
  CONSTRAINT chk_products_durability CHECK (durability BETWEEN 1 AND 5),
  CONSTRAINT chk_products_comfort CHECK (comfort BETWEEN 1 AND 5),
  CONSTRAINT chk_products_grip CHECK (grip BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS settings (
  setting_key VARCHAR(60) NOT NULL,
  setting_value VARCHAR(255) NOT NULL,
  PRIMARY KEY (setting_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS orders (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_number VARCHAR(32) NOT NULL,
  created_by BIGINT UNSIGNED NOT NULL,
  customer_name VARCHAR(100) NOT NULL,
  product_subtotal INT UNSIGNED NOT NULL,
  installation_total INT UNSIGNED NOT NULL,
  total INT UNSIGNED NOT NULL,
  status ENUM('confirmed') NOT NULL DEFAULT 'confirmed',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_orders_number (order_number),
  KEY ix_orders_created_at (created_at),
  CONSTRAINT fk_orders_user FOREIGN KEY (created_by) REFERENCES users (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS order_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id BIGINT UNSIGNED NOT NULL,
  product_code VARCHAR(32) NOT NULL,
  product_name VARCHAR(220) NOT NULL,
  size VARCHAR(30) NOT NULL,
  unit_price INT UNSIGNED NOT NULL,
  quantity INT UNSIGNED NOT NULL,
  installation_fee INT UNSIGNED NOT NULL,
  line_total INT UNSIGNED NOT NULL,
  PRIMARY KEY (id),
  KEY ix_order_items_order (order_id),
  CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES orders (id),
  CONSTRAINT fk_order_items_product FOREIGN KEY (product_code) REFERENCES products (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO products
  (code, brand, name, size, type, price, durability, comfort, grip, stock, is_active)
VALUES
  ('MB-001', 'Michelin', 'Pilot Street 2', '80/90-14', 'Tubeless', 368000, 5, 4, 5, 8, 1),
  ('MB-002', 'IRC', 'NR91', '80/90-14', 'Tubeless', 248000, 4, 4, 4, 12, 1),
  ('MB-003', 'FDR', 'City Force', '80/90-14', 'Tubeless', 229000, 3, 4, 4, 6, 1),
  ('MB-004', 'Pirelli', 'Angel Scooter', '90/90-14', 'Tubeless', 415000, 5, 5, 5, 4, 1),
  ('MB-005', 'Aspira', 'Premio Sportivo', '90/90-14', 'Tubeless', 279000, 4, 4, 4, 9, 1),
  ('MB-006', 'IRC', 'NR73', '70/90-14', 'Tube Type', 198000, 4, 3, 3, 7, 1),
  ('MB-007', 'Michelin', 'Pilot Street', '80/90-17', 'Tubeless', 389000, 5, 4, 5, 5, 1),
  ('MB-008', 'FDR', 'Sport XR Evo', '80/90-17', 'Tubeless', 295000, 4, 4, 5, 10, 1),
  ('MB-009', 'IRC', 'NR88', '90/80-17', 'Tubeless', 337000, 4, 4, 5, 3, 1),
  ('MB-010', 'Aspira', 'Premio Sportivo', '90/80-17', 'Tube Type', 246000, 4, 3, 4, 0, 1),
  ('MB-011', 'Pirelli', 'Diablo Rosso Sport', '100/80-17', 'Tubeless', 562000, 5, 4, 5, 2, 1),
  ('MB-012', 'FDR', 'Sport XR Evo', '100/80-17', 'Tubeless', 349000, 4, 4, 5, 6, 1),
  ('MB-013', 'IRC', 'NR73', '90/90-14', 'Tube Type', 218000, 4, 3, 3, 5, 1),
  ('MB-014', 'Michelin', 'Pilot Street 2', '90/80-17', 'Tubeless', 428000, 5, 4, 5, 0, 1)
ON DUPLICATE KEY UPDATE code = VALUES(code);

INSERT INTO settings (setting_key, setting_value)
VALUES ('installation_fee', '25000')
ON DUPLICATE KEY UPDATE setting_key = VALUES(setting_key);
