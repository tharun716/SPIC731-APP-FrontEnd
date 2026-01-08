-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Jan 08, 2026 at 07:04 AM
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
-- Database: `milkbulz`
--

-- --------------------------------------------------------

--
-- Table structure for table `buyers`
--

CREATE TABLE `buyers` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL COMMENT 'Which vendor owns this buyer',
  `buyer_code` varchar(20) DEFAULT NULL COMMENT 'B001, B002...',
  `name` varchar(100) NOT NULL,
  `business_type` varchar(50) NOT NULL COMMENT 'HOTEL, PG, HOSTEL, RESTAURANT, HOME, CAFE, JUICE_SHOP, FACTORY',
  `mobile` varchar(15) DEFAULT NULL,
  `address` varchar(200) DEFAULT NULL,
  `gst_no` varchar(20) DEFAULT NULL,
  `selling_rate` float DEFAULT 0 COMMENT 'Fixed rate per litre for this buyer',
  `credit_limit` float DEFAULT 0 COMMENT 'Max credit allowed',
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `buyers`
--

INSERT INTO `buyers` (`id`, `user_id`, `buyer_code`, `name`, `business_type`, `mobile`, `address`, `gst_no`, `selling_rate`, `credit_limit`, `status`, `created_at`, `updated_at`) VALUES
(1, 11, 'B001', 'BhaiHotel', 'Hotel', '9988877776', '', NULL, 50, 0, 'active', '2026-01-02 10:22:33', '2026-01-02 10:22:33'),
(2, 11, 'B002', 'Mavya', 'Hotel', '7993405952', '', NULL, 70, 0, 'active', '2026-01-03 03:10:36', '2026-01-03 03:10:36');

-- --------------------------------------------------------

--
-- Table structure for table `expenses`
--

CREATE TABLE `expenses` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `category` varchar(50) NOT NULL DEFAULT 'other',
  `title` varchar(100) NOT NULL,
  `amount` float NOT NULL,
  `date` date NOT NULL,
  `payment_mode` enum('cash','upi','bank_transfer','cheque') DEFAULT 'cash',
  `notes` varchar(300) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `expenses`
--

INSERT INTO `expenses` (`id`, `user_id`, `category`, `title`, `amount`, `date`, `payment_mode`, `notes`, `created_at`) VALUES
(1, 12, 'transport', 'Test', 100, '2026-01-05', 'cash', '', '2026-01-05 03:52:43'),
(2, 12, 'transport', 'Test2', 200, '2026-01-05', 'cash', '', '2026-01-05 03:56:34'),
(3, 12, 'transport', 'Test3', 300, '2026-01-05', 'cash', '', '2026-01-05 03:57:28'),
(4, 12, 'Transportation', 'Transportation', 35, '2026-01-05', 'cash', 'Nvcn', '2026-01-05 04:24:13'),
(5, 11, 'Transportation', 'Transportation', 34345, '2026-01-05', 'cash', 'Ghn', '2026-01-05 04:25:58'),
(6, 11, 'Transportation', 'Transportation', 244, '2026-01-07', 'cash', 'Bf h', '2026-01-07 05:43:45');

-- --------------------------------------------------------

--
-- Table structure for table `farmers`
--

CREATE TABLE `farmers` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL COMMENT 'Which vendor owns this farmer',
  `farmer_code` varchar(20) DEFAULT NULL COMMENT 'F001, F002...',
  `name` varchar(100) NOT NULL,
  `mobile` varchar(15) DEFAULT NULL,
  `address` varchar(200) DEFAULT NULL,
  `village` varchar(100) DEFAULT NULL,
  `bank_name` varchar(100) DEFAULT NULL,
  `bank_account_no` varchar(50) DEFAULT NULL,
  `ifsc_code` varchar(20) DEFAULT NULL,
  `aadhar_no` varchar(12) DEFAULT NULL,
  `photo` varchar(255) DEFAULT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `farmers`
--

INSERT INTO `farmers` (`id`, `user_id`, `farmer_code`, `name`, `mobile`, `address`, `village`, `bank_name`, `bank_account_no`, `ifsc_code`, `aadhar_no`, `photo`, `status`, `created_at`, `updated_at`) VALUES
(1, 11, 'F001', 'Kaladhar', '765432190', '', 'Kurnool', '', '', '', '', NULL, 'active', '2026-01-02 10:06:29', '2026-01-02 10:06:29');

-- --------------------------------------------------------

--
-- Table structure for table `milk_collection`
--

CREATE TABLE `milk_collection` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `farmer_id` int(11) NOT NULL,
  `date` date NOT NULL,
  `shift` enum('morning','evening') DEFAULT 'morning',
  `litres` float NOT NULL COMMENT 'Quantity collected',
  `fat` float DEFAULT NULL COMMENT 'FAT % from quality test',
  `snf` float DEFAULT NULL COMMENT 'SNF % from quality test',
  `clr` float DEFAULT NULL COMMENT 'CLR reading',
  `rate` float NOT NULL COMMENT 'Rate calculated based on quality',
  `amount` float NOT NULL COMMENT 'litres × rate',
  `milk_type` enum('cow','buffalo','mixed') DEFAULT 'mixed',
  `quality_grade` enum('A','B','C') DEFAULT NULL,
  `payment_status` enum('pending','paid') DEFAULT 'pending' COMMENT 'Simple toggle',
  `paid_date` date DEFAULT NULL COMMENT 'When payment was made to farmer',
  `notes` varchar(300) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `milk_collection`
--

INSERT INTO `milk_collection` (`id`, `user_id`, `farmer_id`, `date`, `shift`, `litres`, `fat`, `snf`, `clr`, `rate`, `amount`, `milk_type`, `quality_grade`, `payment_status`, `paid_date`, `notes`, `created_at`, `updated_at`) VALUES
(1, 11, 1, '2026-01-02', 'morning', 10, 2.3, 5.9, NULL, 51.5, 515, 'mixed', NULL, 'paid', '2026-01-03', '', '2026-01-02 10:07:30', '2026-01-03 06:56:49'),
(2, 11, 1, '2026-01-03', 'morning', 40, 7, 5, NULL, 90, 3600, 'mixed', NULL, 'paid', '2026-01-03', '', '2026-01-03 04:11:27', '2026-01-03 06:56:49'),
(3, 11, 1, '2026-01-05', 'morning', 444, 5, 4, NULL, 47, 20868, 'mixed', NULL, 'paid', '2026-01-07', '', '2026-01-05 04:54:10', '2026-01-07 05:42:03'),
(5, 11, 1, '2026-01-07', 'morning', 123, 3, 6, NULL, 57, 7011, 'mixed', NULL, 'paid', '2026-01-07', '', '2026-01-07 05:43:21', '2026-01-07 05:44:06');

-- --------------------------------------------------------

--
-- Table structure for table `milk_stock`
--

CREATE TABLE `milk_stock` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `date` date NOT NULL,
  `opening_stock` float DEFAULT 0 COMMENT 'Milk at start of day',
  `collected` float DEFAULT 0 COMMENT 'Total collected today (+)',
  `sold` float DEFAULT 0 COMMENT 'Total sold today (-)',
  `closing_stock` float DEFAULT 0 COMMENT 'opening + collected - sold',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `password_resets`
--

CREATE TABLE `password_resets` (
  `id` int(11) NOT NULL,
  `email` varchar(100) NOT NULL,
  `otp` varchar(6) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `expires_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `password_resets`
--

INSERT INTO `password_resets` (`id`, `email`, `otp`, `created_at`, `expires_at`) VALUES
(18, 'navya@gmail.com', '345036', '2026-01-07 05:45:59', '2026-01-07 01:30:59');

-- --------------------------------------------------------

--
-- Table structure for table `rate_chart`
--

CREATE TABLE `rate_chart` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `milk_type` enum('cow','buffalo','mixed') DEFAULT 'mixed',
  `fat_from` float NOT NULL,
  `fat_to` float NOT NULL,
  `snf_from` float DEFAULT NULL,
  `snf_to` float DEFAULT NULL,
  `rate` float NOT NULL COMMENT 'Rate for this quality range',
  `effective_from` date NOT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `rate_chart`
--

INSERT INTO `rate_chart` (`id`, `user_id`, `milk_type`, `fat_from`, `fat_to`, `snf_from`, `snf_to`, `rate`, `effective_from`, `status`, `created_at`) VALUES
(1, 1, 'cow', 3, 3.5, 8, 8.5, 40, '2025-01-01', 'active', '2025-12-31 03:32:41'),
(2, 1, 'cow', 3.5, 4, 8, 8.5, 44, '2025-01-01', 'active', '2025-12-31 03:32:41'),
(3, 1, 'buffalo', 4, 4.5, 8.5, 9, 48, '2025-01-01', 'active', '2025-12-31 03:32:41'),
(4, 1, 'buffalo', 4.5, 5, 8.5, 9, 52, '2025-01-01', 'active', '2025-12-31 03:32:41');

-- --------------------------------------------------------

--
-- Table structure for table `sales`
--

CREATE TABLE `sales` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `buyer_id` int(11) NOT NULL,
  `date` date NOT NULL,
  `shift` enum('morning','evening') DEFAULT 'morning',
  `litres` float NOT NULL COMMENT 'Quantity sold',
  `rate` float NOT NULL COMMENT 'Fixed rate from buyer record',
  `amount` float NOT NULL COMMENT 'litres × rate',
  `milk_type` enum('cow','buffalo','mixed') DEFAULT 'mixed',
  `payment_status` enum('pending','paid') DEFAULT 'pending' COMMENT 'Simple toggle',
  `paid_date` date DEFAULT NULL COMMENT 'When buyer paid',
  `notes` varchar(300) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `sales`
--

INSERT INTO `sales` (`id`, `user_id`, `buyer_id`, `date`, `shift`, `litres`, `rate`, `amount`, `milk_type`, `payment_status`, `paid_date`, `notes`, `created_at`, `updated_at`) VALUES
(1, 11, 2, '2026-01-03', 'morning', 60, 70, 4200, 'mixed', 'paid', '2026-01-03', '', '2026-01-03 03:11:01', '2026-01-03 07:10:20'),
(2, 11, 1, '2026-01-03', 'morning', 100, 50, 5000, 'mixed', 'paid', '2026-01-03', '', '2026-01-03 08:59:06', '2026-01-03 08:59:31'),
(3, 11, 2, '2026-01-03', 'morning', 30, 50, 1500, 'mixed', 'paid', '2026-01-03', '', '2026-01-03 08:59:55', '2026-01-03 09:00:14'),
(4, 11, 2, '2026-01-05', 'morning', 56, 70, 3920, 'mixed', 'paid', '2026-01-07', '', '2026-01-05 05:24:48', '2026-01-07 05:42:11'),
(5, 11, 2, '2026-01-07', 'morning', 324, 70, 22680, 'mixed', 'paid', '2026-01-07', '', '2026-01-07 05:43:34', '2026-01-07 05:44:12');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `mobile` varchar(15) NOT NULL COMMENT 'Login mobile (unique)',
  `password` varchar(255) NOT NULL,
  `business_name` varchar(100) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `photo` varchar(255) DEFAULT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `mobile`, `password`, `business_name`, `email`, `photo`, `status`, `created_at`, `updated_at`) VALUES
(1, 'Ramesh Kumar', '9876543210', 'password123', 'Ramesh Dairy', NULL, NULL, 'active', '2025-12-31 03:32:41', '2025-12-31 03:32:41'),
(2, 'Tharun', '', 'Tharun', 'milk', 'Tharun@gmail.com', NULL, 'active', '2026-01-02 06:50:50', '2026-01-02 06:50:50'),
(9, 'Test', '1234567890', '123456', 'TestBiz', 'test999@test.com', NULL, 'active', '2026-01-02 09:57:47', '2026-01-02 09:57:47'),
(10, 'Maya5', '9876543215', '123456', 'Kodur', 'maya5@gmail.com', NULL, 'active', '2026-01-02 09:58:38', '2026-01-02 09:58:38'),
(11, 'Mavya', '7993405952', 'Tharun@1234', 'gasyt', 'navya@gmail.com', 'user_11_1767764675.jpg', 'active', '2026-01-02 10:00:45', '2026-01-07 05:45:34'),
(12, 'Tharun', '7993405954', 'Mavya@04', 'Kadapa', 'reddytharun716@gmail.com', NULL, 'active', '2026-01-03 06:39:08', '2026-01-05 04:42:34');

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_buyer_ledger`
-- (See below for the actual view)
--
CREATE TABLE `v_buyer_ledger` (
`buyer_id` int(11)
,`user_id` int(11)
,`buyer_code` varchar(20)
,`buyer_name` varchar(100)
,`business_type` varchar(50)
,`mobile` varchar(15)
,`selling_rate` float
,`total_sales` bigint(21)
,`total_litres` double
,`total_amount` double
,`received_amount` double
,`pending_amount` double
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_current_stock`
-- (See below for the actual view)
--
CREATE TABLE `v_current_stock` (
`user_id` int(11)
,`total_collected` double
,`total_sold` double
,`current_stock` double
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_daily_summary`
-- (See below for the actual view)
--
CREATE TABLE `v_daily_summary` (
`user_id` int(11)
,`date` date
,`farmers_count` bigint(21)
,`collected_litres` double
,`collection_amount` double
,`avg_fat` double
,`avg_snf` double
,`buyers_count` bigint(21)
,`sold_litres` double
,`sales_amount` double
,`expenses_amount` double
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `v_farmer_ledger`
-- (See below for the actual view)
--
CREATE TABLE `v_farmer_ledger` (
`farmer_id` int(11)
,`user_id` int(11)
,`farmer_code` varchar(20)
,`farmer_name` varchar(100)
,`mobile` varchar(15)
,`village` varchar(100)
,`total_collections` bigint(21)
,`total_litres` double
,`total_amount` double
,`paid_amount` double
,`pending_amount` double
);

-- --------------------------------------------------------

--
-- Structure for view `v_buyer_ledger`
--
DROP TABLE IF EXISTS `v_buyer_ledger`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_buyer_ledger`  AS SELECT `b`.`id` AS `buyer_id`, `b`.`user_id` AS `user_id`, `b`.`buyer_code` AS `buyer_code`, `b`.`name` AS `buyer_name`, `b`.`business_type` AS `business_type`, `b`.`mobile` AS `mobile`, `b`.`selling_rate` AS `selling_rate`, count(`s`.`id`) AS `total_sales`, coalesce(sum(`s`.`litres`),0) AS `total_litres`, coalesce(sum(`s`.`amount`),0) AS `total_amount`, coalesce(sum(case when `s`.`payment_status` = 'paid' then `s`.`amount` else 0 end),0) AS `received_amount`, coalesce(sum(case when `s`.`payment_status` = 'pending' then `s`.`amount` else 0 end),0) AS `pending_amount` FROM (`buyers` `b` left join `sales` `s` on(`b`.`id` = `s`.`buyer_id`)) WHERE `b`.`status` = 'active' GROUP BY `b`.`id`, `b`.`user_id`, `b`.`buyer_code`, `b`.`name`, `b`.`business_type`, `b`.`mobile`, `b`.`selling_rate` ;

-- --------------------------------------------------------

--
-- Structure for view `v_current_stock`
--
DROP TABLE IF EXISTS `v_current_stock`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_current_stock`  AS SELECT `u`.`id` AS `user_id`, (select coalesce(sum(`milk_collection`.`litres`),0) from `milk_collection` where `milk_collection`.`user_id` = `u`.`id`) AS `total_collected`, (select coalesce(sum(`sales`.`litres`),0) from `sales` where `sales`.`user_id` = `u`.`id`) AS `total_sold`, (select coalesce(sum(`milk_collection`.`litres`),0) from `milk_collection` where `milk_collection`.`user_id` = `u`.`id`) - (select coalesce(sum(`sales`.`litres`),0) from `sales` where `sales`.`user_id` = `u`.`id`) AS `current_stock` FROM `users` AS `u` ;

-- --------------------------------------------------------

--
-- Structure for view `v_daily_summary`
--
DROP TABLE IF EXISTS `v_daily_summary`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_daily_summary`  AS SELECT `mc`.`user_id` AS `user_id`, `mc`.`date` AS `date`, count(distinct `mc`.`farmer_id`) AS `farmers_count`, sum(`mc`.`litres`) AS `collected_litres`, sum(`mc`.`amount`) AS `collection_amount`, avg(`mc`.`fat`) AS `avg_fat`, avg(`mc`.`snf`) AS `avg_snf`, (select count(distinct `s`.`buyer_id`) from `sales` `s` where `s`.`user_id` = `mc`.`user_id` and `s`.`date` = `mc`.`date`) AS `buyers_count`, (select sum(`s`.`litres`) from `sales` `s` where `s`.`user_id` = `mc`.`user_id` and `s`.`date` = `mc`.`date`) AS `sold_litres`, (select sum(`s`.`amount`) from `sales` `s` where `s`.`user_id` = `mc`.`user_id` and `s`.`date` = `mc`.`date`) AS `sales_amount`, (select sum(`e`.`amount`) from `expenses` `e` where `e`.`user_id` = `mc`.`user_id` and `e`.`date` = `mc`.`date`) AS `expenses_amount` FROM `milk_collection` AS `mc` GROUP BY `mc`.`user_id`, `mc`.`date` ;

-- --------------------------------------------------------

--
-- Structure for view `v_farmer_ledger`
--
DROP TABLE IF EXISTS `v_farmer_ledger`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_farmer_ledger`  AS SELECT `f`.`id` AS `farmer_id`, `f`.`user_id` AS `user_id`, `f`.`farmer_code` AS `farmer_code`, `f`.`name` AS `farmer_name`, `f`.`mobile` AS `mobile`, `f`.`village` AS `village`, count(`mc`.`id`) AS `total_collections`, coalesce(sum(`mc`.`litres`),0) AS `total_litres`, coalesce(sum(`mc`.`amount`),0) AS `total_amount`, coalesce(sum(case when `mc`.`payment_status` = 'paid' then `mc`.`amount` else 0 end),0) AS `paid_amount`, coalesce(sum(case when `mc`.`payment_status` = 'pending' then `mc`.`amount` else 0 end),0) AS `pending_amount` FROM (`farmers` `f` left join `milk_collection` `mc` on(`f`.`id` = `mc`.`farmer_id`)) WHERE `f`.`status` = 'active' GROUP BY `f`.`id`, `f`.`user_id`, `f`.`farmer_code`, `f`.`name`, `f`.`mobile`, `f`.`village` ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `buyers`
--
ALTER TABLE `buyers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_buyer_code` (`user_id`,`buyer_code`),
  ADD KEY `idx_buyer_user` (`user_id`),
  ADD KEY `idx_buyer_type` (`business_type`);

--
-- Indexes for table `expenses`
--
ALTER TABLE `expenses`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_expense_user` (`user_id`),
  ADD KEY `idx_expense_date` (`date`),
  ADD KEY `idx_expense_category` (`category`);

--
-- Indexes for table `farmers`
--
ALTER TABLE `farmers`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_farmer_code` (`user_id`,`farmer_code`),
  ADD KEY `idx_farmer_user` (`user_id`);

--
-- Indexes for table `milk_collection`
--
ALTER TABLE `milk_collection`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_collection` (`user_id`,`farmer_id`,`date`,`shift`),
  ADD KEY `idx_collection_farmer` (`farmer_id`),
  ADD KEY `idx_collection_date` (`date`),
  ADD KEY `idx_collection_status` (`payment_status`);

--
-- Indexes for table `milk_stock`
--
ALTER TABLE `milk_stock`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_stock_date` (`user_id`,`date`);

--
-- Indexes for table `password_resets`
--
ALTER TABLE `password_resets`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_reset_email` (`email`);

--
-- Indexes for table `rate_chart`
--
ALTER TABLE `rate_chart`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_rate_user` (`user_id`),
  ADD KEY `idx_rate_status` (`status`);

--
-- Indexes for table `sales`
--
ALTER TABLE `sales`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_sales_buyer` (`buyer_id`),
  ADD KEY `idx_sales_date` (`date`),
  ADD KEY `idx_sales_status` (`payment_status`),
  ADD KEY `fk_sales_user` (`user_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_mobile` (`mobile`),
  ADD UNIQUE KEY `unique_email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `buyers`
--
ALTER TABLE `buyers`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `expenses`
--
ALTER TABLE `expenses`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `farmers`
--
ALTER TABLE `farmers`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `milk_collection`
--
ALTER TABLE `milk_collection`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `milk_stock`
--
ALTER TABLE `milk_stock`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `password_resets`
--
ALTER TABLE `password_resets`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `rate_chart`
--
ALTER TABLE `rate_chart`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `sales`
--
ALTER TABLE `sales`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `buyers`
--
ALTER TABLE `buyers`
  ADD CONSTRAINT `fk_buyer_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `expenses`
--
ALTER TABLE `expenses`
  ADD CONSTRAINT `fk_expense_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `farmers`
--
ALTER TABLE `farmers`
  ADD CONSTRAINT `fk_farmer_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `milk_collection`
--
ALTER TABLE `milk_collection`
  ADD CONSTRAINT `fk_collection_farmer` FOREIGN KEY (`farmer_id`) REFERENCES `farmers` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_collection_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `milk_stock`
--
ALTER TABLE `milk_stock`
  ADD CONSTRAINT `fk_stock_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `rate_chart`
--
ALTER TABLE `rate_chart`
  ADD CONSTRAINT `fk_rate_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `sales`
--
ALTER TABLE `sales`
  ADD CONSTRAINT `fk_sales_buyer` FOREIGN KEY (`buyer_id`) REFERENCES `buyers` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fk_sales_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
