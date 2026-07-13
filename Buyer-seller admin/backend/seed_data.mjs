import mysql from 'mysql2/promise';
import dotenv from 'dotenv';

dotenv.config();

const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || 'dev008',
  database: process.env.DB_NAME || 'buysell',
  port: Number(process.env.DB_PORT) || 3306,
});

console.log('🌱 Starting database seeding script...');

async function seed() {
  const conn = await pool.getConnection();
  try {
    // ─── 1. Clean Up Old Test Data (Keep admins) ───
    console.log('🧹 Cleaning old test data...');
    await conn.query('SET FOREIGN_KEY_CHECKS = 0');
    await conn.query('TRUNCATE TABLE messages');
    await conn.query('TRUNCATE TABLE wishlists');
    await conn.query('TRUNCATE TABLE user_payment_methods');
    await conn.query('TRUNCATE TABLE user_bank_accounts');
    await conn.query('TRUNCATE TABLE user_addresses');
    await conn.query('TRUNCATE TABLE product_photos');
    await conn.query('TRUNCATE TABLE products');
    await conn.query('TRUNCATE TABLE orders');
    await conn.query('TRUNCATE TABLE schemes');
    await conn.query('TRUNCATE TABLE categories');
    await conn.query('TRUNCATE TABLE subcategories');
    await conn.query("DELETE FROM users WHERE role = 'user'");
    await conn.query('SET FOREIGN_KEY_CHECKS = 1');
    console.log('✅ Clean up completed.');

    // ─── 2. Ensure Categories & Subcategories exist ───
    console.log('📦 Seeding categories & subcategories...');
    // Seed Categories
    await conn.query(`
      INSERT INTO categories (id, slug, title, title_key, description, description_key, accent) VALUES
      (1, 'electronics', 'Electronics', 'electronics', 'Mobiles, laptops, appliances', 'electronicsDesc', 'blue'),
      (2, 'vehicles', 'Vehicles', 'vehicles', 'Cars, bikes, auto accessories', 'vehiclesDesc', 'green'),
      (3, 'home-kitchen', 'Home & Kitchen', 'homeKitchen', 'Sofa, tables, bed, appliances', 'homeKitchenDesc', 'orange'),
      (4, 'fashion', 'Fashion', 'fashion', 'Clothing, bags, shoes, watches', 'fashionDesc', 'purple')
    `);

    // Seed Subcategories
    await conn.query(`
      INSERT INTO subcategories (id, category_id, slug, name, image) VALUES
      (1, 1, 'mobile', 'Mobile', 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=300'),
      (2, 1, 'laptop', 'Laptop', 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=300'),
      (3, 1, 'iron', 'Iron', 'https://images.unsplash.com/photo-1583847268964-b28dc8f51f92?w=300'),
      (4, 1, 'induction', 'Induction', 'https://images.unsplash.com/photo-1584269600464-37b1b58a9fe7?w=300'),
      (5, 1, 'headphones', 'Headphones', 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=300'),
      (6, 1, 'speaker', 'Speaker', 'https://images.unsplash.com/photo-1545454675-3531b543be5d?w=300'),
      (7, 1, 'camera', 'Camera', 'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=300'),
      (8, 2, 'car', 'Car', 'https://images.unsplash.com/photo-1542362567-b07e54358753?w=300'),
      (9, 2, 'bike', 'Bike', 'https://images.unsplash.com/photo-1558981806-ec527fa84c39?w=300'),
      (10, 2, 'scooter', 'Scooter', 'https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?w=300'),
      (11, 2, 'cycle', 'Cycle', 'https://images.unsplash.com/photo-1485965120184-e220f721d03e?w=300'),
      (12, 2, 'auto-parts', 'Auto Parts', 'https://images.unsplash.com/photo-1486006920555-c77dce18193b?w=300'),
      (13, 3, 'sofa', 'Sofa', 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=300'),
      (14, 3, 'bed', 'Bed', 'https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=300'),
      (15, 3, 'table', 'Table', 'https://images.unsplash.com/photo-1533090161767-e6ffed986c88?w=300'),
      (16, 3, 'chair', 'Chair', 'https://images.unsplash.com/photo-1567538096630-e0c55bd6374c?w=300'),
      (17, 3, 'mixer', 'Mixer', 'https://images.unsplash.com/photo-1578643463396-0997cb5328c1?w=300'),
      (18, 3, 'fridge', 'Fridge', 'https://images.unsplash.com/photo-1571175432247-5c86c457ee5b?w=300'),
      (19, 4, 'men-wear', 'Men Wear', 'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=300'),
      (20, 4, 'women-wear', 'Women Wear', 'https://images.unsplash.com/photo-1509319117193-57bab727e09d?w=300'),
      (21, 4, 'shoes', 'Shoes', 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=300'),
      (22, 4, 'bags', 'Bags', 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=300'),
      (23, 4, 'watches', 'Watches', 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=300')
    `);
    console.log('✅ Categories and Subcategories mapped.');

    // ─── 3. Seed Users ───
    console.log('👥 Seeding realistic user profiles...');
    const users = [
      ['Ravi Sharma', 'ravi@gmail.com', '9876543210', 'active', 'Ravi Electronics', 'Yes', 'Yes', '10:15 AM', 'Sector 18, Noida', 4.8, 42, 'Yes', 'Yes', 'Yes'],
      ['Anita Patel', 'anita@gmail.com', '9812345678', 'active', 'Patel Furnitures', 'Yes', 'Yes', '11:00 AM', 'Ghatkopar West, Mumbai', 4.6, 28, 'Yes', 'No', 'Yes'],
      ['Vikram Singh', 'vikram@gmail.com', '9988776655', 'active', 'Vikram Auto Dealers', 'No', 'Yes', '09:30 AM', 'Mansarovar, Jaipur', 4.3, 15, 'No', 'No', 'No'],
      ['Priya Verma', 'priya@gmail.com', '9765432109', 'active', 'Priya Boutique', 'Yes', 'Yes', '02:45 PM', 'Indiranagar, Bengaluru', 4.9, 56, 'Yes', 'Yes', 'No'],
      ['Deepak Kumar', 'deepak@gmail.com', '9554433221', 'blocked', 'Deepak Retail', 'No', 'No', '12:00 PM', 'Karol Bagh, Delhi', 3.8, 9, 'No', 'No', 'No']
    ];

    const userIds = [];
    for (const u of users) {
      const [res] = await conn.query(
        `INSERT INTO users (name, email, password, phone, role, status, store_name, store_verified, email_verified, joined_time, address, rating, rating_count, kyc_aadhaar_verified, kyc_pan_verified, kyc_bank_verified)
         VALUES (?, ?, '$2a$10$AbT5tqcXwLCUfdW3ZGh/pu3jtbRPLL5BKmGW7bCgiFLnS9SdBT0GK', ?, 'user', ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [u[0], u[1], u[2], u[3], u[4], u[5], u[6], u[7], u[8], u[9], u[10], u[11], u[12], u[13]]
      );
      userIds.push(res.insertId);
    }
    console.log(`✅ Seeded ${userIds.length} users successfully.`);

    // ─── 4. Seed User Component Profiles (Addresses, Bank Accounts, Payments) ───
    console.log('🏡 Seeding user sub-profiles...');
    for (const userId of userIds) {
      // Seed Addresses
      await conn.query('INSERT INTO user_addresses (user_id, title, address_line, is_default) VALUES (?, ?, ?, 1)', [userId, 'Home Address', 'Flat 405, Block B, Royal Residency, India']);
      await conn.query('INSERT INTO user_addresses (user_id, title, address_line, is_default) VALUES (?, ?, ?, 0)', [userId, 'Office Address', 'Corporate Tower, Level 8, Cyber City, India']);

      // Seed Bank Details
      await conn.query('INSERT INTO user_bank_accounts (user_id, bank_name, account_details, is_primary) VALUES (?, ?, ?, 1)', [userId, 'State Bank of India', 'A/C: *******8920 (IFSC: SBIN000420)']);

      // Seed Payment Methods
      await conn.query('INSERT INTO user_payment_methods (user_id, provider, details, is_default) VALUES (?, ?, ?, 1)', [userId, 'UPI ID', 'user@ybl', 1]);
    }
    console.log('✅ Addresses, Bank Accounts, and Payments seeded.');

    // ─── 5. Seed Products & Photos ───
    console.log('🛍️ Seeding marketplace listings...');
    const listings = [
      { sellerId: userIds[0], subcategoryId: 1, title: 'iPhone 14 Pro - 256GB - Space Black', brand: 'Apple', desc: 'Mint condition iPhone 14 Pro, space black, 100% battery health, screen protector since day one. Comes with original invoice and box.', price: 68999, location: 'Sector 18, Noida', status: 'active', condition: 'Like New', warranty: 'With Warranty', usedFor: '8 months', featured: 1, photo: 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=700' },
      { sellerId: userIds[0], subcategoryId: 1, title: 'Samsung Galaxy S23 Ultra (Phantom Black)', brand: 'Samsung', desc: 'Amazing flagship device with 100x Zoom capability. Selling because I got a work phone. Perfect shape.', price: 74999, location: 'Sector 62, Noida', status: 'active', condition: 'Like New', warranty: 'No Warranty', usedFor: '1 year', featured: 0, photo: 'https://images.unsplash.com/photo-1610945265064-0e34e5519bbf?w=700' },
      { sellerId: userIds[1], subcategoryId: 2, title: 'MacBook Air M2 - 8GB/512GB (Midnight)', brand: 'Apple', desc: 'Extremely lightweight and fast. Midnight color. Barely used (battery cycle count: 24). Includes original 35W charger.', price: 82500, location: 'Ghatkopar West, Mumbai', status: 'active', condition: 'Like New', warranty: 'With Warranty', usedFor: '6 months', featured: 1, photo: 'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=700' },
      { sellerId: userIds[1], subcategoryId: 13, title: 'Premium L-Shaped Leatherette Sofa Set', brand: 'Furniture World', desc: 'Elegant gray L-shaped sofa set. Fits perfectly in any medium/large living room. Selling due to relocation.', price: 18500, location: 'Bandra West, Mumbai', status: 'active', condition: 'Good', warranty: 'No Warranty', usedFor: '2 years', featured: 0, photo: 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=700' },
      { sellerId: userIds[2], subcategoryId: 8, title: 'Honda City i-VTEC V - 2021 model', brand: 'Honda', desc: 'First owner Honda City in excellent running condition. Fully serviced at authorized dealers only. Zero insurance claims.', price: 895000, location: 'Mansarovar, Jaipur', status: 'pending', condition: 'Good', warranty: 'No Warranty', usedFor: '3 years', featured: 0, photo: 'https://images.unsplash.com/photo-1542362567-b07e54358753?w=700' },
      { sellerId: userIds[3], subcategoryId: 23, title: 'Fossil Gen 6 Smartwatch (Black)', brand: 'Fossil', desc: 'Fully functional Gen 6 smartwatch with heart rate monitoring, SPO2 tracking, and calling features. Glass has zero scratches.', price: 9999, location: 'Indiranagar, Bengaluru', status: 'active', condition: 'Good', warranty: 'With Warranty', usedFor: '10 months', featured: 0, photo: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=700' },
      { sellerId: userIds[3], subcategoryId: 19, title: 'Designer Men Blazer - Slim Fit - Navy Blue', brand: 'Zara', desc: 'Zara Slim Fit Navy Blazer. Worn exactly once for a wedding. Fits chest size 40. Mint condition.', price: 3499, location: 'Koramangala, Bengaluru', status: 'active', condition: 'Like New', warranty: 'No Warranty', usedFor: '1 month', featured: 0, photo: 'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=700' }
    ];

    const productIds = [];
    for (const p of listings) {
      const [res] = await conn.query(
        `INSERT INTO products (\`seller_id\`, \`subcategory_id\`, \`title\`, \`brand\`, \`description\`, \`price\`, \`location\`, \`status\`, \`condition\`, \`warranty\`, \`used_for\`, \`is_featured\`)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [p.sellerId, p.subcategoryId, p.title, p.brand, p.desc, p.price, p.location, p.status, p.condition, p.warranty, p.usedFor, p.featured]
      );
      productIds.push(res.insertId);

      // Seed photo in product_photos table
      await conn.query(
        'INSERT INTO product_photos (product_id, image_url, is_primary) VALUES (?, ?, 1)',
        [res.insertId, p.photo]
      );
    }
    console.log(`✅ Seeded ${productIds.length} listings with active/pending statuses and photos.`);

    // ─── 6. Seed Orders (Purchase and Sales History) ───
    console.log('💳 Seeding transactional orders...');
    const ordersList = [
      { orderId: 'ORD-9871A', buyerId: userIds[1], sellerId: userIds[0], productId: productIds[0], title: listings[0].title, amount: listings[0].price, payStatus: 'Paid', ordStatus: 'Delivered' },
      { orderId: 'ORD-5432B', buyerId: userIds[3], sellerId: userIds[0], productId: productIds[1], title: listings[1].title, amount: listings[1].price, payStatus: 'Paid', ordStatus: 'Processing' },
      { orderId: 'ORD-1234C', buyerId: userIds[0], sellerId: userIds[1], productId: productIds[2], title: listings[2].title, amount: listings[2].price, payStatus: 'Unpaid', ordStatus: 'Pending' }
    ];

    for (const o of ordersList) {
      await conn.query(
        `INSERT INTO orders (order_id, buyer_id, seller_id, product_id, products, items_count, amount, payment_status, order_status)
         VALUES (?, ?, ?, ?, ?, 1, ?, ?, ?)`,
        [o.orderId, o.buyerId, o.sellerId, o.productId, o.title, o.amount, o.payStatus, o.ordStatus]
      );
    }
    console.log('✅ Orders history database seeding completed.');

    // ─── 7. Seed Government Schemes ───
    console.log('🏛️ Seeding rich government schemes list...');
    const governmentSchemes = [
      ['PM Kisan Samman Nidhi', 'Ministry of Agriculture', 'Agriculture', 'Financial benefit of ₹6,000 per year in three equal installments to all landholding farmer families.', 'https://pmkisan.gov.in', '2026-12-31', 'Active'],
      ['Digital India Startup Hub', 'Ministry of Electronics & IT', 'Technology', 'Incubation support, technical mentoring, and prototyping grants up to ₹25 Lakhs for technology startups.', 'https://www.startupindia.gov.in', '2026-06-30', 'Expiring Soon'],
      ['MSME Business Growth Loan', 'Ministry of MSME', 'Business', 'Collateral-free credit support up to ₹2 Crores with subsidized interest rates for manufacturing & service sectors.', 'https://www.udyamregistration.gov.in', '2026-09-15', 'Active'],
      ['National Apprenticeship Promotion', 'Ministry of Skill Development', 'Startups', 'Financial sharing of stipend up to ₹1,500 per month for apprentice training across Indian industries.', 'https://www.apprenticeshipindia.gov.in', '2026-03-01', 'Expired'],
      ['Pradhan Mantri Mudra Yojana', 'Ministry of Finance', 'Finance', 'Provides loans up to ₹10 Lakhs to non-corporate, non-farm small/micro enterprises without collateral.', 'https://www.mudra.org.in', '2026-11-20', 'Active']
    ];

    for (const s of governmentSchemes) {
      await conn.query(
        `INSERT INTO schemes (name, department, category, description, link, deadline, status)
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [s[0], s[1], s[2], s[3], s[4], s[5], s[6]]
      );
    }
    console.log('✅ Government schemes seeded.');

    // ─── 8. Seed Wishlists ───
    console.log('💖 Seeding wishlist entries...');
    await conn.query('INSERT INTO wishlists (user_id, product_id) VALUES (?, ?)', [userIds[0], productIds[2]]);
    await conn.query('INSERT INTO wishlists (user_id, product_id) VALUES (?, ?)', [userIds[1], productIds[0]]);
    console.log('✅ Wishlists linked.');

    console.log('\n🌟 Seeding Completed successfully! Every marketplace feature is now fully populated.');
  } catch (error) {
    console.error('❌ Seeding Failed:', error);
  } finally {
    conn.release();
    await pool.end();
  }
}

seed();
