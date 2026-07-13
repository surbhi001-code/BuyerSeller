-- MySQL dump 10.13  Distrib 8.0.19, for Win64 (x86_64)
--
-- Host: localhost    Database: buysell
-- ------------------------------------------------------
-- Server version	8.4.8

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `admins`
--

DROP TABLE IF EXISTS `admins`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `admins` (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `notifications_email` tinyint(1) DEFAULT '1',
  `notifications_push` tinyint(1) DEFAULT '1',
  `notifications_reports` tinyint(1) DEFAULT '0',
  `two_fa` tinyint(1) DEFAULT '1',
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admins`
--

LOCK TABLES `admins` WRITE;
/*!40000 ALTER TABLE `admins` DISABLE KEYS */;
INSERT INTO `admins` VALUES (1,'admin','admin@buysell.com','BuySell Admin',1,1,1,1,'$2a$10$lcSsRMqt6Nbu10iw5qkQEeK4w0nEg.C2t4mrEsSajDa0rfkjAluCG','2026-05-29 21:33:14');
/*!40000 ALTER TABLE `admins` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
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
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categories`
--

LOCK TABLES `categories` WRITE;
/*!40000 ALTER TABLE `categories` DISABLE KEYS */;
INSERT INTO `categories` VALUES (1,'electronics','Electronics','electronics','Mobiles, laptops, appliances','electronicsDesc','blue','2026-05-30 17:42:02'),(2,'vehicles','Vehicles','vehicles','Cars, bikes, auto accessories','vehiclesDesc','green','2026-05-30 17:42:02'),(3,'home-kitchen','Home & Kitchen','homeKitchen','Sofa, tables, bed, appliances','homeKitchenDesc','orange','2026-05-30 17:42:02'),(4,'fashion','Fashion','fashion','Clothing, bags, shoes, watches','fashionDesc','purple','2026-05-30 17:42:02');
/*!40000 ALTER TABLE `categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `messages`
--

DROP TABLE IF EXISTS `messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `messages` (
  `id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `sender_id` int NOT NULL,
  `receiver_id` int NOT NULL,
  `message_text` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `product_id` (`product_id`),
  KEY `sender_id` (`sender_id`),
  KEY `receiver_id` (`receiver_id`),
  CONSTRAINT `messages_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  CONSTRAINT `messages_ibfk_2` FOREIGN KEY (`sender_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `messages_ibfk_3` FOREIGN KEY (`receiver_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `messages`
--

LOCK TABLES `messages` WRITE;
/*!40000 ALTER TABLE `messages` DISABLE KEYS */;
/*!40000 ALTER TABLE `messages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_id` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `buyer_id` int NOT NULL,
  `seller_id` int DEFAULT NULL,
  `product_id` int DEFAULT NULL,
  `products` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `items_count` int DEFAULT '1',
  `amount` decimal(12,2) NOT NULL,
  `payment_status` enum('Paid','Unpaid','Refunded') COLLATE utf8mb4_unicode_ci DEFAULT 'Paid',
  `order_status` enum('Delivered','Processing','Shipped','Pending','Cancelled') COLLATE utf8mb4_unicode_ci DEFAULT 'Processing',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_id` (`order_id`),
  KEY `buyer_id` (`buyer_id`),
  CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`buyer_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
INSERT INTO `orders` VALUES (1,'ORD-9871A',29,28,1,'iPhone 14 Pro - 256GB - Space Black',1,68999.00,'Paid','Delivered','2026-05-30 17:42:02'),(2,'ORD-5432B',31,28,2,'Samsung Galaxy S23 Ultra (Phantom Black)',1,74999.00,'Paid','Processing','2026-05-30 17:42:02'),(3,'ORD-1234C',28,29,3,'MacBook Air M2 - 8GB/512GB (Midnight)',1,82500.00,'Unpaid','Pending','2026-05-30 17:42:02');
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `otp_store`
--

DROP TABLE IF EXISTS `otp_store`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `otp_store` (
  `phone` varchar(20) NOT NULL,
  `otp` varchar(6) NOT NULL,
  `expires_at` datetime NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`phone`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `otp_store`
--

LOCK TABLES `otp_store` WRITE;
/*!40000 ALTER TABLE `otp_store` DISABLE KEYS */;
INSERT INTO `otp_store` VALUES ('9876543210','192418','2026-05-30 16:33:09','2026-05-30 10:53:09');
/*!40000 ALTER TABLE `otp_store` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_photos`
--

DROP TABLE IF EXISTS `product_photos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_photos` (
  `id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `image_url` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_primary` tinyint(1) DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `product_photos_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_photos`
--

LOCK TABLES `product_photos` WRITE;
/*!40000 ALTER TABLE `product_photos` DISABLE KEYS */;
INSERT INTO `product_photos` VALUES (1,1,'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=700',1,'2026-05-30 17:42:02'),(2,2,'https://images.unsplash.com/photo-1610945265064-0e34e5519bbf?w=700',1,'2026-05-30 17:42:02'),(3,3,'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=700',1,'2026-05-30 17:42:02'),(4,4,'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=700',1,'2026-05-30 17:42:02'),(5,5,'https://images.unsplash.com/photo-1542362567-b07e54358753?w=700',1,'2026-05-30 17:42:02'),(6,6,'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=700',1,'2026-05-30 17:42:02'),(7,7,'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=700',1,'2026-05-30 17:42:02');
/*!40000 ALTER TABLE `product_photos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `products` (
  `id` int NOT NULL AUTO_INCREMENT,
  `seller_id` int NOT NULL,
  `subcategory_id` int NOT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `brand` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `price` decimal(12,2) NOT NULL,
  `location` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('pending','active','sold','inactive','rejected') COLLATE utf8mb4_unicode_ci DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `condition` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT 'Good Condition',
  `warranty` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT 'No Warranty',
  `used_for` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `offer_badge` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `is_featured` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `seller_id` (`seller_id`),
  KEY `subcategory_id` (`subcategory_id`),
  CONSTRAINT `products_ibfk_1` FOREIGN KEY (`seller_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `products_ibfk_2` FOREIGN KEY (`subcategory_id`) REFERENCES `subcategories` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
INSERT INTO `products` VALUES (1,28,1,'iPhone 14 Pro - 256GB - Space Black','Apple','Mint condition iPhone 14 Pro, space black, 100% battery health, screen protector since day one. Comes with original invoice and box.',68999.00,'Sector 18, Noida','active','2026-05-30 17:42:02','2026-05-30 17:42:02','Like New','With Warranty','8 months','',1),(2,28,1,'Samsung Galaxy S23 Ultra (Phantom Black)','Samsung','Amazing flagship device with 100x Zoom capability. Selling because I got a work phone. Perfect shape.',74999.00,'Sector 62, Noida','active','2026-05-30 17:42:02','2026-05-30 17:42:02','Like New','No Warranty','1 year','',0),(3,29,2,'MacBook Air M2 - 8GB/512GB (Midnight)','Apple','Extremely lightweight and fast. Midnight color. Barely used (battery cycle count: 24). Includes original 35W charger.',82500.00,'Ghatkopar West, Mumbai','active','2026-05-30 17:42:02','2026-05-30 17:42:02','Like New','With Warranty','6 months','',1),(4,29,13,'Premium L-Shaped Leatherette Sofa Set','Furniture World','Elegant gray L-shaped sofa set. Fits perfectly in any medium/large living room. Selling due to relocation.',18500.00,'Bandra West, Mumbai','active','2026-05-30 17:42:02','2026-05-30 17:42:02','Good','No Warranty','2 years','',0),(5,30,8,'Honda City i-VTEC V - 2021 model','Honda','First owner Honda City in excellent running condition. Fully serviced at authorized dealers only. Zero insurance claims.',895000.00,'Mansarovar, Jaipur','pending','2026-05-30 17:42:02','2026-05-30 17:42:02','Good','No Warranty','3 years','',0),(6,31,23,'Fossil Gen 6 Smartwatch (Black)','Fossil','Fully functional Gen 6 smartwatch with heart rate monitoring, SPO2 tracking, and calling features. Glass has zero scratches.',9999.00,'Indiranagar, Bengaluru','active','2026-05-30 17:42:02','2026-05-30 17:42:02','Good','With Warranty','10 months','',0),(7,31,19,'Designer Men Blazer - Slim Fit - Navy Blue','Zara','Zara Slim Fit Navy Blazer. Worn exactly once for a wedding. Fits chest size 40. Mint condition.',3499.00,'Koramangala, Bengaluru','active','2026-05-30 17:42:02','2026-05-30 17:42:02','Like New','No Warranty','1 month','',0);
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `schemes`
--

DROP TABLE IF EXISTS `schemes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `schemes` (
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
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `schemes`
--

LOCK TABLES `schemes` WRITE;
/*!40000 ALTER TABLE `schemes` DISABLE KEYS */;
INSERT INTO `schemes` VALUES (1,'PM Kisan Samman Nidhi','Ministry of Agriculture','Agriculture','Financial benefit of ₹6,000 per year in three equal installments to all landholding farmer families.','https://pmkisan.gov.in','2026-12-31','Active','2026-05-30 17:42:02'),(2,'Digital India Startup Hub','Ministry of Electronics & IT','Technology','Incubation support, technical mentoring, and prototyping grants up to ₹25 Lakhs for technology startups.','https://www.startupindia.gov.in','2026-06-30','Expiring Soon','2026-05-30 17:42:02'),(3,'MSME Business Growth Loan','Ministry of MSME','Business','Collateral-free credit support up to ₹2 Crores with subsidized interest rates for manufacturing & service sectors.','https://www.udyamregistration.gov.in','2026-09-15','Active','2026-05-30 17:42:02'),(4,'National Apprenticeship Promotion','Ministry of Skill Development','Startups','Financial sharing of stipend up to ₹1,500 per month for apprentice training across Indian industries.','https://www.apprenticeshipindia.gov.in','2026-03-01','Expired','2026-05-30 17:42:02'),(5,'Pradhan Mantri Mudra Yojana','Ministry of Finance','Finance','Provides loans up to ₹10 Lakhs to non-corporate, non-farm small/micro enterprises without collateral.','https://www.mudra.org.in','2026-11-20','Active','2026-05-30 17:42:02');
/*!40000 ALTER TABLE `schemes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `subcategories`
--

DROP TABLE IF EXISTS `subcategories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `subcategories` (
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
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `subcategories`
--

LOCK TABLES `subcategories` WRITE;
/*!40000 ALTER TABLE `subcategories` DISABLE KEYS */;
INSERT INTO `subcategories` VALUES (1,1,'mobile','Mobile','https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=300','2026-05-30 17:42:02'),(2,1,'laptop','Laptop','https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=300','2026-05-30 17:42:02'),(3,1,'iron','Iron','https://images.unsplash.com/photo-1583847268964-b28dc8f51f92?w=300','2026-05-30 17:42:02'),(4,1,'induction','Induction','https://images.unsplash.com/photo-1584269600464-37b1b58a9fe7?w=300','2026-05-30 17:42:02'),(5,1,'headphones','Headphones','https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=300','2026-05-30 17:42:02'),(6,1,'speaker','Speaker','https://images.unsplash.com/photo-1545454675-3531b543be5d?w=300','2026-05-30 17:42:02'),(7,1,'camera','Camera','https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=300','2026-05-30 17:42:02'),(8,2,'car','Car','https://images.unsplash.com/photo-1542362567-b07e54358753?w=300','2026-05-30 17:42:02'),(9,2,'bike','Bike','https://images.unsplash.com/photo-1558981806-ec527fa84c39?w=300','2026-05-30 17:42:02'),(10,2,'scooter','Scooter','https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?w=300','2026-05-30 17:42:02'),(11,2,'cycle','Cycle','https://images.unsplash.com/photo-1485965120184-e220f721d03e?w=300','2026-05-30 17:42:02'),(12,2,'auto-parts','Auto Parts','https://images.unsplash.com/photo-1486006920555-c77dce18193b?w=300','2026-05-30 17:42:02'),(13,3,'sofa','Sofa','https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=300','2026-05-30 17:42:02'),(14,3,'bed','Bed','https://images.unsplash.com/photo-1505693416388-ac5ce068fe85?w=300','2026-05-30 17:42:02'),(15,3,'table','Table','https://images.unsplash.com/photo-1533090161767-e6ffed986c88?w=300','2026-05-30 17:42:02'),(16,3,'chair','Chair','https://images.unsplash.com/photo-1567538096630-e0c55bd6374c?w=300','2026-05-30 17:42:02'),(17,3,'mixer','Mixer','https://images.unsplash.com/photo-1578643463396-0997cb5328c1?w=300','2026-05-30 17:42:02'),(18,3,'fridge','Fridge','https://images.unsplash.com/photo-1571175432247-5c86c457ee5b?w=300','2026-05-30 17:42:02'),(19,4,'men-wear','Men Wear','https://images.unsplash.com/photo-1490481651871-ab68de25d43d?w=300','2026-05-30 17:42:02'),(20,4,'women-wear','Women Wear','https://images.unsplash.com/photo-1509319117193-57bab727e09d?w=300','2026-05-30 17:42:02'),(21,4,'shoes','Shoes','https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=300','2026-05-30 17:42:02'),(22,4,'bags','Bags','https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=300','2026-05-30 17:42:02'),(23,4,'watches','Watches','https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=300','2026-05-30 17:42:02');
/*!40000 ALTER TABLE `subcategories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_addresses`
--

DROP TABLE IF EXISTS `user_addresses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_addresses` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `title` varchar(100) NOT NULL,
  `address_line` varchar(255) NOT NULL,
  `is_default` tinyint(1) DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_addresses`
--

LOCK TABLES `user_addresses` WRITE;
/*!40000 ALTER TABLE `user_addresses` DISABLE KEYS */;
INSERT INTO `user_addresses` VALUES (1,28,'Home Address','Flat 405, Block B, Royal Residency, India',1,'2026-05-30 17:42:02'),(2,28,'Office Address','Corporate Tower, Level 8, Cyber City, India',0,'2026-05-30 17:42:02'),(3,29,'Home Address','Flat 405, Block B, Royal Residency, India',1,'2026-05-30 17:42:02'),(4,29,'Office Address','Corporate Tower, Level 8, Cyber City, India',0,'2026-05-30 17:42:02'),(5,30,'Home Address','Flat 405, Block B, Royal Residency, India',1,'2026-05-30 17:42:02'),(6,30,'Office Address','Corporate Tower, Level 8, Cyber City, India',0,'2026-05-30 17:42:02'),(7,31,'Home Address','Flat 405, Block B, Royal Residency, India',1,'2026-05-30 17:42:02'),(8,31,'Office Address','Corporate Tower, Level 8, Cyber City, India',0,'2026-05-30 17:42:02'),(9,32,'Home Address','Flat 405, Block B, Royal Residency, India',1,'2026-05-30 17:42:02'),(10,32,'Office Address','Corporate Tower, Level 8, Cyber City, India',0,'2026-05-30 17:42:02');
/*!40000 ALTER TABLE `user_addresses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_bank_accounts`
--

DROP TABLE IF EXISTS `user_bank_accounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_bank_accounts` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `bank_name` varchar(100) NOT NULL,
  `account_details` varchar(255) NOT NULL,
  `is_primary` tinyint(1) DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_bank_accounts`
--

LOCK TABLES `user_bank_accounts` WRITE;
/*!40000 ALTER TABLE `user_bank_accounts` DISABLE KEYS */;
INSERT INTO `user_bank_accounts` VALUES (1,28,'State Bank of India','A/C: *******8920 (IFSC: SBIN000420)',1,'2026-05-30 17:42:02'),(2,29,'State Bank of India','A/C: *******8920 (IFSC: SBIN000420)',1,'2026-05-30 17:42:02'),(3,30,'State Bank of India','A/C: *******8920 (IFSC: SBIN000420)',1,'2026-05-30 17:42:02'),(4,31,'State Bank of India','A/C: *******8920 (IFSC: SBIN000420)',1,'2026-05-30 17:42:02'),(5,32,'State Bank of India','A/C: *******8920 (IFSC: SBIN000420)',1,'2026-05-30 17:42:02');
/*!40000 ALTER TABLE `user_bank_accounts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_payment_methods`
--

DROP TABLE IF EXISTS `user_payment_methods`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_payment_methods` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `provider` varchar(50) NOT NULL,
  `details` varchar(255) NOT NULL,
  `is_default` tinyint(1) DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_payment_methods`
--

LOCK TABLES `user_payment_methods` WRITE;
/*!40000 ALTER TABLE `user_payment_methods` DISABLE KEYS */;
INSERT INTO `user_payment_methods` VALUES (1,28,'UPI ID','user@ybl',1,'2026-05-30 17:42:02'),(2,29,'UPI ID','user@ybl',1,'2026-05-30 17:42:02'),(3,30,'UPI ID','user@ybl',1,'2026-05-30 17:42:02'),(4,31,'UPI ID','user@ybl',1,'2026-05-30 17:42:02'),(5,32,'UPI ID','user@ybl',1,'2026-05-30 17:42:02');
/*!40000 ALTER TABLE `user_payment_methods` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `role` enum('user','admin') COLLATE utf8mb4_unicode_ci DEFAULT 'user',
  `status` enum('active','blocked') COLLATE utf8mb4_unicode_ci DEFAULT 'active',
  `store_name` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `store_verified` enum('Yes','No') COLLATE utf8mb4_unicode_ci DEFAULT 'No',
  `email_verified` enum('Yes','No') COLLATE utf8mb4_unicode_ci DEFAULT 'Yes',
  `joined_time` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT '10:00 AM',
  `address` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `rating` decimal(2,1) DEFAULT '4.5',
  `rating_count` int DEFAULT '10',
  `kyc_aadhaar_verified` enum('Yes','No') COLLATE utf8mb4_unicode_ci DEFAULT 'No',
  `kyc_pan_verified` enum('Yes','No') COLLATE utf8mb4_unicode_ci DEFAULT 'No',
  `kyc_bank_verified` enum('Yes','No') COLLATE utf8mb4_unicode_ci DEFAULT 'No',
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (28,'Ravi Sharma','ravi@gmail.com','$2a$10$AbT5tqcXwLCUfdW3ZGh/pu3jtbRPLL5BKmGW7bCgiFLnS9SdBT0GK','9876543210','user','active','Ravi Electronics','Yes','Yes','10:15 AM','Sector 18, Noida','2026-05-30 17:42:02','2026-05-30 17:42:02',4.8,42,'Yes','Yes','Yes'),(29,'Anita Patel','anita@gmail.com','$2a$10$AbT5tqcXwLCUfdW3ZGh/pu3jtbRPLL5BKmGW7bCgiFLnS9SdBT0GK','9812345678','user','active','Patel Furnitures','Yes','Yes','11:00 AM','Ghatkopar West, Mumbai','2026-05-30 17:42:02','2026-05-30 17:42:02',4.6,28,'Yes','No','Yes'),(30,'Vikram Singh','vikram@gmail.com','$2a$10$AbT5tqcXwLCUfdW3ZGh/pu3jtbRPLL5BKmGW7bCgiFLnS9SdBT0GK','9988776655','user','active','Vikram Auto Dealers','No','Yes','09:30 AM','Mansarovar, Jaipur','2026-05-30 17:42:02','2026-05-30 17:42:02',4.3,15,'No','No','No'),(31,'Priya Verma','priya@gmail.com','$2a$10$AbT5tqcXwLCUfdW3ZGh/pu3jtbRPLL5BKmGW7bCgiFLnS9SdBT0GK','9765432109','user','active','Priya Boutique','Yes','Yes','02:45 PM','Indiranagar, Bengaluru','2026-05-30 17:42:02','2026-05-30 17:42:02',4.9,56,'Yes','Yes','No'),(32,'Deepak Kumar','deepak@gmail.com','$2a$10$AbT5tqcXwLCUfdW3ZGh/pu3jtbRPLL5BKmGW7bCgiFLnS9SdBT0GK','9554433221','user','blocked','Deepak Retail','No','No','12:00 PM','Karol Bagh, Delhi','2026-05-30 17:42:02','2026-05-30 17:42:02',3.8,9,'No','No','No');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `wishlists`
--

DROP TABLE IF EXISTS `wishlists`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `wishlists` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `product_id` int NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_wishlist` (`user_id`,`product_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `wishlists`
--

LOCK TABLES `wishlists` WRITE;
/*!40000 ALTER TABLE `wishlists` DISABLE KEYS */;
INSERT INTO `wishlists` VALUES (1,28,3,'2026-05-30 17:42:02'),(2,29,1,'2026-05-30 17:42:02');
/*!40000 ALTER TABLE `wishlists` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'buysell'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-06-01 11:29:06
