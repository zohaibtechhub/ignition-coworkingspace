START TRANSACTION;

-- --------------------------------------------------------
-- 1. FCM Token Storage for Users Table
-- --------------------------------------------------------
ALTER TABLE `users` 
  ADD COLUMN `fcm_token` TEXT DEFAULT NULL AFTER `is_blocked`,
  ADD COLUMN `fcm_updated_at` DATETIME DEFAULT NULL AFTER `fcm_token`,
  ADD INDEX `idx_users_fcm_token` (`fcm_token`(191));

-- --------------------------------------------------------
-- 2. FCM Token Storage for Staff Accounts Table
-- --------------------------------------------------------
ALTER TABLE `staff_accounts` 
  ADD COLUMN `fcm_token` TEXT DEFAULT NULL AFTER `is_disabled`,
  ADD COLUMN `fcm_updated_at` DATETIME DEFAULT NULL AFTER `fcm_token`,
  ADD INDEX `idx_staff_accounts_fcm_token` (`fcm_token`(191));

-- --------------------------------------------------------
-- 3. Update Staff Role ENUM (Include office_boy)
-- --------------------------------------------------------
ALTER TABLE `staff_accounts` 
  MODIFY COLUMN `role` ENUM('super_admin', 'manager', 'office_boy') NOT NULL;

-- --------------------------------------------------------
-- 4. System Settings: Price per Extra Booking
-- --------------------------------------------------------
ALTER TABLE `system_settings` 
  ADD COLUMN `extra_booking_price` DECIMAL(10,2) NOT NULL DEFAULT 0.00 AFTER `max_bookings_per_user_month`;

-- --------------------------------------------------------
-- 5. Bookings Table Extensions (Status Enum, Extra Flag & Pricing)
-- --------------------------------------------------------
ALTER TABLE `bookings` 
  MODIFY COLUMN `status` ENUM('pending', 'approved', 'rejected', 'cancelled', 'requested_more') NOT NULL DEFAULT 'pending',
  ADD COLUMN `is_extra_booking` TINYINT(1) NOT NULL DEFAULT 0 AFTER `status`,
  ADD COLUMN `price` DECIMAL(10,2) NOT NULL DEFAULT 0.00 AFTER `is_extra_booking`;

COMMIT;