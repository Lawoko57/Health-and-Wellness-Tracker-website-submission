CREATE DATABASE IF NOT EXISTS health_wellness_tracker_app
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE health_wellness_tracker_app;

CREATE TABLE IF NOT EXISTS terms (
    term_id INT NOT NULL AUTO_INCREMENT,
    academic_year VARCHAR(9) NOT NULL,
    term_name ENUM('Term 1','Term 2','Term 3') NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_current BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (term_id),
    KEY idx_terms_current (is_current)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS students (
    student_id INT NOT NULL AUTO_INCREMENT,
    admission_no VARCHAR(30) NULL UNIQUE,
    full_name VARCHAR(100) NOT NULL,
    gender ENUM('Male','Female','Other') NOT NULL,
    date_of_birth DATE NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(20) NULL,
    school_level ENUM('Nursery','Primary','Secondary','Tertiary') NOT NULL,
    class_or_programme VARCHAR(60) NULL,
    consent_share BOOLEAN NOT NULL DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (student_id),
    KEY idx_students_name (full_name),
    KEY idx_students_active (is_active)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS indicators (
    indicator_id INT NOT NULL AUTO_INCREMENT,
    indicator_code VARCHAR(25) NOT NULL UNIQUE,
    indicator_name VARCHAR(120) NOT NULL,
    domain ENUM('Mood','Fitness','Sleep','Nutrition','Stress','Counselling','Social','Academic') NOT NULL,
    unit VARCHAR(20) NULL,
    target_value DECIMAL(14,2) NULL,
    direction ENUM('Higher is Better','Lower is Better') NOT NULL DEFAULT 'Higher is Better',
    frequency ENUM('Daily','Weekly','Monthly','Termly','Annually') NOT NULL DEFAULT 'Daily',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (indicator_id),
    KEY idx_indicators_domain (domain)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS counsellors (
    counsellor_id INT NOT NULL AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    speciality VARCHAR(80) NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(20) NULL,
    availability VARCHAR(255) NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (counsellor_id),
    KEY idx_counsellors_active (is_active)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS users (
    user_id INT NOT NULL AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role ENUM('Administrator','Student','Counsellor','Wellness Officer','Head Teacher','Board Member') NOT NULL,
    linked_id INT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    last_login DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (user_id),
    KEY idx_users_role (role),
    KEY idx_users_active (is_active)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS indicator_values (
    value_id BIGINT NOT NULL AUTO_INCREMENT,
    indicator_id INT NOT NULL,
    student_id INT NOT NULL,
    term_id INT NULL,
    period_label VARCHAR(30) NOT NULL,
    value DECIMAL(14,2) NOT NULL,
    variance_from_target DECIMAL(14,2) NULL,
    captured_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (value_id),
    UNIQUE KEY uq_indicator_student_period (indicator_id, student_id, period_label),
    KEY idx_values_student_period (student_id, captured_at),
    KEY idx_values_term (term_id),
    CONSTRAINT fk_values_indicator FOREIGN KEY (indicator_id) REFERENCES indicators(indicator_id),
    CONSTRAINT fk_values_student FOREIGN KEY (student_id) REFERENCES students(student_id),
    CONSTRAINT fk_values_term FOREIGN KEY (term_id) REFERENCES terms(term_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS mood_summary (
    summary_id INT NOT NULL AUTO_INCREMENT,
    student_id INT NOT NULL,
    term_id INT NOT NULL,
    entries_count INT NOT NULL DEFAULT 0,
    average_mood_score DECIMAL(5,2) NULL,
    dominant_mood VARCHAR(30) NULL,
    low_mood_days INT NOT NULL DEFAULT 0,
    trend ENUM('Improving','Stable','Declining') NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (summary_id),
    UNIQUE KEY uq_mood_student_term (student_id, term_id),
    CONSTRAINT fk_mood_student FOREIGN KEY (student_id) REFERENCES students(student_id),
    CONSTRAINT fk_mood_term FOREIGN KEY (term_id) REFERENCES terms(term_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS fitness_summary (
    summary_id INT NOT NULL AUTO_INCREMENT,
    student_id INT NOT NULL,
    term_id INT NOT NULL,
    total_steps BIGINT NOT NULL DEFAULT 0,
    total_active_minutes INT NOT NULL DEFAULT 0,
    calories_burned DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    workouts_logged INT NOT NULL DEFAULT 0,
    average_daily_steps INT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (summary_id),
    UNIQUE KEY uq_fitness_student_term (student_id, term_id),
    CONSTRAINT fk_fitness_student FOREIGN KEY (student_id) REFERENCES students(student_id),
    CONSTRAINT fk_fitness_term FOREIGN KEY (term_id) REFERENCES terms(term_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS sleep_summary (
    summary_id INT NOT NULL AUTO_INCREMENT,
    student_id INT NOT NULL,
    term_id INT NOT NULL,
    average_sleep_hours DECIMAL(4,2) NULL,
    average_bedtime TIME NULL,
    nights_below_target INT NOT NULL DEFAULT 0,
    sleep_quality_score DECIMAL(5,2) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (summary_id),
    UNIQUE KEY uq_sleep_student_term (student_id, term_id),
    CONSTRAINT fk_sleep_student FOREIGN KEY (student_id) REFERENCES students(student_id),
    CONSTRAINT fk_sleep_term FOREIGN KEY (term_id) REFERENCES terms(term_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS nutrition_summary (
    summary_id INT NOT NULL AUTO_INCREMENT,
    student_id INT NOT NULL,
    term_id INT NOT NULL,
    meals_logged INT NOT NULL DEFAULT 0,
    water_glasses_per_day DECIMAL(5,2) NULL,
    skipped_meals INT NOT NULL DEFAULT 0,
    junk_food_days INT NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (summary_id),
    UNIQUE KEY uq_nutrition_student_term (student_id, term_id),
    CONSTRAINT fk_nutrition_student FOREIGN KEY (student_id) REFERENCES students(student_id),
    CONSTRAINT fk_nutrition_term FOREIGN KEY (term_id) REFERENCES terms(term_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS stress_summary (
    summary_id INT NOT NULL AUTO_INCREMENT,
    student_id INT NOT NULL,
    term_id INT NOT NULL,
    average_stress_level DECIMAL(5,2) NULL,
    high_stress_days INT NOT NULL DEFAULT 0,
    coping_sessions_used INT NOT NULL DEFAULT 0,
    self_assessment_score DECIMAL(5,2) NULL,
    risk_flag ENUM('None','Low','Moderate','High') NOT NULL DEFAULT 'None',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (summary_id),
    UNIQUE KEY uq_stress_student_term (student_id, term_id),
    CONSTRAINT fk_stress_student FOREIGN KEY (student_id) REFERENCES students(student_id),
    CONSTRAINT fk_stress_term FOREIGN KEY (term_id) REFERENCES terms(term_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS counselling_summary (
    summary_id INT NOT NULL AUTO_INCREMENT,
    student_id INT NOT NULL,
    term_id INT NOT NULL,
    counsellor_id INT NULL,
    sessions_attended INT NOT NULL DEFAULT 0,
    sessions_missed INT NOT NULL DEFAULT 0,
    referral_source VARCHAR(60) NULL,
    outcome ENUM('Ongoing','Improved','Resolved','Referred Out','Closed') NOT NULL DEFAULT 'Ongoing',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (summary_id),
    UNIQUE KEY uq_counselling_student_term (student_id, term_id),
    KEY idx_counselling_counsellor (counsellor_id),
    CONSTRAINT fk_counselling_student FOREIGN KEY (student_id) REFERENCES students(student_id),
    CONSTRAINT fk_counselling_term FOREIGN KEY (term_id) REFERENCES terms(term_id),
    CONSTRAINT fk_counselling_counsellor FOREIGN KEY (counsellor_id) REFERENCES counsellors(counsellor_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS dashboards (
    dashboard_id INT NOT NULL AUTO_INCREMENT,
    dashboard_name VARCHAR(80) NOT NULL,
    target_role VARCHAR(60) NOT NULL,
    description VARCHAR(200) NULL,
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (dashboard_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS dashboard_widgets (
    widget_id INT NOT NULL AUTO_INCREMENT,
    dashboard_id INT NOT NULL,
    indicator_id INT NULL,
    widget_title VARCHAR(80) NOT NULL,
    widget_type ENUM('Number','Line Chart','Bar Chart','Pie Chart','Table','Gauge') NOT NULL,
    position_order TINYINT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (widget_id),
    KEY idx_widgets_indicator (indicator_id),
    CONSTRAINT fk_widgets_dashboard FOREIGN KEY (dashboard_id) REFERENCES dashboards(dashboard_id),
    CONSTRAINT fk_widgets_indicator FOREIGN KEY (indicator_id) REFERENCES indicators(indicator_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS report_definitions (
    report_id INT NOT NULL AUTO_INCREMENT,
    report_name VARCHAR(100) NOT NULL UNIQUE,
    domain ENUM('Mood','Fitness','Sleep','Nutrition','Stress','Counselling','Combined') NOT NULL,
    description VARCHAR(255) NULL,
    output_format ENUM('PDF','Excel','Word','Screen') NOT NULL DEFAULT 'PDF',
    required_role VARCHAR(60) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (report_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS generated_reports (
    generation_id BIGINT NOT NULL AUTO_INCREMENT,
    report_id INT NOT NULL,
    term_id INT NULL,
    parameters VARCHAR(255) NULL,
    generated_by INT NULL,
    generated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    file_path VARCHAR(255) NULL,
    distributed_to VARCHAR(255) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (generation_id),
    KEY idx_generated_term (term_id),
    KEY idx_generated_user (generated_by),
    CONSTRAINT fk_generated_report FOREIGN KEY (report_id) REFERENCES report_definitions(report_id),
    CONSTRAINT fk_generated_term FOREIGN KEY (term_id) REFERENCES terms(term_id),
    CONSTRAINT fk_generated_user FOREIGN KEY (generated_by) REFERENCES users(user_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS scheduled_reports (
    schedule_id INT NOT NULL AUTO_INCREMENT,
    report_id INT NOT NULL,
    frequency ENUM('Daily','Weekly','Monthly','Termly') NOT NULL,
    next_run_date DATE NULL,
    recipients VARCHAR(255) NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (schedule_id),
    CONSTRAINT fk_scheduled_report FOREIGN KEY (report_id) REFERENCES report_definitions(report_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS alerts (
    alert_id INT NOT NULL AUTO_INCREMENT,
    indicator_id INT NOT NULL,
    student_id INT NULL,
    threshold_value DECIMAL(14,2) NOT NULL,
    condition_type ENUM('Above','Below','Equal') NOT NULL,
    severity ENUM('Information','Warning','Critical') NOT NULL DEFAULT 'Warning',
    message VARCHAR(255) NOT NULL,
    raised_at DATETIME NULL,
    is_acknowledged BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (alert_id),
    KEY idx_alerts_student (student_id),
    KEY idx_alerts_open (is_acknowledged, raised_at),
    CONSTRAINT fk_alerts_indicator FOREIGN KEY (indicator_id) REFERENCES indicators(indicator_id),
    CONSTRAINT fk_alerts_student FOREIGN KEY (student_id) REFERENCES students(student_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS data_sources (
    source_id INT NOT NULL AUTO_INCREMENT,
    source_name VARCHAR(80) NOT NULL UNIQUE,
    domain VARCHAR(40) NOT NULL,
    last_sync_time DATETIME NULL,
    sync_frequency ENUM('Real Time','Hourly','Daily','Weekly','Termly') NOT NULL DEFAULT 'Daily',
    sync_status ENUM('Healthy','Delayed','Failed') NOT NULL DEFAULT 'Healthy',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NULL,
    PRIMARY KEY (source_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS audit_log (
    log_id BIGINT NOT NULL AUTO_INCREMENT,
    user_id INT NULL,
    action VARCHAR(30) NOT NULL,
    table_affected VARCHAR(60) NOT NULL,
    record_id VARCHAR(40) NULL,
    details TEXT NULL,
    action_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (log_id),
    KEY idx_audit_user_time (user_id, action_time),
    CONSTRAINT fk_audit_user FOREIGN KEY (user_id) REFERENCES users(user_id)
) ENGINE=InnoDB;

INSERT IGNORE INTO terms (term_id, academic_year, term_name, start_date, end_date, is_current)
VALUES (1, '2026/2027', 'Term 1', '2026-09-01', '2026-12-20', 1);

INSERT IGNORE INTO indicators (indicator_code, indicator_name, domain, unit, target_value, direction, frequency) VALUES
('MOOD', 'Daily mood', 'Mood', 'score / 10', 6, 'Higher is Better', 'Daily'),
('SLEEP', 'Sleep duration', 'Sleep', 'hours', 8, 'Higher is Better', 'Daily'),
('ACTIVITY', 'Active minutes', 'Fitness', 'minutes', 30, 'Higher is Better', 'Daily'),
('STRESS', 'Stress level', 'Stress', 'score / 10', 4, 'Lower is Better', 'Daily'),
('NUTRITION', 'Nutrition balance', 'Nutrition', 'score / 10', 6, 'Higher is Better', 'Daily');

INSERT IGNORE INTO students
(student_id, admission_no, full_name, gender, email, school_level, class_or_programme, consent_share)
VALUES (1, 'HWT-2026-001', 'Alex Morgan', 'Other', 'alex.morgan@example.test', 'Tertiary', 'Wellness pilot', 0);

INSERT IGNORE INTO counsellors (full_name, speciality, email, phone, availability) VALUES
('Thomas Lawoko', 'Student wellbeing', 'jordan.lee@example.test', '+256 777458575', NULL),
('Eddy Wizzy', 'Stress & study support', 'sam.rivera@example.test', '+256787899006', NULL);

UPDATE counsellors
SET full_name = 'Thomas Lawoko', speciality = 'Student wellbeing', phone = '+256 777458575', availability = NULL
WHERE email = 'jordan.lee@example.test';

UPDATE counsellors
SET full_name = 'Eddy Wizzy', speciality = 'Stress & study support', phone = '+256787899006', availability = NULL
WHERE email = 'sam.rivera@example.test';

INSERT IGNORE INTO users (username, password_hash, full_name, role, linked_id) VALUES
('student', '$2y$10$0u5wGlBH.gUoW527s9NzTOwQze9Vtm4DPlCLPru8fK6u4J6Kzug3e', 'Alex Morgan', 'Student', 1),
('admin', '$2y$10$0u5wGlBH.gUoW527s9NzTOwQze9Vtm4DPlCLPru8fK6u4J6Kzug3e', 'Wellnest Administrator', 'Administrator', NULL);

INSERT IGNORE INTO dashboards (dashboard_name, target_role, description, is_default) VALUES
('Student wellness', 'Student', 'Personal routines and check-in trends', 1),
('Wellness overview', 'Administrator', 'Aggregated student wellness indicators', 1);

INSERT IGNORE INTO report_definitions (report_name, domain, description, output_format, required_role) VALUES
('Wellness indicators', 'Combined', 'A period-by-period export of wellness indicator values.', 'Excel', 'Administrator');
