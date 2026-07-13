const fs = require('fs/promises');
const path = require('path');
const sharp = require('sharp');
require('dotenv').config();

const mysql = require('mysql2/promise');

const THUMBNAIL_WIDTH = 240;
const THUMBNAIL_HEIGHT = 180;
const THUMBNAIL_QUALITY = 56;

const pool = mysql.createPool({
  host: process.env.DB_HOST || '127.0.0.1',
  port: parseInt(process.env.DB_PORT || '3306', 10),
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'buyer_seller',
  waitForConnections: true,
  connectionLimit: 2,
  queueLimit: 0,
});

const isLocalUpload = (image = '') =>
  image.startsWith('/uploads/categories/') && !image.includes('/thumbs/');

const toFilePath = (uploadPath) =>
  path.join(process.cwd(), uploadPath.replace(/^\/+/, '').split('/').join(path.sep));

const toUploadUrl = (filePath) => {
  const relativePath = path.relative(process.cwd(), filePath).split(path.sep).join('/');
  return `/${relativePath}`;
};

async function createThumbnail(imageUrl) {
  const originalPath = toFilePath(imageUrl);
  await fs.access(originalPath);

  const thumbnailDir = path.join(process.cwd(), 'uploads', 'categories', 'thumbs');
  await fs.mkdir(thumbnailDir, { recursive: true });

  const parsedName = path.parse(originalPath);
  const thumbnailPath = path.join(thumbnailDir, `${parsedName.name}-thumb.webp`);

  await sharp(originalPath)
    .rotate()
    .resize(THUMBNAIL_WIDTH, THUMBNAIL_HEIGHT, {
      fit: 'cover',
      position: 'centre',
    })
    .webp({ quality: THUMBNAIL_QUALITY })
    .toFile(thumbnailPath);

  return toUploadUrl(thumbnailPath);
}

async function main() {
  const [rows] = await pool.query(
    "SELECT id, image FROM subcategories WHERE image IS NOT NULL AND image != ''"
  );

  let updated = 0;
  let skipped = 0;

  for (const row of rows) {
    if (!isLocalUpload(row.image)) {
      skipped += 1;
      continue;
    }

    try {
      const thumbnailUrl = await createThumbnail(row.image);
      await pool.query('UPDATE subcategories SET image = ? WHERE id = ?', [
        thumbnailUrl,
        row.id,
      ]);
      updated += 1;
    } catch (error) {
      skipped += 1;
      console.warn(`Skipped subcategory ${row.id}: ${error.message}`);
    }
  }

  console.log(`Compressed subcategory images. Updated: ${updated}, skipped: ${skipped}`);
}

main()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await pool.end();
  });
