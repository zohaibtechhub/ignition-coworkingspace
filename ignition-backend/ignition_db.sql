-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Jun 02, 2026 at 03:12 PM
-- Server version: 10.4.28-MariaDB
-- PHP Version: 8.2.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `ignition_hrmmain`
--

-- --------------------------------------------------------

--
-- Table structure for table `bookings`
--

CREATE TABLE `bookings` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `branch_id` bigint(20) UNSIGNED NOT NULL,
  `booking_date` date NOT NULL,
  `start_time` time NOT NULL,
  `end_time` time NOT NULL,
  `status` enum('pending','approved','rejected','cancelled') NOT NULL DEFAULT 'pending',
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `visitor_name` varchar(120) DEFAULT NULL,
  `visitor_email` varchar(190) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `bookings`
--

INSERT INTO `bookings` (`id`, `branch_id`, `booking_date`, `start_time`, `end_time`, `status`, `user_id`, `visitor_name`, `visitor_email`, `created_at`, `updated_at`) VALUES
(1, 1, '2026-05-08', '09:00:00', '10:00:00', 'cancelled', NULL, 'Walk-in Guest', 'guest@example.com', '2026-05-08 20:51:14', '2026-05-08 20:53:00'),
(2, 1, '2026-05-08', '10:00:00', '11:00:00', 'cancelled', NULL, 'Pending Guest', 'pending@example.com', '2026-05-08 20:51:14', '2026-05-08 20:52:58'),
(3, 2, '2026-05-09', '10:00:00', '11:00:00', 'cancelled', 2, NULL, NULL, '2026-05-08 20:52:32', '2026-05-08 20:52:53'),
(4, 2, '2026-05-08', '09:00:00', '10:00:00', 'approved', 2, NULL, NULL, '2026-05-08 20:53:18', '2026-05-08 20:53:24'),
(5, 2, '2026-05-08', '13:00:00', '14:00:00', 'approved', 1, NULL, NULL, '2026-05-08 20:53:43', '2026-05-08 20:53:46'),
(6, 2, '2026-05-08', '23:00:00', '00:00:00', 'approved', 1, NULL, NULL, '2026-05-08 20:53:56', '2026-05-08 20:54:01'),
(7, 2, '2026-05-09', '17:00:00', '18:00:00', 'approved', 2, NULL, NULL, '2026-05-08 20:54:15', '2026-05-08 20:54:18'),
(8, 2, '2026-05-11', '19:00:00', '20:00:00', 'cancelled', NULL, 'hsjsjw', 'khanzohaib3231@gmail.com', '2026-05-09 17:03:43', '2026-05-09 17:04:44'),
(9, 2, '2026-05-09', '23:00:00', '00:00:00', 'approved', 3, NULL, NULL, '2026-05-09 22:43:03', '2026-05-09 22:43:51'),
(10, 2, '2026-05-10', '09:00:00', '10:00:00', 'approved', 3, NULL, NULL, '2026-05-09 22:43:15', '2026-05-09 22:43:49'),
(11, 2, '2026-05-10', '13:00:00', '14:00:00', 'approved', 3, NULL, NULL, '2026-05-09 22:43:18', '2026-05-09 22:43:47'),
(12, 2, '2026-05-10', '16:00:00', '17:00:00', 'approved', 3, NULL, NULL, '2026-05-09 22:43:21', '2026-05-09 22:43:44'),
(13, 2, '2026-05-10', '17:00:00', '18:00:00', 'approved', 3, NULL, NULL, '2026-05-09 22:43:23', '2026-05-09 22:43:42'),
(14, 2, '2026-05-11', '09:00:00', '10:00:00', 'cancelled', 3, NULL, NULL, '2026-05-09 22:52:52', '2026-05-09 22:53:05'),
(15, 2, '2026-05-10', '11:00:00', '12:00:00', 'approved', 3, NULL, NULL, '2026-05-09 23:04:42', '2026-05-09 23:05:07'),
(16, 2, '2026-05-10', '19:00:00', '20:00:00', 'cancelled', 3, NULL, NULL, '2026-05-09 23:06:21', '2026-05-09 23:06:27'),
(18, 2, '2026-05-12', '10:00:00', '11:00:00', 'approved', 3, NULL, NULL, '2026-05-11 17:22:04', '2026-05-11 17:22:25'),
(19, 2, '2026-05-19', '16:00:00', '17:00:00', 'approved', 3, NULL, NULL, '2026-05-11 17:23:23', '2026-05-11 17:23:37'),
(20, 2, '2026-05-11', '18:00:00', '19:00:00', 'pending', 3, NULL, NULL, '2026-05-11 17:31:10', '2026-05-11 17:45:28'),
(27, 2, '2026-05-20', '20:00:00', '21:00:00', 'pending', 3, NULL, NULL, '2026-05-20 19:57:39', '2026-05-20 19:57:39');

-- --------------------------------------------------------

--
-- Table structure for table `branches`
--

CREATE TABLE `branches` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(120) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `branches`
--

INSERT INTO `branches` (`id`, `name`, `created_at`, `updated_at`) VALUES
(1, 'Bahria Orchard', '2026-05-08 20:21:02', '2026-05-08 20:23:03'),
(2, 'Johar Town', '2026-05-08 20:21:02', '2026-05-08 20:22:33');

-- --------------------------------------------------------

--
-- Table structure for table `staff_accounts`
--

CREATE TABLE `staff_accounts` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `full_name` varchar(120) NOT NULL,
  `email` varchar(190) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('super_admin','manager') NOT NULL,
  `is_disabled` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `staff_accounts`
--

INSERT INTO `staff_accounts` (`id`, `full_name`, `email`, `password_hash`, `role`, `is_disabled`, `created_at`, `updated_at`) VALUES
(1, 'Super Admin', 'admin@ignition.local', '$2a$12$s3sh0wtrK5bM3cgFE6h/MeWQAIqUNx08Zh7GGVrDIuBFg7YUGeo0u', 'super_admin', 0, '2026-05-08 19:49:55', '2026-05-08 19:49:55'),
(2, 'Default Manager', 'manager@ignition.local', '$2a$12$s3sh0wtrK5bM3cgFE6h/MeWQAIqUNx08Zh7GGVrDIuBFg7YUGeo0u', 'manager', 0, '2026-05-08 19:49:55', '2026-05-08 20:09:36');

-- --------------------------------------------------------

--
-- Table structure for table `system_settings`
--

CREATE TABLE `system_settings` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `max_booking_hours` smallint(5) UNSIGNED NOT NULL DEFAULT 4,
  `max_bookings_per_user_month` smallint(5) UNSIGNED NOT NULL DEFAULT 3,
  `default_opens_at` time NOT NULL DEFAULT '09:00:00',
  `default_closes_at` time NOT NULL DEFAULT '18:00:00',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `system_settings`
--

INSERT INTO `system_settings` (`id`, `max_booking_hours`, `max_bookings_per_user_month`, `default_opens_at`, `default_closes_at`, `created_at`, `updated_at`) VALUES
(1, 1, 10, '09:00:00', '00:00:00', '2026-05-08 20:24:47', '2026-05-09 23:16:12');

-- --------------------------------------------------------

--
-- Table structure for table `system_setting_working_days`
--

CREATE TABLE `system_setting_working_days` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `system_settings_id` bigint(20) UNSIGNED NOT NULL,
  `weekday` tinyint(3) UNSIGNED NOT NULL,
  `is_open` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `system_setting_working_days`
--

INSERT INTO `system_setting_working_days` (`id`, `system_settings_id`, `weekday`, `is_open`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 1, '2026-05-08 20:30:36', '2026-05-08 20:30:36'),
(2, 1, 3, 1, '2026-05-08 20:30:36', '2026-05-08 20:30:36'),
(3, 1, 2, 1, '2026-05-08 20:30:36', '2026-05-08 20:30:36'),
(4, 1, 4, 1, '2026-05-08 20:30:36', '2026-05-08 20:30:36'),
(5, 1, 5, 1, '2026-05-08 20:30:36', '2026-05-08 20:30:36'),
(6, 1, 6, 1, '2026-05-08 20:30:36', '2026-05-08 20:30:36'),
(7, 1, 7, 0, '2026-05-08 20:30:36', '2026-05-08 20:30:36');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `full_name` varchar(120) NOT NULL,
  `email` varchar(190) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `branch_id` bigint(20) UNSIGNED DEFAULT NULL,
  `is_blocked` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `full_name`, `email`, `password_hash`, `branch_id`, `is_blocked`, `created_at`, `updated_at`) VALUES
(1, 'Demo User', 'user@ignition.local', '$2a$12$s3sh0wtrK5bM3cgFE6h/MeWQAIqUNx08Zh7GGVrDIuBFg7YUGeo0u', 2, 0, '2026-05-08 20:32:56', '2026-05-08 21:12:49'),
(2, 'User', 'blocked@ignition.local', '$2a$12$s3sh0wtrK5bM3cgFE6h/MeWQAIqUNx08Zh7GGVrDIuBFg7YUGeo0u', 2, 0, '2026-05-08 20:32:56', '2026-05-08 20:37:08'),
(3, 'Muhammad Zohaib', 'zohaib@gmail.com', '$2b$12$wKz5.kEWWCAeFkh8L4LDquEopZ57oQbIkBOaVEpS0vHKXyr/EiLUi', 2, 0, '2026-05-09 22:38:24', '2026-05-09 22:38:24');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `bookings`
--
ALTER TABLE `bookings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_bookings_branch_slot` (`branch_id`,`booking_date`,`start_time`),
  ADD KEY `idx_bookings_user_id` (`user_id`),
  ADD KEY `idx_bookings_status` (`status`);

--
-- Indexes for table `branches`
--
ALTER TABLE `branches`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_branches_name` (`name`);

--
-- Indexes for table `staff_accounts`
--
ALTER TABLE `staff_accounts`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_staff_accounts_email` (`email`),
  ADD KEY `idx_staff_accounts_role` (`role`),
  ADD KEY `idx_staff_accounts_disabled` (`is_disabled`);

--
-- Indexes for table `system_settings`
--
ALTER TABLE `system_settings`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `system_setting_working_days`
--
ALTER TABLE `system_setting_working_days`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_system_setting_weekday` (`system_settings_id`,`weekday`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_users_email` (`email`),
  ADD KEY `idx_users_branch_id` (`branch_id`),
  ADD KEY `idx_users_is_blocked` (`is_blocked`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `bookings`
--
ALTER TABLE `bookings`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `branches`
--
ALTER TABLE `branches`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `staff_accounts`
--
ALTER TABLE `staff_accounts`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `system_settings`
--
ALTER TABLE `system_settings`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `system_setting_working_days`
--
ALTER TABLE `system_setting_working_days`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `bookings`
--
ALTER TABLE `bookings`
  ADD CONSTRAINT `fk_bookings_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_bookings_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `system_setting_working_days`
--
ALTER TABLE `system_setting_working_days`
  ADD CONSTRAINT `fk_system_setting_working_days_settings` FOREIGN KEY (`system_settings_id`) REFERENCES `system_settings` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `users`
--
ALTER TABLE `users`
  ADD CONSTRAINT `fk_users_branch` FOREIGN KEY (`branch_id`) REFERENCES `branches` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
