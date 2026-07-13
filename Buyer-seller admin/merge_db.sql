-- =============================================================================
-- SQL Migration Script: Merge 'newschema' into 'buyer_seller'
-- =============================================================================

SET FOREIGN_KEY_CHECKS = 0;
USE buyer_seller;

DROP TRIGGER IF EXISTS trg_users_before_insert;
DROP TRIGGER IF EXISTS trg_users_before_update;
DROP TRIGGER IF EXISTS trg_listings_before_insert;
DROP TRIGGER IF EXISTS trg_listings_before_update;
DROP TRIGGER IF EXISTS trg_orders_before_insert;
DROP TRIGGER IF EXISTS trg_orders_before_update;

-- 1. Create admin_categories table explicitly
DROP TABLE IF EXISTS admin_categories;
CREATE TABLE admin_categories (
  id bigint(20) NOT NULL AUTO_INCREMENT,
  parent_id bigint(20) DEFAULT NULL,
  name varchar(150) NOT NULL,
  slug varchar(200) DEFAULT NULL,
  is_active tinyint(1) DEFAULT 1,
  created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY slug (slug),
  KEY parent_id (parent_id),
  CONSTRAINT fk_admin_categories_parent FOREIGN KEY (parent_id) REFERENCES admin_categories (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Alter 'users' table in buyer_seller to add missing columns from user backend
ALTER TABLE users 
  DROP COLUMN IF EXISTS name,
  DROP COLUMN IF EXISTS email,
  DROP COLUMN IF EXISTS password,
  DROP COLUMN IF EXISTS status,
  DROP COLUMN IF EXISTS store_name,
  DROP COLUMN IF EXISTS store_verified,
  DROP COLUMN IF EXISTS email_verified,
  DROP COLUMN IF EXISTS joined_time,
  DROP COLUMN IF EXISTS rating,
  DROP COLUMN IF EXISTS rating_count,
  DROP COLUMN IF EXISTS kyc_aadhaar_verified,
  DROP COLUMN IF EXISTS kyc_pan_verified,
  DROP COLUMN IF EXISTS kyc_bank_verified;

ALTER TABLE users 
  ADD COLUMN name VARCHAR(100) DEFAULT NULL,
  ADD COLUMN email VARCHAR(100) DEFAULT NULL,
  ADD COLUMN password VARCHAR(255) DEFAULT NULL,
  ADD COLUMN status ENUM('active', 'blocked') DEFAULT 'active',
  ADD COLUMN store_name VARCHAR(100) DEFAULT NULL,
  ADD COLUMN store_verified ENUM('Yes', 'No') DEFAULT 'No',
  ADD COLUMN email_verified ENUM('Yes', 'No') DEFAULT 'Yes',
  ADD COLUMN joined_time VARCHAR(20) DEFAULT '10:00 AM',
  ADD COLUMN rating DECIMAL(2,1) DEFAULT 4.5,
  ADD COLUMN rating_count INT DEFAULT 10,
  ADD COLUMN kyc_aadhaar_verified ENUM('Yes', 'No') DEFAULT 'No',
  ADD COLUMN kyc_pan_verified ENUM('Yes', 'No') DEFAULT 'No',
  ADD COLUMN kyc_bank_verified ENUM('Yes', 'No') DEFAULT 'No',
  ADD UNIQUE KEY unique_email (email);

-- 3. Alter 'listings' table in buyer_seller to add missing columns from user products
ALTER TABLE listings
  DROP COLUMN IF EXISTS brand,
  DROP COLUMN IF EXISTS `condition`,
  DROP COLUMN IF EXISTS used_for,
  DROP COLUMN IF EXISTS offer_badge,
  DROP COLUMN IF EXISTS status,
  DROP COLUMN IF EXISTS meta;

ALTER TABLE listings
  ADD COLUMN brand VARCHAR(100) DEFAULT NULL,
  ADD COLUMN `condition` VARCHAR(50) DEFAULT 'Good Condition',
  ADD COLUMN used_for VARCHAR(50) DEFAULT '',
  ADD COLUMN offer_badge VARCHAR(50) DEFAULT '',
  ADD COLUMN status ENUM('pending', 'active', 'sold', 'inactive', 'rejected') DEFAULT 'pending',
  ADD COLUMN meta JSON DEFAULT NULL;

-- 4. Alter 'listing_images' table in buyer_seller to add missing columns from user product_photos
ALTER TABLE listing_images
  DROP COLUMN IF EXISTS is_primary;

ALTER TABLE listing_images
  ADD COLUMN is_primary TINYINT(1) DEFAULT 0;

-- 4b. Alter 'orders' table in buyer_seller to add missing columns from user backend
ALTER TABLE orders
  DROP COLUMN IF EXISTS order_id,
  DROP COLUMN IF EXISTS product_id,
  DROP COLUMN IF EXISTS products,
  DROP COLUMN IF EXISTS items_count,
  DROP COLUMN IF EXISTS amount,
  DROP COLUMN IF EXISTS payment_status;

ALTER TABLE orders
  ADD COLUMN order_id VARCHAR(50) DEFAULT NULL,
  ADD COLUMN product_id bigint(20) DEFAULT NULL,
  ADD COLUMN products VARCHAR(255) DEFAULT NULL,
  ADD COLUMN items_count INT DEFAULT 1,
  ADD COLUMN amount DECIMAL(12,2) DEFAULT 0.00,
  ADD COLUMN payment_status ENUM('Paid', 'Unpaid', 'Refunded') DEFAULT 'Paid';

-- 5. Create user-specific tables in buyer_seller
DROP TABLE IF EXISTS messages;
DROP TABLE IF EXISTS wishlists;
DROP TABLE IF EXISTS user_payment_methods;
DROP TABLE IF EXISTS user_bank_accounts;
DROP TABLE IF EXISTS user_addresses;
DROP TABLE IF EXISTS subcategories;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS otp_store;
DROP TABLE IF EXISTS schemes;

CREATE TABLE IF NOT EXISTS `categories` (
  `id` int NOT NULL AUTO_INCREMENT,
  `slug` varchar(50) NOT NULL,
  `title` varchar(100) NOT NULL,
  `title_key` varchar(50) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `description_key` varchar(50) DEFAULT NULL,
  `accent` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `slug` (`slug`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `subcategories` (
  `id` int NOT NULL AUTO_INCREMENT,
  `category_id` int NOT NULL,
  `slug` varchar(50) NOT NULL,
  `name` varchar(100) NOT NULL,
  `image` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `slug` (`slug`),
  KEY `category_id` (`category_id`),
  CONSTRAINT `subcategories_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `otp_store` (
  `phone` varchar(20) NOT NULL,
  `otp` varchar(6) NOT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`phone`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `user_addresses` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) NOT NULL,
  `title` varchar(100) NOT NULL,
  `address_line` varchar(255) NOT NULL,
  `is_default` tinyint(1) DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  CONSTRAINT `user_addresses_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `user_bank_accounts` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) NOT NULL,
  `bank_name` varchar(100) NOT NULL,
  `account_details` varchar(255) NOT NULL,
  `is_primary` tinyint(1) DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  CONSTRAINT `user_bank_accounts_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `user_payment_methods` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) NOT NULL,
  `provider` varchar(50) NOT NULL,
  `details` varchar(255) NOT NULL,
  `is_default` tinyint(1) DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  CONSTRAINT `user_payment_methods_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `messages` (
  `id` int NOT NULL AUTO_INCREMENT,
  `product_id` bigint(20) NOT NULL,
  `sender_id` bigint(20) NOT NULL,
  `receiver_id` bigint(20) NOT NULL,
  `message_text` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `product_id` (`product_id`),
  KEY `sender_id` (`sender_id`),
  KEY `receiver_id` (`receiver_id`),
  CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `listings` (`id`) ON DELETE CASCADE,
  CONSTRAINT `messages_ibfk_2` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `messages_ibfk_3` FOREIGN KEY (`receiver_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

DROP TABLE IF EXISTS wishlists;
CREATE TABLE `wishlists` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) NOT NULL,
  `product_id` bigint(20) NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_wishlist` (`user_id`,`product_id`),
  CONSTRAINT `wishlists_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `wishlists_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `listings` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `schemes` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `department` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `link` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `deadline` date NOT NULL,
  `status` enum('Active','Expiring Soon','Expired') COLLATE utf8mb4_unicode_ci DEFAULT 'Active',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. Clean up dummy seeded data in buyer_seller (except Admin User ID 1)
DELETE FROM daily_statistics;
DELETE FROM admin_audit_logs;
DELETE FROM notifications;
DELETE FROM cms_pages;
DELETE FROM banners;
DELETE FROM government_schemes;
DELETE FROM transactions;
DELETE FROM order_items;
DELETE FROM orders;
DELETE FROM listing_reports;
DELETE FROM listing_reviews;
DELETE FROM listing_comments;
DELETE FROM listing_approval_history;
DELETE FROM listing_attributes;
DELETE FROM listing_images;
DELETE FROM listings;
DELETE FROM form_fields;
DELETE FROM forms;
DELETE FROM seller_profiles;
DELETE FROM users WHERE id > 1;

-- 7. Seed categories to match the user app categories (IDs: 5, 20, 30, 40)
INSERT INTO categories (id, slug, title, title_key, description, description_key, accent) VALUES
(5, 'electronics', 'Electronics', 'electronics', 'Mobiles, laptops, appliances', 'electronicsDesc', 'blue'),
(20, 'vehicles', 'Vehicles', 'vehicles', 'Cars, bikes, auto accessories', 'vehiclesDesc', 'green'),
(30, 'home-kitchen', 'Home & Kitchen', 'homeKitchen', 'Sofa, tables, bed, appliances', 'homeKitchenDesc', 'orange'),
(40, 'fashion', 'Fashion', 'fashion', 'Clothing, bags, shoes, watches', 'fashionDesc', 'purple');

-- Seed subcategories to prevent overlaps with parent category IDs
INSERT INTO subcategories (id, category_id, slug, name, image) VALUES
(6, 5, 'mobile', 'Mobile', 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=300'),
(7, 5, 'laptop', 'Laptop', 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=300'),
(25, 5, 'iron', 'Iron', 'https://images.unsplash.com/photo-1583847268964-b28dc8f51f92?w=300'),
(26, 5, 'induction', 'Induction', 'https://images.unsplash.com/photo-1584269600464-37b1b58a9fe7?w=300'),
(27, 5, 'headphones', 'Headphones', 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=300'),
(28, 5, 'speaker', 'Speaker', 'https://images.unsplash.com/photo-1545454675-3531b543be5d?w=300'),
(29, 5, 'camera', 'Camera', 'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=300'),
(9, 20, 'car', 'Car', 'https://images.unsplash.com/photo-1542362567-b07e54358753?w=300'),
(10, 20, 'bike', 'Bike', 'https://images.unsplash.com/photo-1558981806-ec527fa84c39?w=300'),
(11, 20, 'scooter', 'Scooter', 'https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?w=300'),
(12, 20, 'cycle', 'Cycle', 'https://images.unsplash.com/photo-1485965120184-e220f721d03e?w=300'),
(13, 20, 'auto-parts', 'Auto Parts', 'https://images.unsplash.com/photo-1486006920555-c77dce18193b?w=300'),
(14, 30, 'sofa', 'Sofa', 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=300'),
(15, 30, 'bed', 'Bed', 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=300'),
(16, 30, 'table', 'Table', 'https://images.unsplash.com/photo-1533090161767-e6ffed986c88?w=300'),
(17, 30, 'chair', 'Chair', 'https://images.unsplash.com/photo-1567538096630-e0c55bd6374c?w=300'),
(18, 30, 'mixer', 'Mixer', 'https://images.unsplash.com/photo-1578643463396-0997cb5328c1?w=300'),
(19, 30, 'fridge', 'Fridge', 'https://images.unsplash.com/photo-1571175432247-5c86c457ee5b?w=300'),
(200, 40, 'men-wear', 'Men Wear', 'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=300'),
(21, 40, 'women-wear', 'Women Wear', 'https://images.unsplash.com/photo-1509319117193-57bab727e09d?w=300'),
(22, 40, 'shoes', 'Shoes', 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=300'),
(23, 40, 'bags', 'Bags', 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=300'),
(24, 40, 'watches', 'Watches', 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=300');

-- Seed admin_categories (hierarchical list for admin backend)
INSERT INTO admin_categories (id, parent_id, name, slug, is_active) VALUES
(1, NULL, 'Agriculture', 'agriculture', 1),
(2, 1, 'Seeds', 'seeds', 1),
(3, 1, 'Fertilizers', 'fertilizers', 1),
(4, 1, 'Equipment', 'equipment', 1),
(5, NULL, 'Electronics', 'electronics', 1),
(6, 5, 'Mobile', 'mobile', 1),
(7, 5, 'Laptop', 'laptop', 1),
(8, 5, 'Accessories', 'accessories', 1),
(20, NULL, 'Vehicles', 'vehicles', 1),
(30, NULL, 'Home & Kitchen', 'home-kitchen', 1),
(40, NULL, 'Fashion', 'fashion', 1),
(9, 20, 'Car', 'car', 1),
(10, 20, 'Bike', 'bike', 1),
(11, 20, 'Scooter', 'scooter', 1),
(12, 20, 'Cycle', 'cycle', 1),
(13, 20, 'Auto Parts', 'auto-parts', 1),
(14, 30, 'Sofa', 'sofa', 1),
(15, 30, 'Bed', 'bed', 1),
(16, 30, 'Table', 'table', 1),
(17, 30, 'Chair', 'chair', 1),
(18, 30, 'Mixer', 'mixer', 1),
(19, 30, 'Fridge', 'fridge', 1),
(200, 40, 'Men Wear', 'men-wear', 1),
(21, 40, 'Women Wear', 'women-wear', 1),
(22, 40, 'Shoes', 'shoes', 1),
(23, 40, 'Bags', 'bags', 1),
(24, 40, 'Watches', 'watches', 1),
(25, 5, 'Iron', 'iron', 1),
(26, 5, 'Induction', 'induction', 1),
(27, 5, 'Headphones', 'headphones', 1),
(28, 5, 'Speaker', 'speaker', 1),
(29, 5, 'Camera', 'camera', 1);

-- 8. Migrate user records from newschema to buyer_seller
INSERT INTO users (id, uuid, full_name, phone, password_hash, role, account_status, address, created_at, updated_at,
                   name, email, password, status, store_name, store_verified, email_verified, joined_time, rating, rating_count,
                   kyc_aadhaar_verified, kyc_pan_verified, kyc_bank_verified)
SELECT 
  id, UUID(), name, phone, password, role, IF(status = 'active', 'active', 'blocked'), address, created_at, updated_at,
  name, email, password, status, store_name, store_verified, email_verified, joined_time, rating, rating_count,
  kyc_aadhaar_verified, kyc_pan_verified, kyc_bank_verified
FROM newschema.users;

-- Populate seller_profiles for users who have stores
INSERT INTO seller_profiles (user_id, business_name, gst_number, is_verified)
SELECT 
  id, store_name, NULL, IF(store_verified = 'Yes', 1, 0)
FROM newschema.users
WHERE store_name IS NOT NULL;

-- Populate user sub-profiles
INSERT INTO user_addresses (id, user_id, title, address_line, is_default, created_at)
SELECT id, user_id, title, address_line, is_default, created_at FROM newschema.user_addresses;

INSERT INTO user_bank_accounts (id, user_id, bank_name, account_details, is_primary, created_at)
SELECT id, user_id, bank_name, account_details, is_primary, created_at FROM newschema.user_bank_accounts;

INSERT INTO user_payment_methods (id, user_id, provider, details, is_default, created_at)
SELECT id, user_id, provider, details, is_default, created_at FROM newschema.user_payment_methods;

-- Migrate products into listings, translating category/subcategory IDs
INSERT INTO listings (id, uuid, seller_id, category_id, subcategory_id, title, slug, description, price, quantity, 
                      listing_status, views_count, likes_count, is_featured, location, warranty, created_at, updated_at,
                      brand, `condition`, used_for, offer_badge, status)
SELECT 
  id, 
  UUID(), 
  seller_id, 
  CASE 
    WHEN subcategory_id IN (1, 2, 3, 4, 5, 6, 7) THEN 5
    WHEN subcategory_id IN (8, 9, 10, 11, 12) THEN 20
    WHEN subcategory_id IN (13, 14, 15, 16, 17, 18) THEN 30
    WHEN subcategory_id IN (19, 20, 21, 22, 23) THEN 40
  END,
  CASE subcategory_id
    WHEN 1 THEN 6
    WHEN 2 THEN 7
    WHEN 3 THEN 25
    WHEN 4 THEN 26
    WHEN 5 THEN 27
    WHEN 6 THEN 28
    WHEN 7 THEN 29
    WHEN 8 THEN 9
    WHEN 9 THEN 10
    WHEN 10 THEN 11
    WHEN 11 THEN 12
    WHEN 12 THEN 13
    WHEN 13 THEN 14
    WHEN 14 THEN 15
    WHEN 15 THEN 16
    WHEN 16 THEN 17
    WHEN 17 THEN 18
    WHEN 18 THEN 19
    WHEN 19 THEN 200
    WHEN 20 THEN 21
    WHEN 21 THEN 22
    WHEN 22 THEN 23
    WHEN 23 THEN 24
  END,
  title,
  CONCAT(LOWER(REPLACE(title, ' ', '-')), '-', LOWER(SUBSTRING(MD5(RAND()), 1, 5))),
  description,
  price,
  1,
  CASE status
    WHEN 'active' THEN 'approved'
    WHEN 'inactive' THEN 'draft'
    ELSE status
  END,
  0, 0, is_featured, location, warranty, created_at, updated_at,
  brand, `condition`, used_for, offer_badge, status
FROM newschema.products;

-- Migrate product photos into listing_images
INSERT INTO listing_images (id, listing_id, image_url, is_primary, is_thumbnail, created_at)
SELECT id, product_id, image_url, is_primary, is_primary, created_at FROM newschema.product_photos;

-- Migrate orders
INSERT INTO orders (id, order_id, order_number, buyer_id, seller_id, product_id, products, items_count, amount, total_amount, payment_status, order_status, created_at)
SELECT 
  id, order_id, order_id, buyer_id, seller_id, product_id, products, items_count, amount, amount, payment_status, 
  order_status, created_at 
FROM newschema.orders;

-- Populate order items and transactions for admin analytics
INSERT INTO order_items (order_id, listing_id, quantity, price)
SELECT id, product_id, items_count, amount FROM newschema.orders;

INSERT INTO transactions (order_id, transaction_id, payment_status)
SELECT id, CONCAT('TXN-', SUBSTRING(order_id, 5)), IF(payment_status = 'Paid', 'success', 'pending') FROM newschema.orders;

-- Migrate wishlists
INSERT INTO wishlists (id, user_id, product_id, created_at)
SELECT id, user_id, product_id, created_at FROM newschema.wishlists;

-- Migrate messages
INSERT INTO messages (id, product_id, sender_id, receiver_id, message_text, created_at)
SELECT id, product_id, sender_id, receiver_id, message_text, created_at FROM newschema.messages;

-- Migrate schemes
INSERT INTO schemes (id, name, department, category, description, link, deadline, status, created_at)
SELECT id, name, department, category, description, link, deadline, status, created_at FROM newschema.schemes;

-- Seed default government schemes for admin
INSERT INTO government_schemes (id, category_id, title, description, scheme_type, start_date, end_date) VALUES
(1, 1, 'PM Kisan Samman Nidhi Yojana', 'Direct financial assistance of Rs. 6000/- per year in three equal installments to small and marginal farmer families.', 'current', '2026-01-01', '2026-12-31'),
(2, 1, 'Subsidized Solar Pump Scheme', 'Providing up to 90% subsidy for solar water pumps to help farmers transition from diesel to green energy.', 'upcoming', '2026-07-01', '2026-10-31');

-- 9. Setup bi-directional Triggers for automated synchronization

-- Trigger: users BEFORE INSERT
DELIMITER $$
CREATE TRIGGER trg_users_before_insert
BEFORE INSERT ON users
FOR EACH ROW
BEGIN
  SET NEW.uuid = IFNULL(NEW.uuid, UUID());
  SET NEW.full_name = IFNULL(NEW.full_name, NEW.name);
  SET NEW.name = IFNULL(NEW.name, NEW.full_name);
  SET NEW.password_hash = IFNULL(NEW.password_hash, NEW.password);
  SET NEW.password = IFNULL(NEW.password, NEW.password_hash);
  
  IF NEW.status IS NOT NULL THEN
    SET NEW.account_status = IF(NEW.status = 'active', 'active', 'blocked');
  ELSE
    SET NEW.status = IF(NEW.account_status = 'active', 'active', 'blocked');
  END IF;
END$$
DELIMITER ;

-- Trigger: users BEFORE UPDATE
DELIMITER $$
CREATE TRIGGER trg_users_before_update
BEFORE UPDATE ON users
FOR EACH ROW
BEGIN
  IF NEW.full_name != OLD.full_name OR (NEW.full_name IS NOT NULL AND OLD.full_name IS NULL) THEN
    SET NEW.name = NEW.full_name;
  ELSEIF NEW.name != OLD.name OR (NEW.name IS NOT NULL AND OLD.name IS NULL) THEN
    SET NEW.full_name = NEW.name;
  END IF;

  IF NEW.password_hash != OLD.password_hash OR (NEW.password_hash IS NOT NULL AND OLD.password_hash IS NULL) THEN
    SET NEW.password = NEW.password_hash;
  ELSEIF NEW.password != OLD.password OR (NEW.password IS NOT NULL AND OLD.password IS NULL) THEN
    SET NEW.password_hash = NEW.password;
  END IF;

  IF NEW.status != OLD.status OR (NEW.status IS NOT NULL AND OLD.status IS NULL) THEN
    SET NEW.account_status = IF(NEW.status = 'active', 'active', 'blocked');
  ELSEIF NEW.account_status != OLD.account_status OR (NEW.account_status IS NOT NULL AND OLD.account_status IS NULL) THEN
    SET NEW.status = IF(NEW.account_status = 'active', 'active', 'blocked');
  END IF;
END$$
DELIMITER ;

-- Trigger: listings BEFORE INSERT
DELIMITER $$
CREATE TRIGGER trg_listings_before_insert
BEFORE INSERT ON listings
FOR EACH ROW
BEGIN
  SET NEW.uuid = IFNULL(NEW.uuid, UUID());
  SET NEW.slug = IFNULL(NEW.slug, CONCAT(LOWER(REPLACE(NEW.title, ' ', '-')), '-', LOWER(SUBSTRING(MD5(RAND()), 1, 5))));
  
  IF NEW.category_id IS NULL AND NEW.subcategory_id IS NOT NULL THEN
    SELECT category_id INTO @cat_id FROM subcategories WHERE id = NEW.subcategory_id LIMIT 1;
    SET NEW.category_id = @cat_id;
  END IF;

  IF NEW.status IS NOT NULL THEN
    CASE NEW.status
      WHEN 'active' THEN SET NEW.listing_status = 'approved';
      WHEN 'inactive' THEN SET NEW.listing_status = 'draft';
      ELSE SET NEW.listing_status = NEW.status;
    END CASE;
  ELSE
    CASE NEW.listing_status
      WHEN 'approved' THEN SET NEW.status = 'active';
      WHEN 'draft' THEN SET NEW.status = 'inactive';
      WHEN 'archived' THEN SET NEW.status = 'inactive';
      ELSE SET NEW.status = NEW.listing_status;
    END CASE;
  END IF;
END$$
DELIMITER ;

-- Trigger: listings BEFORE UPDATE
DELIMITER $$
CREATE TRIGGER trg_listings_before_update
BEFORE UPDATE ON listings
FOR EACH ROW
BEGIN
  IF NEW.category_id IS NULL AND NEW.subcategory_id IS NOT NULL THEN
    SELECT category_id INTO @cat_id FROM subcategories WHERE id = NEW.subcategory_id LIMIT 1;
    SET NEW.category_id = @cat_id;
  END IF;

  IF NEW.status != OLD.status OR (NEW.status IS NOT NULL AND OLD.status IS NULL) THEN
    CASE NEW.status
      WHEN 'active' THEN SET NEW.listing_status = 'approved';
      WHEN 'inactive' THEN SET NEW.listing_status = 'draft';
      ELSE SET NEW.listing_status = NEW.status;
    END CASE;
  ELSEIF NEW.listing_status != OLD.listing_status OR (NEW.listing_status IS NOT NULL AND OLD.listing_status IS NULL) THEN
    CASE NEW.listing_status
      WHEN 'approved' THEN SET NEW.status = 'active';
      WHEN 'draft' THEN SET NEW.status = 'inactive';
      WHEN 'archived' THEN SET NEW.status = 'inactive';
      ELSE SET NEW.status = NEW.listing_status;
    END CASE;
  END IF;
END$$
DELIMITER ;

-- Trigger: orders BEFORE INSERT
DELIMITER $$
CREATE TRIGGER trg_orders_before_insert
BEFORE INSERT ON orders
FOR EACH ROW
BEGIN
  SET NEW.order_number = IFNULL(NEW.order_number, NEW.order_id);
  SET NEW.order_id = IFNULL(NEW.order_id, NEW.order_number);
  SET NEW.total_amount = IFNULL(NEW.total_amount, NEW.amount);
  SET NEW.amount = IFNULL(NEW.amount, NEW.total_amount);

  IF NEW.order_status IS NOT NULL THEN
    -- Match user app Title Case to admin lowercase
    IF LOWER(NEW.order_status) = 'pending' THEN SET NEW.order_status = 'Pending'; END IF;
    IF LOWER(NEW.order_status) = 'processing' THEN SET NEW.order_status = 'Processing'; END IF;
    IF LOWER(NEW.order_status) = 'shipped' THEN SET NEW.order_status = 'Shipped'; END IF;
    IF LOWER(NEW.order_status) = 'delivered' THEN SET NEW.order_status = 'Delivered'; END IF;
    IF LOWER(NEW.order_status) = 'cancelled' THEN SET NEW.order_status = 'Cancelled'; END IF;
  END IF;
END$$
DELIMITER ;

-- Trigger: orders BEFORE UPDATE
DELIMITER $$
CREATE TRIGGER trg_orders_before_update
BEFORE UPDATE ON orders
FOR EACH ROW
BEGIN
  IF NEW.order_status != OLD.order_status OR (NEW.order_status IS NOT NULL AND OLD.order_status IS NULL) THEN
    IF LOWER(NEW.order_status) = 'pending' THEN SET NEW.order_status = 'Pending'; END IF;
    IF LOWER(NEW.order_status) = 'processing' THEN SET NEW.order_status = 'Processing'; END IF;
    IF LOWER(NEW.order_status) = 'shipped' THEN SET NEW.order_status = 'Shipped'; END IF;
    IF LOWER(NEW.order_status) = 'delivered' THEN SET NEW.order_status = 'Delivered'; END IF;
    IF LOWER(NEW.order_status) = 'cancelled' THEN SET NEW.order_status = 'Cancelled'; END IF;
  END IF;
END$$
DELIMITER ;

-- 10. Create Views for seamless user app schema queries
CREATE OR REPLACE VIEW products AS
SELECT 
  id,
  seller_id,
  subcategory_id,
  title,
  brand,
  description,
  price,
  location,
  status,
  created_at,
  updated_at,
  `condition`,
  warranty,
  used_for,
  offer_badge,
  is_featured,
  meta
FROM listings;

CREATE OR REPLACE VIEW product_photos AS
SELECT 
  id,
  listing_id AS product_id,
  image_url,
  is_primary,
  created_at
FROM listing_images;

SET FOREIGN_KEY_CHECKS = 1;
-- =============================================================================
