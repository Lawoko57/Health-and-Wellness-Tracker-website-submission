-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 30, 2026 at 11:40 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `health_wellness_tracker_app`
--

-- --------------------------------------------------------

--
-- Table structure for table `alerts`
--

CREATE TABLE `alerts` (
  `alert_id` int(11) NOT NULL,
  `indicator_id` int(11) NOT NULL,
  `student_id` int(11) DEFAULT NULL,
  `threshold_value` decimal(14,2) NOT NULL,
  `condition_type` enum('Above','Below','Equal') NOT NULL,
  `severity` enum('Information','Warning','Critical') NOT NULL DEFAULT 'Warning',
  `message` varchar(255) NOT NULL,
  `raised_at` datetime DEFAULT NULL,
  `is_acknowledged` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `audit_log`
--

CREATE TABLE `audit_log` (
  `log_id` bigint(20) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `action` varchar(30) NOT NULL,
  `table_affected` varchar(60) NOT NULL,
  `record_id` varchar(40) DEFAULT NULL,
  `details` text DEFAULT NULL,
  `action_time` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `audit_log`
--

INSERT INTO `audit_log` (`log_id`, `user_id`, `action`, `table_affected`, `record_id`, `details`, `action_time`) VALUES
(1, 1, 'UPSERT', 'indicator_values', '1', 'Student wellness check-in', '2026-10-28 16:45:03'),
(4, 5, 'INSERT', 'students', '4', 'Student self-registration', '2026-11-27 10:12:25'),
(5, 5, 'UPSERT', 'indicator_values', '4', 'Student wellness check-in', '2026-11-27 10:15:21');

-- --------------------------------------------------------

--
-- Table structure for table `counselling_summary`
--

CREATE TABLE `counselling_summary` (
  `summary_id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `term_id` int(11) NOT NULL,
  `counsellor_id` int(11) DEFAULT NULL,
  `sessions_attended` int(11) NOT NULL DEFAULT 0,
  `sessions_missed` int(11) NOT NULL DEFAULT 0,
  `referral_source` varchar(60) DEFAULT NULL,
  `outcome` enum('Ongoing','Improved','Resolved','Referred Out','Closed') NOT NULL DEFAULT 'Ongoing',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `counsellors`
--

CREATE TABLE `counsellors` (
  `counsellor_id` int(11) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `speciality` varchar(80) DEFAULT NULL,
  `email` varchar(120) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `availability` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `counsellors`
--

INSERT INTO `counsellors` (`counsellor_id`, `full_name`, `speciality`, `email`, `phone`, `availability`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'Thomas Lawoko', 'Student wellbeing', 'jordan.lee@example.test', '+256 777458575', NULL, 1, '2026-10-28 14:32:23', NULL),
(2, 'Eddy Wizzy', 'Stress & study support', 'sam.rivera@example.test', '+256787899006', NULL, 1, '2026-10-28 14:32:23', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `dashboards`
--

CREATE TABLE `dashboards` (
  `dashboard_id` int(11) NOT NULL,
  `dashboard_name` varchar(80) NOT NULL,
  `target_role` varchar(60) NOT NULL,
  `description` varchar(200) DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `dashboards`
--

INSERT INTO `dashboards` (`dashboard_id`, `dashboard_name`, `target_role`, `description`, `is_default`, `created_at`, `updated_at`) VALUES
(1, 'Student wellness', 'Student', 'Personal routines and check-in trends', 1, '2026-10-28 14:32:23', NULL),
(2, 'Wellness overview', 'Administrator', 'Aggregated student wellness indicators', 1, '2026-10-28 14:32:23', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `dashboard_widgets`
--

CREATE TABLE `dashboard_widgets` (
  `widget_id` int(11) NOT NULL,
  `dashboard_id` int(11) NOT NULL,
  `indicator_id` int(11) DEFAULT NULL,
  `widget_title` varchar(80) NOT NULL,
  `widget_type` enum('Number','Line Chart','Bar Chart','Pie Chart','Table','Gauge') NOT NULL,
  `position_order` tinyint(4) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `data_sources`
--

CREATE TABLE `data_sources` (
  `source_id` int(11) NOT NULL,
  `source_name` varchar(80) NOT NULL,
  `domain` varchar(40) NOT NULL,
  `last_sync_time` datetime DEFAULT NULL,
  `sync_frequency` enum('Real Time','Hourly','Daily','Weekly','Termly') NOT NULL DEFAULT 'Daily',
  `sync_status` enum('Healthy','Delayed','Failed') NOT NULL DEFAULT 'Healthy',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `fitness_summary`
--

CREATE TABLE `fitness_summary` (
  `summary_id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `term_id` int(11) NOT NULL,
  `total_steps` bigint(20) NOT NULL DEFAULT 0,
  `total_active_minutes` int(11) NOT NULL DEFAULT 0,
  `calories_burned` decimal(12,2) NOT NULL DEFAULT 0.00,
  `workouts_logged` int(11) NOT NULL DEFAULT 0,
  `average_daily_steps` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `fitness_summary`
--

INSERT INTO `fitness_summary` (`summary_id`, `student_id`, `term_id`, `total_steps`, `total_active_minutes`, `calories_burned`, `workouts_logged`, `average_daily_steps`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 0, 35, 140.00, 1, NULL, '2026-10-28 16:45:03', NULL),
(2, 4, 1, 0, 127, 508.00, 1, NULL, '2026-11-27 10:15:21', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `generated_reports`
--

CREATE TABLE `generated_reports` (
  `generation_id` bigint(20) NOT NULL,
  `report_id` int(11) NOT NULL,
  `term_id` int(11) DEFAULT NULL,
  `parameters` varchar(255) DEFAULT NULL,
  `generated_by` int(11) DEFAULT NULL,
  `generated_at` datetime NOT NULL DEFAULT current_timestamp(),
  `file_path` varchar(255) DEFAULT NULL,
  `distributed_to` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `indicators`
--

CREATE TABLE `indicators` (
  `indicator_id` int(11) NOT NULL,
  `indicator_code` varchar(25) NOT NULL,
  `indicator_name` varchar(120) NOT NULL,
  `domain` enum('Mood','Fitness','Sleep','Nutrition','Stress','Counselling','Social','Academic') NOT NULL,
  `unit` varchar(20) DEFAULT NULL,
  `target_value` decimal(14,2) DEFAULT NULL,
  `direction` enum('Higher is Better','Lower is Better') NOT NULL DEFAULT 'Higher is Better',
  `frequency` enum('Daily','Weekly','Monthly','Termly','Annually') NOT NULL DEFAULT 'Daily',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `indicators`
--

INSERT INTO `indicators` (`indicator_id`, `indicator_code`, `indicator_name`, `domain`, `unit`, `target_value`, `direction`, `frequency`, `created_at`, `updated_at`) VALUES
(1, 'MOOD', 'Daily mood', 'Mood', 'score / 10', 6.00, 'Higher is Better', 'Daily', '2026-10-28 14:32:23', NULL),
(2, 'SLEEP', 'Sleep duration', 'Sleep', 'hours', 8.00, 'Higher is Better', 'Daily', '2026-10-28 14:32:23', NULL),
(3, 'ACTIVITY', 'Active minutes', 'Fitness', 'minutes', 30.00, 'Higher is Better', 'Daily', '2026-10-28 14:32:23', NULL),
(4, 'STRESS', 'Stress level', 'Stress', 'score / 10', 4.00, 'Lower is Better', 'Daily', '2026-10-28 14:32:23', NULL),
(5, 'NUTRITION', 'Nutrition balance', 'Nutrition', 'score / 10', 6.00, 'Higher is Better', 'Daily', '2026-10-28 14:32:23', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `indicator_values`
--

CREATE TABLE `indicator_values` (
  `value_id` bigint(20) NOT NULL,
  `indicator_id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `term_id` int(11) DEFAULT NULL,
  `period_label` varchar(30) NOT NULL,
  `value` decimal(14,2) NOT NULL,
  `variance_from_target` decimal(14,2) DEFAULT NULL,
  `captured_at` datetime NOT NULL DEFAULT current_timestamp(),
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `indicator_values`
--

INSERT INTO `indicator_values` (`value_id`, `indicator_id`, `student_id`, `term_id`, `period_label`, `value`, `variance_from_target`, `captured_at`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 1, '2026-10-28', 7.00, 1.00, '2026-10-28 16:45:02', '2026-10-28 16:45:02', NULL),
(2, 2, 1, 1, '2026-10-28', 7.50, -0.50, '2026-10-28 16:45:02', '2026-10-28 16:45:02', NULL),
(3, 3, 1, 1, '2026-10-28', 35.00, 5.00, '2026-10-28 16:45:03', '2026-10-28 16:45:03', NULL),
(4, 4, 1, 1, '2026-10-28', 4.00, 0.00, '2026-10-28 16:45:03', '2026-10-28 16:45:03', NULL),
(5, 5, 1, 1, '2026-10-28', 7.00, 1.00, '2026-10-28 16:45:03', '2026-10-28 16:45:03', NULL),
(6, 1, 4, 1, '2026-11-27', 2.00, -4.00, '2026-11-27 10:15:21', '2026-11-27 10:15:21', NULL),
(7, 2, 4, 1, '2026-11-27', 9.00, 1.00, '2026-11-27 10:15:21', '2026-11-27 10:15:21', NULL),
(8, 3, 4, 1, '2026-11-27', 127.00, 97.00, '2026-11-27 10:15:21', '2026-11-27 10:15:21', NULL),
(9, 4, 4, 1, '2026-11-27', 5.30, 1.30, '2026-11-27 10:15:21', '2026-11-27 10:15:21', NULL),
(10, 5, 4, 1, '2026-11-27', 8.00, 2.00, '2026-11-27 10:15:21', '2026-11-27 10:15:21', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `mood_summary`
--

CREATE TABLE `mood_summary` (
  `summary_id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `term_id` int(11) NOT NULL,
  `entries_count` int(11) NOT NULL DEFAULT 0,
  `average_mood_score` decimal(5,2) DEFAULT NULL,
  `dominant_mood` varchar(30) DEFAULT NULL,
  `low_mood_days` int(11) NOT NULL DEFAULT 0,
  `trend` enum('Improving','Stable','Declining') DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `mood_summary`
--

INSERT INTO `mood_summary` (`summary_id`, `student_id`, `term_id`, `entries_count`, `average_mood_score`, `dominant_mood`, `low_mood_days`, `trend`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 1, 7.00, 'Positive', 0, 'Stable', '2026-10-28 16:45:03', NULL),
(2, 4, 1, 1, 2.00, 'Low', 1, 'Stable', '2026-11-27 10:15:21', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `nutrition_summary`
--

CREATE TABLE `nutrition_summary` (
  `summary_id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `term_id` int(11) NOT NULL,
  `meals_logged` int(11) NOT NULL DEFAULT 0,
  `water_glasses_per_day` decimal(5,2) DEFAULT NULL,
  `skipped_meals` int(11) NOT NULL DEFAULT 0,
  `junk_food_days` int(11) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `nutrition_summary`
--

INSERT INTO `nutrition_summary` (`summary_id`, `student_id`, `term_id`, `meals_logged`, `water_glasses_per_day`, `skipped_meals`, `junk_food_days`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 1, NULL, 0, 0, '2026-10-28 16:45:03', NULL),
(2, 4, 1, 1, NULL, 0, 0, '2026-11-27 10:15:21', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `report_definitions`
--

CREATE TABLE `report_definitions` (
  `report_id` int(11) NOT NULL,
  `report_name` varchar(100) NOT NULL,
  `domain` enum('Mood','Fitness','Sleep','Nutrition','Stress','Counselling','Combined') NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `output_format` enum('PDF','Excel','Word','Screen') NOT NULL DEFAULT 'PDF',
  `required_role` varchar(60) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `report_definitions`
--

INSERT INTO `report_definitions` (`report_id`, `report_name`, `domain`, `description`, `output_format`, `required_role`, `created_at`, `updated_at`) VALUES
(1, 'Wellness indicators', 'Combined', 'A period-by-period export of wellness indicator values.', 'Excel', 'Administrator', '2026-10-28 14:32:23', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `scheduled_reports`
--

CREATE TABLE `scheduled_reports` (
  `schedule_id` int(11) NOT NULL,
  `report_id` int(11) NOT NULL,
  `frequency` enum('Daily','Weekly','Monthly','Termly') NOT NULL,
  `next_run_date` date DEFAULT NULL,
  `recipients` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `sleep_summary`
--

CREATE TABLE `sleep_summary` (
  `summary_id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `term_id` int(11) NOT NULL,
  `average_sleep_hours` decimal(4,2) DEFAULT NULL,
  `average_bedtime` time DEFAULT NULL,
  `nights_below_target` int(11) NOT NULL DEFAULT 0,
  `sleep_quality_score` decimal(5,2) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sleep_summary`
--

INSERT INTO `sleep_summary` (`summary_id`, `student_id`, `term_id`, `average_sleep_hours`, `average_bedtime`, `nights_below_target`, `sleep_quality_score`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 7.50, NULL, 1, 9.38, '2026-10-28 16:45:03', NULL),
(2, 4, 1, 9.00, NULL, 0, 10.00, '2026-11-27 10:15:21', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `stress_summary`
--

CREATE TABLE `stress_summary` (
  `summary_id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `term_id` int(11) NOT NULL,
  `average_stress_level` decimal(5,2) DEFAULT NULL,
  `high_stress_days` int(11) NOT NULL DEFAULT 0,
  `coping_sessions_used` int(11) NOT NULL DEFAULT 0,
  `self_assessment_score` decimal(5,2) DEFAULT NULL,
  `risk_flag` enum('None','Low','Moderate','High') NOT NULL DEFAULT 'None',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `stress_summary`
--

INSERT INTO `stress_summary` (`summary_id`, `student_id`, `term_id`, `average_stress_level`, `high_stress_days`, `coping_sessions_used`, `self_assessment_score`, `risk_flag`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 4.00, 0, 0, NULL, 'Low', '2026-10-28 16:45:03', NULL),
(2, 4, 1, 5.30, 1, 0, NULL, 'Moderate', '2026-11-27 10:15:21', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `students`
--

CREATE TABLE `students` (
  `student_id` int(11) NOT NULL,
  `admission_no` varchar(30) DEFAULT NULL,
  `full_name` varchar(100) NOT NULL,
  `gender` enum('Male','Female','Other') NOT NULL,
  `date_of_birth` date DEFAULT NULL,
  `email` varchar(120) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `school_level` enum('Nursery','Primary','Secondary','Tertiary') NOT NULL,
  `class_or_programme` varchar(60) DEFAULT NULL,
  `consent_share` tinyint(1) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `students`
--

INSERT INTO `students` (`student_id`, `admission_no`, `full_name`, `gender`, `date_of_birth`, `email`, `phone`, `school_level`, `class_or_programme`, `consent_share`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'HWT-2026-001', 'Alex Morgan', 'Other', NULL, 'alex.morgan@example.test', NULL, 'Tertiary', 'Wellness pilot', 0, 1, '2026-10-28 14:32:23', NULL),
(4, NULL, 'okao john', 'Male', '1998-03-17', 'o.j@gmail.com', NULL, 'Secondary', NULL, 0, 1, '2026-11-27 10:12:25', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `terms`
--

CREATE TABLE `terms` (
  `term_id` int(11) NOT NULL,
  `academic_year` varchar(9) NOT NULL,
  `term_name` enum('Term 1','Term 2','Term 3') NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `is_current` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `terms`
--

INSERT INTO `terms` (`term_id`, `academic_year`, `term_name`, `start_date`, `end_date`, `is_current`, `created_at`, `updated_at`) VALUES
(1, '2026/2027', 'Term 1', '2026-09-01', '2026-12-20', 1, '2026-10-28 14:32:23', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `role` enum('Administrator','Student','Counsellor','Wellness Officer','Head Teacher','Board Member') NOT NULL,
  `linked_id` int(11) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `last_login` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `username`, `password_hash`, `full_name`, `role`, `linked_id`, `is_active`, `last_login`, `created_at`, `updated_at`) VALUES
(1, 'student', '$2y$10$0u5wGlBH.gUoW527s9NzTOwQze9Vtm4DPlCLPru8fK6u4J6Kzug3e', 'Alex Morgan', 'Student', 1, 1, '2026-11-27 09:30:05', '2026-10-28 14:32:23', NULL),
(2, 'admin', '$2y$10$0u5wGlBH.gUoW527s9NzTOwQze9Vtm4DPlCLPru8fK6u4J6Kzug3e', 'Wellnest Administrator', 'Administrator', NULL, 1, '2026-11-27 09:28:35', '2026-10-28 14:32:23', NULL),
(5, 'okao', '$2y$10$WZfAut6lTg4ob5IzaBnzm.x/lzU5S0BK6uwbdaU5ZCCF2yf.ZrZwG', 'okao john', 'Student', 4, 1, '2026-11-27 10:12:56', '2026-11-27 10:12:25', NULL);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `alerts`
--
ALTER TABLE `alerts`
  ADD PRIMARY KEY (`alert_id`),
  ADD KEY `idx_alerts_student` (`student_id`),
  ADD KEY `idx_alerts_open` (`is_acknowledged`,`raised_at`),
  ADD KEY `fk_alerts_indicator` (`indicator_id`);

--
-- Indexes for table `audit_log`
--
ALTER TABLE `audit_log`
  ADD PRIMARY KEY (`log_id`),
  ADD KEY `idx_audit_user_time` (`user_id`,`action_time`);

--
-- Indexes for table `counselling_summary`
--
ALTER TABLE `counselling_summary`
  ADD PRIMARY KEY (`summary_id`),
  ADD UNIQUE KEY `uq_counselling_student_term` (`student_id`,`term_id`),
  ADD KEY `idx_counselling_counsellor` (`counsellor_id`),
  ADD KEY `fk_counselling_term` (`term_id`);

--
-- Indexes for table `counsellors`
--
ALTER TABLE `counsellors`
  ADD PRIMARY KEY (`counsellor_id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_counsellors_active` (`is_active`);

--
-- Indexes for table `dashboards`
--
ALTER TABLE `dashboards`
  ADD PRIMARY KEY (`dashboard_id`);

--
-- Indexes for table `dashboard_widgets`
--
ALTER TABLE `dashboard_widgets`
  ADD PRIMARY KEY (`widget_id`),
  ADD KEY `idx_widgets_indicator` (`indicator_id`),
  ADD KEY `fk_widgets_dashboard` (`dashboard_id`);

--
-- Indexes for table `data_sources`
--
ALTER TABLE `data_sources`
  ADD PRIMARY KEY (`source_id`),
  ADD UNIQUE KEY `source_name` (`source_name`);

--
-- Indexes for table `fitness_summary`
--
ALTER TABLE `fitness_summary`
  ADD PRIMARY KEY (`summary_id`),
  ADD UNIQUE KEY `uq_fitness_student_term` (`student_id`,`term_id`),
  ADD KEY `fk_fitness_term` (`term_id`);

--
-- Indexes for table `generated_reports`
--
ALTER TABLE `generated_reports`
  ADD PRIMARY KEY (`generation_id`),
  ADD KEY `idx_generated_term` (`term_id`),
  ADD KEY `idx_generated_user` (`generated_by`),
  ADD KEY `fk_generated_report` (`report_id`);

--
-- Indexes for table `indicators`
--
ALTER TABLE `indicators`
  ADD PRIMARY KEY (`indicator_id`),
  ADD UNIQUE KEY `indicator_code` (`indicator_code`),
  ADD KEY `idx_indicators_domain` (`domain`);

--
-- Indexes for table `indicator_values`
--
ALTER TABLE `indicator_values`
  ADD PRIMARY KEY (`value_id`),
  ADD UNIQUE KEY `uq_indicator_student_period` (`indicator_id`,`student_id`,`period_label`),
  ADD KEY `idx_values_student_period` (`student_id`,`captured_at`),
  ADD KEY `idx_values_term` (`term_id`);

--
-- Indexes for table `mood_summary`
--
ALTER TABLE `mood_summary`
  ADD PRIMARY KEY (`summary_id`),
  ADD UNIQUE KEY `uq_mood_student_term` (`student_id`,`term_id`),
  ADD KEY `fk_mood_term` (`term_id`);

--
-- Indexes for table `nutrition_summary`
--
ALTER TABLE `nutrition_summary`
  ADD PRIMARY KEY (`summary_id`),
  ADD UNIQUE KEY `uq_nutrition_student_term` (`student_id`,`term_id`),
  ADD KEY `fk_nutrition_term` (`term_id`);

--
-- Indexes for table `report_definitions`
--
ALTER TABLE `report_definitions`
  ADD PRIMARY KEY (`report_id`),
  ADD UNIQUE KEY `report_name` (`report_name`);

--
-- Indexes for table `scheduled_reports`
--
ALTER TABLE `scheduled_reports`
  ADD PRIMARY KEY (`schedule_id`),
  ADD KEY `fk_scheduled_report` (`report_id`);

--
-- Indexes for table `sleep_summary`
--
ALTER TABLE `sleep_summary`
  ADD PRIMARY KEY (`summary_id`),
  ADD UNIQUE KEY `uq_sleep_student_term` (`student_id`,`term_id`),
  ADD KEY `fk_sleep_term` (`term_id`);

--
-- Indexes for table `stress_summary`
--
ALTER TABLE `stress_summary`
  ADD PRIMARY KEY (`summary_id`),
  ADD UNIQUE KEY `uq_stress_student_term` (`student_id`,`term_id`),
  ADD KEY `fk_stress_term` (`term_id`);

--
-- Indexes for table `students`
--
ALTER TABLE `students`
  ADD PRIMARY KEY (`student_id`),
  ADD UNIQUE KEY `admission_no` (`admission_no`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `idx_students_name` (`full_name`),
  ADD KEY `idx_students_active` (`is_active`);

--
-- Indexes for table `terms`
--
ALTER TABLE `terms`
  ADD PRIMARY KEY (`term_id`),
  ADD KEY `idx_terms_current` (`is_current`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD KEY `idx_users_role` (`role`),
  ADD KEY `idx_users_active` (`is_active`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `alerts`
--
ALTER TABLE `alerts`
  MODIFY `alert_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `audit_log`
--
ALTER TABLE `audit_log`
  MODIFY `log_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `counselling_summary`
--
ALTER TABLE `counselling_summary`
  MODIFY `summary_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `counsellors`
--
ALTER TABLE `counsellors`
  MODIFY `counsellor_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `dashboards`
--
ALTER TABLE `dashboards`
  MODIFY `dashboard_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `dashboard_widgets`
--
ALTER TABLE `dashboard_widgets`
  MODIFY `widget_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `data_sources`
--
ALTER TABLE `data_sources`
  MODIFY `source_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `fitness_summary`
--
ALTER TABLE `fitness_summary`
  MODIFY `summary_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `generated_reports`
--
ALTER TABLE `generated_reports`
  MODIFY `generation_id` bigint(20) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `indicators`
--
ALTER TABLE `indicators`
  MODIFY `indicator_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `indicator_values`
--
ALTER TABLE `indicator_values`
  MODIFY `value_id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `mood_summary`
--
ALTER TABLE `mood_summary`
  MODIFY `summary_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `nutrition_summary`
--
ALTER TABLE `nutrition_summary`
  MODIFY `summary_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `report_definitions`
--
ALTER TABLE `report_definitions`
  MODIFY `report_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `scheduled_reports`
--
ALTER TABLE `scheduled_reports`
  MODIFY `schedule_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `sleep_summary`
--
ALTER TABLE `sleep_summary`
  MODIFY `summary_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `stress_summary`
--
ALTER TABLE `stress_summary`
  MODIFY `summary_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `students`
--
ALTER TABLE `students`
  MODIFY `student_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `terms`
--
ALTER TABLE `terms`
  MODIFY `term_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `alerts`
--
ALTER TABLE `alerts`
  ADD CONSTRAINT `fk_alerts_indicator` FOREIGN KEY (`indicator_id`) REFERENCES `indicators` (`indicator_id`),
  ADD CONSTRAINT `fk_alerts_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`);

--
-- Constraints for table `audit_log`
--
ALTER TABLE `audit_log`
  ADD CONSTRAINT `fk_audit_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `counselling_summary`
--
ALTER TABLE `counselling_summary`
  ADD CONSTRAINT `fk_counselling_counsellor` FOREIGN KEY (`counsellor_id`) REFERENCES `counsellors` (`counsellor_id`),
  ADD CONSTRAINT `fk_counselling_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`),
  ADD CONSTRAINT `fk_counselling_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`);

--
-- Constraints for table `dashboard_widgets`
--
ALTER TABLE `dashboard_widgets`
  ADD CONSTRAINT `fk_widgets_dashboard` FOREIGN KEY (`dashboard_id`) REFERENCES `dashboards` (`dashboard_id`),
  ADD CONSTRAINT `fk_widgets_indicator` FOREIGN KEY (`indicator_id`) REFERENCES `indicators` (`indicator_id`);

--
-- Constraints for table `fitness_summary`
--
ALTER TABLE `fitness_summary`
  ADD CONSTRAINT `fk_fitness_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`),
  ADD CONSTRAINT `fk_fitness_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`);

--
-- Constraints for table `generated_reports`
--
ALTER TABLE `generated_reports`
  ADD CONSTRAINT `fk_generated_report` FOREIGN KEY (`report_id`) REFERENCES `report_definitions` (`report_id`),
  ADD CONSTRAINT `fk_generated_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`),
  ADD CONSTRAINT `fk_generated_user` FOREIGN KEY (`generated_by`) REFERENCES `users` (`user_id`);

--
-- Constraints for table `indicator_values`
--
ALTER TABLE `indicator_values`
  ADD CONSTRAINT `fk_values_indicator` FOREIGN KEY (`indicator_id`) REFERENCES `indicators` (`indicator_id`),
  ADD CONSTRAINT `fk_values_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`),
  ADD CONSTRAINT `fk_values_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`);

--
-- Constraints for table `mood_summary`
--
ALTER TABLE `mood_summary`
  ADD CONSTRAINT `fk_mood_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`),
  ADD CONSTRAINT `fk_mood_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`);

--
-- Constraints for table `nutrition_summary`
--
ALTER TABLE `nutrition_summary`
  ADD CONSTRAINT `fk_nutrition_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`),
  ADD CONSTRAINT `fk_nutrition_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`);

--
-- Constraints for table `scheduled_reports`
--
ALTER TABLE `scheduled_reports`
  ADD CONSTRAINT `fk_scheduled_report` FOREIGN KEY (`report_id`) REFERENCES `report_definitions` (`report_id`);

--
-- Constraints for table `sleep_summary`
--
ALTER TABLE `sleep_summary`
  ADD CONSTRAINT `fk_sleep_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`),
  ADD CONSTRAINT `fk_sleep_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`);

--
-- Constraints for table `stress_summary`
--
ALTER TABLE `stress_summary`
  ADD CONSTRAINT `fk_stress_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`),
  ADD CONSTRAINT `fk_stress_term` FOREIGN KEY (`term_id`) REFERENCES `terms` (`term_id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
