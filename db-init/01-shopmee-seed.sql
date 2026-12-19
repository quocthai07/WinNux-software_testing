-- MySQL dump 10.13  Distrib 8.0.46, for Linux (x86_64)
--
-- Host: localhost    Database: shopmee
-- ------------------------------------------------------
-- Server version	8.0.46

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
-- Table structure for table `cache`
--

DROP TABLE IF EXISTS `cache`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cache`
--

LOCK TABLES `cache` WRITE;
/*!40000 ALTER TABLE `cache` DISABLE KEYS */;
/*!40000 ALTER TABLE `cache` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cache_locks`
--

DROP TABLE IF EXISTS `cache_locks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cache_locks` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL,
  PRIMARY KEY (`key`),
  KEY `cache_locks_expiration_index` (`expiration`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cache_locks`
--

LOCK TABLES `cache_locks` WRITE;
/*!40000 ALTER TABLE `cache_locks` DISABLE KEYS */;
/*!40000 ALTER TABLE `cache_locks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cart_items`
--

DROP TABLE IF EXISTS `cart_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cart_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `cart_id` bigint unsigned NOT NULL,
  `product_variant_id` bigint unsigned NOT NULL,
  `description` varchar(2000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `quantity` int unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `cart_items_product_variant_id_foreign` (`product_variant_id`),
  KEY `cart_items_cart_id_product_variant_id_index` (`cart_id`,`product_variant_id`),
  CONSTRAINT `cart_items_cart_id_foreign` FOREIGN KEY (`cart_id`) REFERENCES `carts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cart_items_product_variant_id_foreign` FOREIGN KEY (`product_variant_id`) REFERENCES `product_variants` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cart_items`
--

LOCK TABLES `cart_items` WRITE;
/*!40000 ALTER TABLE `cart_items` DISABLE KEYS */;
INSERT INTO `cart_items` VALUES (1,1,1,'Giao giß╗¥ h├ánh ch├¡nh',2),(2,1,10,NULL,1),(3,2,13,NULL,1);
/*!40000 ALTER TABLE `cart_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `carts`
--

DROP TABLE IF EXISTS `carts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `carts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `carts_user_id_foreign` (`user_id`),
  CONSTRAINT `carts_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `carts`
--

LOCK TABLES `carts` WRITE;
/*!40000 ALTER TABLE `carts` DISABLE KEYS */;
INSERT INTO `carts` VALUES (1,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f','2026-12-19 18:32:57','2026-12-19 18:32:57'),(2,'6079dfca-6efc-40e1-a190-bcfe11e2fd1d','2026-12-19 18:32:57','2026-12-19 18:32:57'),(3,'05e793f9-eff4-4bf4-987b-bc3adab05cf2','2026-12-19 18:32:57','2026-12-19 18:32:57');
/*!40000 ALTER TABLE `carts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `categories`
--

DROP TABLE IF EXISTS `categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `categories` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `categories`
--

LOCK TABLES `categories` WRITE;
/*!40000 ALTER TABLE `categories` DISABLE KEYS */;
INSERT INTO `categories` VALUES (1,'─Éiß╗çn thoß║íi & Phß╗Ñ kiß╗çn','2026-12-19 18:32:57','2026-12-19 18:32:57'),(2,'Laptop & V─ân ph├▓ng','2026-12-19 18:32:57','2026-12-19 18:32:57'),(3,'Thß╗¥i trang Nam','2026-12-19 18:32:57','2026-12-19 18:32:57'),(4,'Thß╗¥i trang Nß╗»','2026-12-19 18:32:57','2026-12-19 18:32:57'),(5,'─Éß╗ô gia dß╗Ñng th├┤ng minh','2026-12-19 18:32:57','2026-12-19 18:32:57');
/*!40000 ALTER TABLE `categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `migrations`
--

DROP TABLE IF EXISTS `migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `migrations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `migrations`
--

LOCK TABLES `migrations` WRITE;
/*!40000 ALTER TABLE `migrations` DISABLE KEYS */;
INSERT INTO `migrations` VALUES (1,'0001_01_01_000000_create_users_table',1),(2,'2026_05_21_162800_create_shops_table',1),(3,'2026_05_21_162820_create_categories_table',1),(4,'2026_05_21_162845_create_products_table',1),(5,'2026_05_21_170435_create_user_addresses_table',1),(6,'2026_05_21_170501_create_otp_verifications_table',1),(7,'2026_05_21_170522_create_orders_table',1),(8,'2026_05_21_170542_create_carts_table',1),(9,'2026_05_21_170600_create_product_variants_table',1),(10,'2026_05_21_170614_create_order_items_table',1),(11,'2026_05_21_170656_create_cart_items_table',1),(12,'2026_05_21_170731_create_product_images_table',1),(13,'2026_05_24_101439_create_personal_access_tokens_table',1),(14,'2026_05_26_000000_add_admin_note_to_products_table',1),(15,'2026_06_03_020641_create_cache_table',1),(16,'2026_06_03_181857_add_timestamps_to_user_addresses_table',1),(17,'2026_06_14_033423_create_product_reviews_table',1);
/*!40000 ALTER TABLE `migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_items`
--

DROP TABLE IF EXISTS `order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_items` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `order_id` bigint unsigned NOT NULL,
  `product_variant_id` bigint unsigned NOT NULL,
  `description` varchar(2000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `quantity` int unsigned NOT NULL,
  `unit_price` decimal(18,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `order_items_product_variant_id_foreign` (`product_variant_id`),
  KEY `order_items_order_id_product_variant_id_index` (`order_id`,`product_variant_id`),
  CONSTRAINT `order_items_order_id_foreign` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  CONSTRAINT `order_items_product_variant_id_foreign` FOREIGN KEY (`product_variant_id`) REFERENCES `product_variants` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_items`
--

LOCK TABLES `order_items` WRITE;
/*!40000 ALTER TABLE `order_items` DISABLE KEYS */;
INSERT INTO `order_items` VALUES (1,1,1,'M├áu ─Éen',1,590000.00),(2,2,6,'Red Switch',1,1250000.00),(3,3,10,'Size M - Trß║»ng',2,150000.00),(4,4,16,'Xanh Navy',1,210000.00),(5,5,15,'M├áu Kem',3,110000.00),(6,6,1,'M├áu ─Éen',1,590000.00),(7,7,6,'Red Switch',1,1250000.00);
/*!40000 ALTER TABLE `order_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_address_id` bigint unsigned NOT NULL,
  `total_amount` decimal(15,2) NOT NULL DEFAULT '0.00',
  `description` varchar(2000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `status` enum('pending','confirmed','shipping','delivered','cancelled','returned','failed') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `payment_status` enum('pending','paid','failed','refunded','cancelled') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `payment_method` enum('cash_on_delivery','bank_transfer','credit_card','momo','zalopay','vnpay') COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  KEY `orders_user_address_id_foreign` (`user_address_id`),
  KEY `orders_user_id_status_index` (`user_id`,`status`),
  KEY `orders_payment_status_index` (`payment_status`),
  CONSTRAINT `orders_user_address_id_foreign` FOREIGN KEY (`user_address_id`) REFERENCES `user_addresses` (`id`),
  CONSTRAINT `orders_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
INSERT INTO `orders` VALUES (1,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f',1,590000.00,'─É╞ín h├áng mß║½u trß║íng th├íi pending','2026-12-14 18:32:57','2026-12-19 18:32:57',NULL,'pending','pending','cash_on_delivery'),(2,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f',1,1250000.00,'─É╞ín h├áng mß║½u trß║íng th├íi confirmed','2026-12-15 18:32:57','2026-12-19 18:32:57',NULL,'confirmed','pending','cash_on_delivery'),(3,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f',1,300000.00,'─É╞ín h├áng mß║½u trß║íng th├íi shipping','2026-12-16 18:32:57','2026-12-19 18:32:57',NULL,'shipping','pending','cash_on_delivery'),(4,'6079dfca-6efc-40e1-a190-bcfe11e2fd1d',3,210000.00,'─É╞ín h├áng mß║½u trß║íng th├íi delivered','2026-12-17 18:32:57','2026-12-19 18:32:57',NULL,'delivered','paid','cash_on_delivery'),(5,'6079dfca-6efc-40e1-a190-bcfe11e2fd1d',3,330000.00,'─É╞ín h├áng mß║½u trß║íng th├íi cancelled','2026-12-18 18:32:57','2026-12-19 18:32:57',NULL,'cancelled','pending','cash_on_delivery'),(6,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f',1,590000.00,'─É╞ín h├áng mß║½u trß║íng th├íi returned','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL,'returned','pending','cash_on_delivery'),(7,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f',1,1250000.00,'─É╞ín h├áng mß║½u trß║íng th├íi failed','2026-12-20 18:32:57','2026-12-19 18:32:57',NULL,'failed','pending','cash_on_delivery');
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `otp_verifications`
--

DROP TABLE IF EXISTS `otp_verifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `otp_verifications` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code_hash` varchar(256) COLLATE utf8mb4_unicode_ci NOT NULL,
  `purpose` enum('userRegistration','passwordForgot') COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `expires_at` datetime NOT NULL,
  `used_at` datetime DEFAULT NULL,
  `attempt_count` int unsigned NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `otp_verifications_user_id_purpose_index` (`user_id`,`purpose`),
  KEY `otp_verifications_expires_at_index` (`expires_at`),
  CONSTRAINT `otp_verifications_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `otp_verifications`
--

LOCK TABLES `otp_verifications` WRITE;
/*!40000 ALTER TABLE `otp_verifications` DISABLE KEYS */;
INSERT INTO `otp_verifications` VALUES (1,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f','8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92','userRegistration','2026-12-19 18:32:57','2026-12-19 18:47:57',NULL,0),(2,'6079dfca-6efc-40e1-a190-bcfe11e2fd1d','481f6cc0511143ccdd7e2d1b1b94faf0a700a8b49cd13922a70b5ae28acaa8c5','userRegistration','2026-12-19 17:32:57','2026-12-19 17:47:57','2026-12-19 17:42:57',1);
/*!40000 ALTER TABLE `otp_verifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `password_reset_tokens`
--

DROP TABLE IF EXISTS `password_reset_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `password_reset_tokens`
--

LOCK TABLES `password_reset_tokens` WRITE;
/*!40000 ALTER TABLE `password_reset_tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `password_reset_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `personal_access_tokens`
--

DROP TABLE IF EXISTS `personal_access_tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `personal_access_tokens` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `tokenable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text COLLATE utf8mb4_unicode_ci,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  KEY `personal_access_tokens_expires_at_index` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `personal_access_tokens`
--

LOCK TABLES `personal_access_tokens` WRITE;
/*!40000 ALTER TABLE `personal_access_tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `personal_access_tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_images`
--

DROP TABLE IF EXISTS `product_images`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_images` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `product_id` bigint unsigned NOT NULL,
  `image` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `product_images_product_id_foreign` (`product_id`),
  CONSTRAINT `product_images_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_images`
--

LOCK TABLES `product_images` WRITE;
/*!40000 ALTER TABLE `product_images` DISABLE KEYS */;
INSERT INTO `product_images` VALUES (1,1,'products/sp1.jpg','2026-12-19 18:32:57','2026-12-19 18:32:57'),(2,2,'products/sp2.jpg','2026-12-19 18:32:57','2026-12-19 18:32:57'),(3,3,'products/sp3.jpg','2026-12-19 18:32:57','2026-12-19 18:32:57'),(4,4,'products/sp4.jpg','2026-12-19 18:32:57','2026-12-19 18:32:57'),(5,5,'products/sp5.jpg','2026-12-19 18:32:57','2026-12-19 18:32:57'),(6,6,'products/sp6.jpg','2026-12-19 18:32:57','2026-12-19 18:32:57'),(7,7,'products/sp7.jpg','2026-12-19 18:32:57','2026-12-19 18:32:57'),(8,8,'products/sp8.jpg','2026-12-19 18:32:57','2026-12-19 18:32:57'),(9,9,'products/sp9.jpg','2026-12-19 18:32:57','2026-12-19 18:32:57'),(10,10,'products/sp10.jpg','2026-12-19 18:32:57','2026-12-19 18:32:57'),(11,11,'products/sp11.jpg','2026-12-19 18:32:57','2026-12-19 18:32:57'),(12,12,'products/sp12.jpg','2026-12-19 18:32:57','2026-12-19 18:32:57');
/*!40000 ALTER TABLE `product_images` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_reviews`
--

DROP TABLE IF EXISTS `product_reviews`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_reviews` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `order_id` bigint unsigned NOT NULL,
  `product_id` bigint unsigned NOT NULL,
  `variant_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `rating` tinyint unsigned NOT NULL,
  `comment` text COLLATE utf8mb4_unicode_ci,
  `image` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_product_review_unique` (`order_id`,`product_id`),
  KEY `product_reviews_user_id_foreign` (`user_id`),
  KEY `product_reviews_product_id_index` (`product_id`),
  CONSTRAINT `product_reviews_order_id_foreign` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  CONSTRAINT `product_reviews_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  CONSTRAINT `product_reviews_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_reviews`
--

LOCK TABLES `product_reviews` WRITE;
/*!40000 ALTER TABLE `product_reviews` DISABLE KEYS */;
INSERT INTO `product_reviews` VALUES (1,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f',1,1,'M├áu ─Éen',5,'Sß║ún phß║⌐m ─æß║╣p, ─æ├│ng g├│i cß║⌐n thß║¡n, giao h├áng rß║Ñt nhanh!',NULL,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(2,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f',2,4,'Red Switch',4,'─É├║ng m├┤ tß║ú, chß║Ñt l╞░ß╗úng ß╗òn trong tß║ºm gi├í.',NULL,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(3,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f',3,7,'Size M - Trß║»ng',5,'H├ái l├▓ng, sß║╜ ß╗ºng hß╗Ö shop lß║ºn sau.',NULL,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(4,'6079dfca-6efc-40e1-a190-bcfe11e2fd1d',4,11,'Xanh Navy',4,'Chß║Ñt l╞░ß╗úng tß╗æt, nh├ón vi├¬n t╞░ vß║Ñn nhiß╗çt t├¼nh.',NULL,'2026-12-19 18:32:57','2026-12-19 18:32:57');
/*!40000 ALTER TABLE `product_reviews` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_variants`
--

DROP TABLE IF EXISTS `product_variants`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_variants` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `product_id` bigint unsigned NOT NULL,
  `sku` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `variant_name` varchar(250) COLLATE utf8mb4_unicode_ci NOT NULL,
  `price` decimal(18,2) NOT NULL,
  `stock_quantity` int unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `product_variants_sku_index` (`sku`),
  KEY `product_variants_product_id_sku_index` (`product_id`,`sku`),
  CONSTRAINT `product_variants_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_variants`
--

LOCK TABLES `product_variants` WRITE;
/*!40000 ALTER TABLE `product_variants` DISABLE KEYS */;
INSERT INTO `product_variants` VALUES (1,1,'TN-PRO-DEN','M├áu ─Éen',590000.00,50,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(2,1,'TN-PRO-TRANG','M├áu Trß║»ng',590000.00,5,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(3,2,'CAP-100W-2M','─Éen 2m',120000.00,120,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(4,3,'SDP-20K-XAM','X├ím Bß║íc',450000.00,0,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(5,3,'SDP-20K-DEN','─Éen Nh├ím',450000.00,1,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(6,4,'BP-75-RED','Red Switch',1250000.00,30,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(7,4,'BP-75-BROWN','Brown Switch',1290000.00,15,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(8,5,'CHUOT-SIL-DEN','─Éen',320000.00,99,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(9,6,'GD-NHOM-BAC','M├áu Bß║íc',185000.00,40,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(10,7,'AT-NAM-M','Size M - Trß║»ng',150000.00,60,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(11,7,'AT-NAM-L','Size L - ─Éen',150000.00,45,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(12,8,'QJ-NAM-30','Size 30 - Xanh ─æß║¡m',420000.00,25,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(13,9,'SM-NU-S','Size S - Kem',280000.00,35,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(14,9,'SM-NU-M','Size M - Xanh',280000.00,20,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(15,10,'TOTE-KEM','M├áu Kem',110000.00,80,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(16,11,'BGN-500-XANH','Xanh Navy',210000.00,40,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(17,11,'BGN-500-HONG','Hß╗ông Pastel',210000.00,12,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(18,12,'DEN-LED-TRANG','Trß║»ng 10W',260000.00,18,'2026-12-19 18:32:57','2026-12-19 18:32:57');
/*!40000 ALTER TABLE `product_variants` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `products` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `shop_id` bigint unsigned NOT NULL,
  `category_id` bigint unsigned NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(2000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `admin_note` varchar(2000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `products_status_index` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
INSERT INTO `products` VALUES (1,1,1,'Tai nghe Bluetooth ShopMee Pro','Chß╗æng ß╗ôn chß╗º ─æß╗Öng ANC, pin 30 giß╗¥, sß║íc nhanh Type-C.','active','─É├ú kiß╗âm duyß╗çt cho bß╗Ö dß╗» liß╗çu kiß╗âm thß╗¡','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(2,1,1,'C├íp sß║íc nhanh Type-C 100W 2m','D├óy bß╗ìc d├╣ si├¬u bß╗ün, hß╗ù trß╗ú sß║íc nhanh PD 100W.','active','─É├ú kiß╗âm duyß╗çt cho bß╗Ö dß╗» liß╗çu kiß╗âm thß╗¡','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(3,1,1,'Sß║íc dß╗▒ ph├▓ng 20000mAh Slim','Dung l╞░ß╗úng lß╗¢n 20000mAh, hiß╗ân thß╗ï LED phß║ºn tr─âm pin.','active','─É├ú kiß╗âm duyß╗çt cho bß╗Ö dß╗» liß╗çu kiß╗âm thß╗¡','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(4,1,2,'B├án ph├¡m c╞í kh├┤ng d├óy 75%','Switch ├¬m ├íi, hß╗ù trß╗ú 3 chß║┐ ─æß╗Ö kß║┐t nß╗æi Bluetooth/2.4G/USB.','active','─É├ú kiß╗âm duyß╗çt cho bß╗Ö dß╗» liß╗çu kiß╗âm thß╗¡','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(5,1,2,'Chuß╗Öt c├┤ng th├íi hß╗ìc Silent','Nhß║Ñn kh├┤ng tiß║┐ng ß╗ôn, DPI ─æiß╗üu chß╗ënh 800-3200.','active','─É├ú kiß╗âm duyß╗çt cho bß╗Ö dß╗» liß╗çu kiß╗âm thß╗¡','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(6,1,2,'Gi├í ─æß╗í Laptop hß╗úp kim nh├┤m','Gß║Ñp gß╗ìn tiß╗çn lß╗úi, 6 nß║Ñc ─æiß╗üu chß╗ënh ─æß╗Ö cao chß╗æng mß╗Åi cß╗ò.','active','─É├ú kiß╗âm duyß╗çt cho bß╗Ö dß╗» liß╗çu kiß╗âm thß╗¡','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(7,2,3,'├üo thun Cotton Basic Nam','Chß║Ñt liß╗çu 100% cotton tho├íng m├ít, co gi├ún 4 chiß╗üu.','active','─É├ú kiß╗âm duyß╗çt cho bß╗Ö dß╗» liß╗çu kiß╗âm thß╗¡','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(8,2,3,'Quß║ºn Jean Slimfit Nam','Form d├íng gß╗ìn g├áng, vß║úi denim ├¡t phai m├áu.','active','─É├ú kiß╗âm duyß╗çt cho bß╗Ö dß╗» liß╗çu kiß╗âm thß╗¡','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(9,2,4,'├üo s╞í mi Linen Nß╗» c├┤ng sß╗ƒ','Chß║Ñt vß║úi linen mß╗üm mß║íi, thß║Ñm h├║t mß╗ô h├┤i tß╗æt.','active','─É├ú kiß╗âm duyß╗çt cho bß╗Ö dß╗» liß╗çu kiß╗âm thß╗¡','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(10,2,4,'T├║i Tote Canvas in chß╗»','─Éß╗▒ng vß╗½a laptop 15.6 inch, c├│ kh├│a k├⌐o chß║»c chß║»n.','active','─É├ú kiß╗âm duyß╗çt cho bß╗Ö dß╗» liß╗çu kiß╗âm thß╗¡','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(11,1,5,'B├¼nh giß╗» nhiß╗çt Inox 304 500ml','Giß╗» n├│ng 8 giß╗¥, giß╗» lß║ính 12 giß╗¥, nß║»p chß╗æng r├▓ rß╗ë.','active','─É├ú kiß╗âm duyß╗çt cho bß╗Ö dß╗» liß╗çu kiß╗âm thß╗¡','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(12,1,5,'─É├¿n b├án hß╗ìc chß╗æng cß║¡n LED','3 chß║┐ ─æß╗Ö ├ính s├íng, ─æiß╗üu chß╗ënh cß║úm ß╗⌐ng, tiß║┐t kiß╗çm ─æiß╗çn.','active','─É├ú kiß╗âm duyß╗çt cho bß╗Ö dß╗» liß╗çu kiß╗âm thß╗¡','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL);
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sessions`
--

DROP TABLE IF EXISTS `sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sessions` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_activity` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sessions_user_id_index` (`user_id`),
  KEY `sessions_last_activity_index` (`last_activity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sessions`
--

LOCK TABLES `sessions` WRITE;
/*!40000 ALTER TABLE `sessions` DISABLE KEYS */;
/*!40000 ALTER TABLE `sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shops`
--

DROP TABLE IF EXISTS `shops`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shops` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `owner_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(2000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `logo_url` varchar(1000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('pending','active','rejected','blocked','closed') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `shops_owner_id_status_index` (`owner_id`,`status`),
  CONSTRAINT `shops_owner_id_foreign` FOREIGN KEY (`owner_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shops`
--

LOCK TABLES `shops` WRITE;
/*!40000 ALTER TABLE `shops` DISABLE KEYS */;
INSERT INTO `shops` VALUES (1,'8e8a132b-95d9-4490-8d23-0fb10e39c807','ShopMee Tech Official','Chuy├¬n ─æiß╗çn thoß║íi, laptop v├á phß╗Ñ kiß╗çn c├┤ng nghß╗ç ch├¡nh h├úng.','products/sp1.jpg','active','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(2,'898f7c10-b1fa-428b-bdab-3c1f24631069','ShopMee Fashion Store','Thß╗¥i trang nam nß╗» trß║╗ trung, n─âng ─æß╗Öng cho sinh vi├¬n.','products/sp7.jpg','active','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(3,'898f7c10-b1fa-428b-bdab-3c1f24631069','ShopMee Gia Dß╗Ñng Mß╗¢i','Cß╗¡a h├áng gia dß╗Ñng th├┤ng minh ─æang chß╗¥ duyß╗çt.','products/sp11.jpg','pending','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL);
/*!40000 ALTER TABLE `shops` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_addresses`
--

DROP TABLE IF EXISTS `user_addresses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_addresses` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `receiver_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `receiver_phone` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `province` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `district` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ward` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `specific_address` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `user_addresses_user_id_is_default_index` (`user_id`,`is_default`),
  CONSTRAINT `user_addresses_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_addresses`
--

LOCK TABLES `user_addresses` WRITE;
/*!40000 ALTER TABLE `user_addresses` DISABLE KEYS */;
INSERT INTO `user_addresses` VALUES (1,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f','Nguyß╗àn V─ân An','0911111111','TP. Hß╗ô Ch├¡ Minh','Quß║¡n 5','Ph╞░ß╗¥ng 4','280 An D╞░╞íng V╞░╞íng',1,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(2,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f','Nguyß╗àn V─ân An (C├┤ng ty)','0911111112','TP. Hß╗ô Ch├¡ Minh','Quß║¡n 1','Ph╞░ß╗¥ng Bß║┐n Ngh├⌐','15 L├¬ Lß╗úi',0,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(3,'6079dfca-6efc-40e1-a190-bcfe11e2fd1d','Trß║ºn Thß╗ï B├¼nh','0922222222','TP. Hß╗ô Ch├¡ Minh','Quß║¡n B├¼nh Thß║ính','Ph╞░ß╗¥ng 25','72 ─Éiß╗çn Bi├¬n Phß╗º',1,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(4,'05e793f9-eff4-4bf4-987b-bc3adab05cf2','L├¬ Minh Ch├óu','0933333333','TP. Hß╗ô Ch├¡ Minh','TP. Thß╗º ─Éß╗⌐c','Ph╞░ß╗¥ng Linh Trung','100 V├╡ V─ân Ng├ón',1,'2026-12-19 18:32:57','2026-12-19 18:32:57');
/*!40000 ALTER TABLE `user_addresses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `users_email_unique` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES ('01a28e13-7084-72b3-ae9a-2b32b456fea5','Administrator','admin@admin.com','$2y$12$fUJvyIdi6MgmflDFD9veRuBiHBcX70EuDG9APXpMiX8Uz24JIzb0i','0987654321','admin','active','2026-12-19 18:32:48','2026-12-19 18:32:48',NULL),('05e793f9-eff4-4bf4-987b-bc3adab05cf2','L├¬ Minh Ch├óu','khach3@shopmee.vn','$2y$12$HfLSCxQAW8tCw.xn7UyzVeehnTESVIfPrZDP68CyClY8BoeLpbjeK','0933333333','buyer','active','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),('6079dfca-6efc-40e1-a190-bcfe11e2fd1d','Trß║ºn Thß╗ï B├¼nh','khach2@shopmee.vn','$2y$12$HfLSCxQAW8tCw.xn7UyzVeehnTESVIfPrZDP68CyClY8BoeLpbjeK','0922222222','buyer','active','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),('7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f','Nguyß╗àn V─ân An','khach1@shopmee.vn','$2y$12$HfLSCxQAW8tCw.xn7UyzVeehnTESVIfPrZDP68CyClY8BoeLpbjeK','0911111111','buyer','active','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),('898f7c10-b1fa-428b-bdab-3c1f24631069','Phß║ím Thu H├á','seller2@shopmee.vn','$2y$12$HfLSCxQAW8tCw.xn7UyzVeehnTESVIfPrZDP68CyClY8BoeLpbjeK','0902222222','seller','active','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),('8e8a132b-95d9-4490-8d23-0fb10e39c807','Nguyß╗àn Minh Kh├┤i','seller1@shopmee.vn','$2y$12$HfLSCxQAW8tCw.xn7UyzVeehnTESVIfPrZDP68CyClY8BoeLpbjeK','0901111111','seller','active','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-19 12:01:14
