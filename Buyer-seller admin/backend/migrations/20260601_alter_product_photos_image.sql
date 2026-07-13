-- Migration: Make product_photos.image_url a LONGTEXT to allow large data URIs
ALTER TABLE product_photos MODIFY COLUMN image_url LONGTEXT NOT NULL;
-- Recommended: run this against your DB: mysql -u USER -p buysell < 20260601_alter_product_photos_image.sql
