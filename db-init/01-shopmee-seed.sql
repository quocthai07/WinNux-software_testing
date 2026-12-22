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
INSERT INTO `cart_items` VALUES (1,1,1,'Giao giờ hành chính',2),(2,1,10,NULL,1),(3,2,13,NULL,1);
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
INSERT INTO `categories` VALUES (1,'Điện thoại & Phụ kiện','2026-12-19 18:32:57','2026-12-19 18:32:57'),(2,'Laptop & Văn phòng','2026-12-19 18:32:57','2026-12-19 18:32:57'),(3,'Thời trang Nam','2026-12-19 18:32:57','2026-12-19 18:32:57'),(4,'Thời trang Nữ','2026-12-19 18:32:57','2026-12-19 18:32:57'),(5,'Đồ gia dụng thông minh','2026-12-19 18:32:57','2026-12-19 18:32:57');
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
INSERT INTO `order_items` VALUES (1,1,1,'Màu Đen',1,590000.00),(2,2,6,'Red Switch',1,1250000.00),(3,3,10,'Size M - Trắng',2,150000.00),(4,4,16,'Xanh Navy',1,210000.00),(5,5,15,'Màu Kem',3,110000.00),(6,6,1,'Màu Đen',1,590000.00),(7,7,6,'Red Switch',1,1250000.00);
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
INSERT INTO `orders` VALUES (1,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f',1,590000.00,'Đơn hàng mẫu trạng thái pending','2026-12-14 18:32:57','2026-12-19 18:32:57',NULL,'pending','pending','cash_on_delivery'),(2,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f',1,1250000.00,'Đơn hàng mẫu trạng thái confirmed','2026-12-15 18:32:57','2026-12-19 18:32:57',NULL,'confirmed','pending','cash_on_delivery'),(3,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f',1,300000.00,'Đơn hàng mẫu trạng thái shipping','2026-12-16 18:32:57','2026-12-19 18:32:57',NULL,'shipping','pending','cash_on_delivery'),(4,'6079dfca-6efc-40e1-a190-bcfe11e2fd1d',3,210000.00,'Đơn hàng mẫu trạng thái delivered','2026-12-17 18:32:57','2026-12-19 18:32:57',NULL,'delivered','paid','cash_on_delivery'),(5,'6079dfca-6efc-40e1-a190-bcfe11e2fd1d',3,330000.00,'Đơn hàng mẫu trạng thái cancelled','2026-12-18 18:32:57','2026-12-19 18:32:57',NULL,'cancelled','pending','cash_on_delivery'),(6,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f',1,590000.00,'Đơn hàng mẫu trạng thái returned','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL,'returned','pending','cash_on_delivery'),(7,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f',1,1250000.00,'Đơn hàng mẫu trạng thái failed','2026-12-20 18:32:57','2026-12-19 18:32:57',NULL,'failed','pending','cash_on_delivery');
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
INSERT INTO `product_reviews` VALUES (1,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f',1,1,'Màu Đen',5,'Sản phẩm đẹp, đóng gói cẩn thận, giao hàng rất nhanh!',NULL,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(2,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f',2,4,'Red Switch',4,'Đúng mô tả, chất lượng ổn trong tầm giá.',NULL,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(3,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f',3,7,'Size M - Trắng',5,'Hài lòng, sẽ ủng hộ shop lần sau.',NULL,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(4,'6079dfca-6efc-40e1-a190-bcfe11e2fd1d',4,11,'Xanh Navy',4,'Chất lượng tốt, nhân viên tư vấn nhiệt tình.',NULL,'2026-12-19 18:32:57','2026-12-19 18:32:57');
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
INSERT INTO `product_variants` VALUES (1,1,'TN-PRO-DEN','Màu Đen',590000.00,50,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(2,1,'TN-PRO-TRANG','Màu Trắng',590000.00,5,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(3,2,'CAP-100W-2M','Đen 2m',120000.00,120,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(4,3,'SDP-20K-XAM','Xám Bạc',450000.00,0,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(5,3,'SDP-20K-DEN','Đen Nhám',450000.00,1,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(6,4,'BP-75-RED','Red Switch',1250000.00,30,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(7,4,'BP-75-BROWN','Brown Switch',1290000.00,15,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(8,5,'CHUOT-SIL-DEN','Đen',320000.00,99,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(9,6,'GD-NHOM-BAC','Màu Bạc',185000.00,40,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(10,7,'AT-NAM-M','Size M - Trắng',150000.00,60,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(11,7,'AT-NAM-L','Size L - Đen',150000.00,45,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(12,8,'QJ-NAM-30','Size 30 - Xanh đậm',420000.00,25,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(13,9,'SM-NU-S','Size S - Kem',280000.00,35,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(14,9,'SM-NU-M','Size M - Xanh',280000.00,20,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(15,10,'TOTE-KEM','Màu Kem',110000.00,80,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(16,11,'BGN-500-XANH','Xanh Navy',210000.00,40,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(17,11,'BGN-500-HONG','Hồng Pastel',210000.00,12,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(18,12,'DEN-LED-TRANG','Trắng 10W',260000.00,18,'2026-12-19 18:32:57','2026-12-19 18:32:57');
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
INSERT INTO `products` VALUES (1,1,1,'Tai nghe Bluetooth ShopMee Pro','Chống ồn chủ động ANC, pin 30 giờ, sạc nhanh Type-C.','active','Đã kiểm duyệt cho bộ dữ liệu kiểm thử','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(2,1,1,'Cáp sạc nhanh Type-C 100W 2m','Dây bọc dù siêu bền, hỗ trợ sạc nhanh PD 100W.','active','Đã kiểm duyệt cho bộ dữ liệu kiểm thử','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(3,1,1,'Sạc dự phòng 20000mAh Slim','Dung lượng lớn 20000mAh, hiển thị LED phần trăm pin.','active','Đã kiểm duyệt cho bộ dữ liệu kiểm thử','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(4,1,2,'Bàn phím cơ không dây 75%','Switch êm ái, hỗ trợ 3 chế độ kết nối Bluetooth/2.4G/USB.','active','Đã kiểm duyệt cho bộ dữ liệu kiểm thử','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(5,1,2,'Chuột công thái học Silent','Nhấn không tiếng ồn, DPI điều chỉnh 800-3200.','active','Đã kiểm duyệt cho bộ dữ liệu kiểm thử','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(6,1,2,'Giá đỡ Laptop hợp kim nhôm','Gấp gọn tiện lợi, 6 nấc điều chỉnh độ cao chống mỏi cổ.','active','Đã kiểm duyệt cho bộ dữ liệu kiểm thử','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(7,2,3,'Áo thun Cotton Basic Nam','Chất liệu 100% cotton thoáng mát, co giãn 4 chiều.','active','Đã kiểm duyệt cho bộ dữ liệu kiểm thử','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(8,2,3,'Quần Jean Slimfit Nam','Form dáng gọn gàng, vải denim ít phai màu.','active','Đã kiểm duyệt cho bộ dữ liệu kiểm thử','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(9,2,4,'Áo sơ mi Linen Nữ công sở','Chất vải linen mềm mại, thấm hút mồ hôi tốt.','active','Đã kiểm duyệt cho bộ dữ liệu kiểm thử','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(10,2,4,'Túi Tote Canvas in chữ','Đựng vừa laptop 15.6 inch, có khóa kéo chắc chắn.','active','Đã kiểm duyệt cho bộ dữ liệu kiểm thử','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(11,1,5,'Bình giữ nhiệt Inox 304 500ml','Giữ nóng 8 giờ, giữ lạnh 12 giờ, nắp chống rò rỉ.','active','Đã kiểm duyệt cho bộ dữ liệu kiểm thử','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(12,1,5,'Đèn bàn học chống cận LED','3 chế độ ánh sáng, điều chỉnh cảm ứng, tiết kiệm điện.','active','Đã kiểm duyệt cho bộ dữ liệu kiểm thử','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL);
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
INSERT INTO `shops` VALUES (1,'8e8a132b-95d9-4490-8d23-0fb10e39c807','ShopMee Tech Official','Chuyên điện thoại, laptop và phụ kiện công nghệ chính hãng.','products/sp1.jpg','active','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(2,'898f7c10-b1fa-428b-bdab-3c1f24631069','ShopMee Fashion Store','Thời trang nam nữ trẻ trung, năng động cho sinh viên.','products/sp7.jpg','active','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),(3,'898f7c10-b1fa-428b-bdab-3c1f24631069','ShopMee Gia Dụng Mới','Cửa hàng gia dụng thông minh đang chờ duyệt.','products/sp11.jpg','pending','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL);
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
INSERT INTO `user_addresses` VALUES (1,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f','Nguyễn Văn An','0911111111','TP. Hồ Chí Minh','Quận 5','Phường 4','280 An Dương Vương',1,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(2,'7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f','Nguyễn Văn An (Công ty)','0911111112','TP. Hồ Chí Minh','Quận 1','Phường Bến Nghé','15 Lê Lợi',0,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(3,'6079dfca-6efc-40e1-a190-bcfe11e2fd1d','Trần Thị Bình','0922222222','TP. Hồ Chí Minh','Quận Bình Thạnh','Phường 25','72 Điện Biên Phủ',1,'2026-12-19 18:32:57','2026-12-19 18:32:57'),(4,'05e793f9-eff4-4bf4-987b-bc3adab05cf2','Lê Minh Châu','0933333333','TP. Hồ Chí Minh','TP. Thủ Đức','Phường Linh Trung','100 Võ Văn Ngân',1,'2026-12-19 18:32:57','2026-12-19 18:32:57');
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
INSERT INTO `users` VALUES ('01a28e13-7084-72b3-ae9a-2b32b456fea5','Administrator','admin@admin.com','$2y$12$fUJvyIdi6MgmflDFD9veRuBiHBcX70EuDG9APXpMiX8Uz24JIzb0i','0987654321','admin','active','2026-12-19 18:32:48','2026-12-19 18:32:48',NULL),('05e793f9-eff4-4bf4-987b-bc3adab05cf2','Lê Minh Châu','khach3@shopmee.vn','$2y$12$HfLSCxQAW8tCw.xn7UyzVeehnTESVIfPrZDP68CyClY8BoeLpbjeK','0933333333','buyer','active','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),('6079dfca-6efc-40e1-a190-bcfe11e2fd1d','Trần Thị Bình','khach2@shopmee.vn','$2y$12$HfLSCxQAW8tCw.xn7UyzVeehnTESVIfPrZDP68CyClY8BoeLpbjeK','0922222222','buyer','active','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),('7477e0af-9e8d-4ec7-a1b1-8f5e98066a3f','Nguyễn Văn An','khach1@shopmee.vn','$2y$12$HfLSCxQAW8tCw.xn7UyzVeehnTESVIfPrZDP68CyClY8BoeLpbjeK','0911111111','buyer','active','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),('898f7c10-b1fa-428b-bdab-3c1f24631069','Phạm Thu Hà','seller2@shopmee.vn','$2y$12$HfLSCxQAW8tCw.xn7UyzVeehnTESVIfPrZDP68CyClY8BoeLpbjeK','0902222222','seller','active','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL),('8e8a132b-95d9-4490-8d23-0fb10e39c807','Nguyễn Minh Khôi','seller1@shopmee.vn','$2y$12$HfLSCxQAW8tCw.xn7UyzVeehnTESVIfPrZDP68CyClY8BoeLpbjeK','0901111111','seller','active','2026-12-19 18:32:57','2026-12-19 18:32:57',NULL);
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
