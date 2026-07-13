-- Store original images and generated thumbnails separately.
-- Existing image_url/image columns continue to hold the original image path.

ALTER TABLE listing_images
  ADD COLUMN IF NOT EXISTS thumbnail_url TEXT NULL AFTER image_url;

ALTER TABLE product_photos
  ADD COLUMN IF NOT EXISTS thumbnail_url TEXT NULL AFTER image_url;

ALTER TABLE subcategories
  ADD COLUMN IF NOT EXISTS image_thumbnail TEXT NULL AFTER image;

UPDATE listing_images
SET thumbnail_url = image_url
WHERE thumbnail_url IS NULL OR thumbnail_url = '';

UPDATE product_photos
SET thumbnail_url = image_url
WHERE thumbnail_url IS NULL OR thumbnail_url = '';

UPDATE subcategories
SET image_thumbnail = image
WHERE image_thumbnail IS NULL OR image_thumbnail = '';
