
-- paez_hub_setup.sql

CREATE DATABASE IF NOT EXISTS paez_hub
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS paez_hub.users (
    id CHAR(36) NOT NULL PRIMARY KEY,
    email VARCHAR(254) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('Student', 'Admin', 'Superadmin') NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP
);

-- 002_add_user_profile.sql

ALTER TABLE paez_hub.users
    ADD COLUMN first_name VARCHAR(100) NULL,
    ADD COLUMN middle_name VARCHAR(100) NULL,
    ADD COLUMN last_name VARCHAR(100) NULL,
    ADD COLUMN name_suffix VARCHAR(30) NULL,
    ADD COLUMN sex VARCHAR(30) NULL,
    ADD COLUMN birthdate DATE NULL;

-- 003_create_recovery_questions.sql

CREATE TABLE IF NOT EXISTS paez_hub.user_recovery_questions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    user_id CHAR(36) NOT NULL,
    question VARCHAR(255) NOT NULL,
    answer_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE KEY unique_user_question (user_id, question),

    CONSTRAINT fk_recovery_user
        FOREIGN KEY (user_id) REFERENCES paez_hub.users(id)
        ON DELETE CASCADE
);

-- 004_recovery_attempts.sql

CREATE TABLE IF NOT EXISTS paez_hub.recovery_attempts (
    user_id CHAR(36) NOT NULL,
    failed_attempts INT UNSIGNED NOT NULL DEFAULT 0,
    locked_until DATETIME NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (user_id),

    CONSTRAINT fk_recovery_attempts_user
        FOREIGN KEY (user_id) REFERENCES paez_hub.users(id)
        ON DELETE CASCADE
);

-- 005_add_session_version.sql

ALTER TABLE paez_hub.users
    ADD COLUMN session_version INT UNSIGNED NOT NULL DEFAULT 1;

-- 006_login_attempts.sql

CREATE TABLE IF NOT EXISTS paez_hub.login_attempts (
    user_id CHAR(36) NOT NULL,
    failed_attempts INT UNSIGNED NOT NULL DEFAULT 0,
    locked_until DATETIME NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (user_id),

    CONSTRAINT fk_login_attempts_user
        FOREIGN KEY (user_id) REFERENCES paez_hub.users(id)
        ON DELETE CASCADE
);

-- 007_create_classes.sql

CREATE TABLE IF NOT EXISTS paez_hub.classes (
    id CHAR(36) NOT NULL,
    teacher_id CHAR(36) NOT NULL,
    subject VARCHAR(99) NOT NULL,
    grade VARCHAR(20) NOT NULL,
    strand VARCHAR(50) NOT NULL,
    section VARCHAR(40) NOT NULL,
    description VARCHAR(500) NOT NULL DEFAULT '',
    class_code VARCHAR(32) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE KEY unique_class_code (class_code),
    INDEX idx_class_teacher (teacher_id),

    CONSTRAINT fk_class_teacher
        FOREIGN KEY (teacher_id) REFERENCES paez_hub.users(id)
);

CREATE TABLE IF NOT EXISTS paez_hub.class_schedules (
    id CHAR(36) NOT NULL,
    class_id CHAR(36) NOT NULL,
    day_of_week VARCHAR(10) NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,

    PRIMARY KEY (id),
    INDEX idx_schedule_class (class_id),

    CONSTRAINT fk_schedule_class
        FOREIGN KEY (class_id) REFERENCES paez_hub.classes(id)
        ON DELETE CASCADE
);

-- 008_create_strands.sql

CREATE TABLE IF NOT EXISTS paez_hub.strands (
    id CHAR(36) NOT NULL,
    name VARCHAR(50) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE KEY unique_strand_name (name)
);

INSERT INTO paez_hub.strands (id, name)
SELECT UUID(), 'Academic'
WHERE NOT EXISTS (
    SELECT 1 FROM paez_hub.strands WHERE name = 'Academic'
);

INSERT INTO paez_hub.strands (id, name)
SELECT UUID(), 'Technical-Professional'
WHERE NOT EXISTS (
    SELECT 1 FROM paez_hub.strands WHERE name = 'Technical-Professional'
);

-- 009_add_class_archive.sql

ALTER TABLE paez_hub.classes
    ADD COLUMN archived_at DATETIME NULL DEFAULT NULL;

-- 010_create_enrollments.sql

CREATE TABLE IF NOT EXISTS paez_hub.class_enrollments (
    id CHAR(36) NOT NULL,
    class_id CHAR(36) NOT NULL,
    student_id CHAR(36) NOT NULL,
    enrolled_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE KEY unique_class_student (class_id, student_id),
    INDEX idx_enrollment_student (student_id),

    CONSTRAINT fk_enrollment_class
        FOREIGN KEY (class_id) REFERENCES paez_hub.classes(id),

    CONSTRAINT fk_enrollment_student
        FOREIGN KEY (student_id) REFERENCES paez_hub.users(id)
);

-- 011_create_modules.sql

CREATE TABLE IF NOT EXISTS paez_hub.modules (
    id CHAR(36) NOT NULL,
    teacher_id CHAR(36) NOT NULL,
    title VARCHAR(99) NOT NULL,
    description VARCHAR(500) NOT NULL DEFAULT '',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    INDEX idx_module_teacher (teacher_id),

    CONSTRAINT fk_module_teacher
        FOREIGN KEY (teacher_id) REFERENCES paez_hub.users(id)
);

CREATE TABLE IF NOT EXISTS paez_hub.module_classes (
    module_id CHAR(36) NOT NULL,
    class_id CHAR(36) NOT NULL,
    visible BOOLEAN NOT NULL DEFAULT TRUE,

    PRIMARY KEY (module_id, class_id),
    INDEX idx_module_class (class_id),

    CONSTRAINT fk_module_classes_module
        FOREIGN KEY (module_id) REFERENCES paez_hub.modules(id),

    CONSTRAINT fk_module_classes_class
        FOREIGN KEY (class_id) REFERENCES paez_hub.classes(id)
);

CREATE TABLE IF NOT EXISTS paez_hub.module_files (
    id CHAR(36) NOT NULL,
    module_id CHAR(36) NOT NULL,
    original_name VARCHAR(255) NOT NULL,
    storage_name VARCHAR(100) NOT NULL,
    file_size BIGINT UNSIGNED NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE KEY unique_module_storage_name (storage_name),
    INDEX idx_module_files_module (module_id),

    CONSTRAINT fk_module_file_module
        FOREIGN KEY (module_id) REFERENCES paez_hub.modules(id)
);

-- 012_create_assessments.sql

CREATE TABLE IF NOT EXISTS paez_hub.assessments (
    id CHAR(36) NOT NULL,
    teacher_id CHAR(36) NOT NULL,
    title VARCHAR(255) NOT NULL DEFAULT '',
    assessment_type VARCHAR(100) NOT NULL DEFAULT '',
    instructions TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Draft',

    start_at DATETIME NULL,
    end_at DATETIME NULL,
    is_asynchronous BOOLEAN NOT NULL DEFAULT TRUE,
    time_limit_minutes INT UNSIGNED NULL,

    shuffle_questions BOOLEAN NOT NULL DEFAULT FALSE,
    shuffle_choices BOOLEAN NOT NULL DEFAULT FALSE,
    scoring VARCHAR(20) NOT NULL DEFAULT 'uniform',
    uniform_points INT UNSIGNED NOT NULL DEFAULT 1,

    score_release VARCHAR(20) NOT NULL DEFAULT 'immediate',
    release_at DATETIME NULL,
    released_at DATETIME NULL,

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    INDEX idx_assessment_teacher (teacher_id),

    CONSTRAINT fk_assessment_teacher
        FOREIGN KEY (teacher_id) REFERENCES paez_hub.users(id)
);

CREATE TABLE IF NOT EXISTS paez_hub.assessment_classes (
    assessment_id CHAR(36) NOT NULL,
    class_id CHAR(36) NOT NULL,

    PRIMARY KEY (assessment_id, class_id),
    INDEX idx_assessment_class (class_id),

    CONSTRAINT fk_assessment_classes_assessment
        FOREIGN KEY (assessment_id) REFERENCES paez_hub.assessments(id),

    CONSTRAINT fk_assessment_classes_class
        FOREIGN KEY (class_id) REFERENCES paez_hub.classes(id)
);

CREATE TABLE IF NOT EXISTS paez_hub.assessment_questions (
    id CHAR(36) NOT NULL,
    assessment_id CHAR(36) NOT NULL,
    position INT UNSIGNED NOT NULL,
    question_type VARCHAR(20) NOT NULL,
    question_text TEXT NOT NULL,
    choices JSON NOT NULL,
    correct_answer JSON NOT NULL,
    points INT UNSIGNED NOT NULL DEFAULT 1,

    PRIMARY KEY (id),
    UNIQUE KEY unique_assessment_position (assessment_id, position),

    CONSTRAINT fk_question_assessment
        FOREIGN KEY (assessment_id) REFERENCES paez_hub.assessments(id)
);

-- 013_create_assessment_attempts.sql

CREATE TABLE IF NOT EXISTS paez_hub.assessment_attempts (
    id CHAR(36) NOT NULL,
    assessment_id CHAR(36) NOT NULL,
    class_id CHAR(36) NOT NULL,
    student_id CHAR(36) NOT NULL,

    status VARCHAR(20) NOT NULL DEFAULT 'InProgress',
    started_at DATETIME NOT NULL,
    deadline_at DATETIME NOT NULL,
    submitted_at DATETIME NULL,

    score DECIMAL(10, 2) NULL,
    total_points DECIMAL(10, 2) NULL,

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE KEY unique_student_assessment (assessment_id, student_id),
    INDEX idx_attempt_student (student_id),
    INDEX idx_attempt_class (class_id),

    CONSTRAINT fk_attempt_assessment
        FOREIGN KEY (assessment_id) REFERENCES paez_hub.assessments(id),

    CONSTRAINT fk_attempt_class
        FOREIGN KEY (class_id) REFERENCES paez_hub.classes(id),

    CONSTRAINT fk_attempt_student
        FOREIGN KEY (student_id) REFERENCES paez_hub.users(id)
);

CREATE TABLE IF NOT EXISTS paez_hub.attempt_answers (
    attempt_id CHAR(36) NOT NULL,
    question_id CHAR(36) NOT NULL,
    response JSON NOT NULL,

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (attempt_id, question_id),

    CONSTRAINT fk_answer_attempt
        FOREIGN KEY (attempt_id) REFERENCES paez_hub.assessment_attempts(id),

    CONSTRAINT fk_answer_question
        FOREIGN KEY (question_id) REFERENCES paez_hub.assessment_questions(id)
);

-- 014_add_attempt_correct_count.sql

ALTER TABLE paez_hub.assessment_attempts
    ADD COLUMN correct_count INT UNSIGNED NULL;

-- 015_create_assessment_pins.sql

CREATE TABLE IF NOT EXISTS paez_hub.assessment_pins (
    id CHAR(36) NOT NULL,
    assessment_id CHAR(36) NOT NULL,
    class_id CHAR(36) NOT NULL,
    teacher_id CHAR(36) NOT NULL,

    pin_hash VARCHAR(255) NOT NULL,
    starts_at DATETIME NOT NULL,
    expires_at DATETIME NOT NULL,
    revoked_at DATETIME NULL,

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    INDEX idx_pin_assessment_class (assessment_id, class_id),
    INDEX idx_pin_teacher (teacher_id),

    CONSTRAINT fk_pin_assessment_class
        FOREIGN KEY (assessment_id, class_id)
        REFERENCES paez_hub.assessment_classes (assessment_id, class_id),

    CONSTRAINT fk_pin_teacher
        FOREIGN KEY (teacher_id)
        REFERENCES paez_hub.users (id)
);

-- 016_create_pin_attempts.sql

CREATE TABLE IF NOT EXISTS paez_hub.assessment_pin_attempts (
    assessment_id CHAR(36) NOT NULL,
    class_id CHAR(36) NOT NULL,
    student_id CHAR(36) NOT NULL,

    failed_attempts INT UNSIGNED NOT NULL DEFAULT 0,
    locked_until DATETIME NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (assessment_id, class_id, student_id),

    CONSTRAINT fk_pin_attempt_assessment_class
        FOREIGN KEY (assessment_id, class_id)
        REFERENCES paez_hub.assessment_classes (assessment_id, class_id),

    CONSTRAINT fk_pin_attempt_student
        FOREIGN KEY (student_id)
        REFERENCES paez_hub.users (id)
);

-- 017_create_answer_recovery_requests.sql

CREATE TABLE IF NOT EXISTS paez_hub.answer_recovery_requests (
    id CHAR(36) NOT NULL,
    attempt_id CHAR(36) NOT NULL,

    pending_answers JSON NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',

    requested_at DATETIME NOT NULL,
    reviewed_at DATETIME NULL,
    reviewed_by CHAR(36) NULL,
    review_note VARCHAR(500) NOT NULL DEFAULT '',

    PRIMARY KEY (id),
    INDEX idx_recovery_attempt (attempt_id),
    INDEX idx_recovery_status (status),

    CONSTRAINT fk_answer_recovery_attempt
        FOREIGN KEY (attempt_id)
        REFERENCES paez_hub.assessment_attempts(id),

    CONSTRAINT fk_answer_recovery_reviewer
        FOREIGN KEY (reviewed_by)
        REFERENCES paez_hub.users(id)
);

-- 018_create_recovery_review_audit.sql

CREATE TABLE IF NOT EXISTS paez_hub.recovery_review_audit (
    id CHAR(36) NOT NULL,
    request_id CHAR(36) NOT NULL,
    reviewer_id CHAR(36) NOT NULL,

    decision VARCHAR(20) NOT NULL,
    original_attempt_status VARCHAR(20) NOT NULL,
    original_answers JSON NOT NULL,
    original_score DECIMAL(10, 2) NULL,
    original_total_points DECIMAL(10, 2) NULL,
    original_correct_count INT UNSIGNED NULL,

    reviewed_at DATETIME NOT NULL,

    PRIMARY KEY (id),
    UNIQUE KEY unique_recovery_review (request_id),

    CONSTRAINT fk_recovery_audit_request
        FOREIGN KEY (request_id)
        REFERENCES paez_hub.answer_recovery_requests(id),

    CONSTRAINT fk_recovery_audit_reviewer
        FOREIGN KEY (reviewer_id)
        REFERENCES paez_hub.users(id)
);

-- 019_add_attempt_shuffle_order.sql

ALTER TABLE paez_hub.assessment_attempts
    ADD COLUMN question_order JSON NULL,
    ADD COLUMN choice_orders JSON NULL;

-- 020_create_assessment_visibility_events.sql

CREATE TABLE IF NOT EXISTS paez_hub.assessment_visibility_events (
    id CHAR(36) NOT NULL,
    attempt_id CHAR(36) NOT NULL,

    event_type VARCHAR(10) NOT NULL,
    occurred_at DATETIME NOT NULL,
    received_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    INDEX idx_visibility_attempt_received (attempt_id, received_at),

    CONSTRAINT fk_visibility_attempt
        FOREIGN KEY (attempt_id)
        REFERENCES paez_hub.assessment_attempts(id),

    CONSTRAINT chk_visibility_event_type
        CHECK (event_type IN ('hidden', 'visible'))
);

-- 021_add_assessment_closed_at.sql

ALTER TABLE paez_hub.assessments
    ADD COLUMN closed_at DATETIME NULL;

-- 022_add_attempt_visibility_lock.sql

ALTER TABLE paez_hub.assessment_attempts
    ADD COLUMN visibility_hidden_count INT UNSIGNED NOT NULL DEFAULT 0,
    ADD COLUMN visibility_lock_version INT UNSIGNED NOT NULL DEFAULT 0,
    ADD COLUMN visibility_locked_at DATETIME NULL,
    ADD COLUMN visibility_unlocked_at DATETIME NULL,
    ADD COLUMN visibility_unlocked_by CHAR(36) NULL,
    ADD CONSTRAINT fk_attempt_visibility_unlocker
        FOREIGN KEY (visibility_unlocked_by)
        REFERENCES paez_hub.users(id);

-- 023_create_assessment_lock_events.sql

CREATE TABLE IF NOT EXISTS paez_hub.assessment_lock_events (
    id CHAR(36) NOT NULL,
    attempt_id CHAR(36) NOT NULL,
    lock_version INT UNSIGNED NOT NULL,
    locked_at DATETIME NOT NULL,

    PRIMARY KEY (id),
    UNIQUE KEY unique_attempt_lock_version (attempt_id, lock_version),
    INDEX idx_lock_event_time (locked_at),

    CONSTRAINT fk_lock_event_visibility
        FOREIGN KEY (id)
        REFERENCES paez_hub.assessment_visibility_events(id),

    CONSTRAINT fk_lock_event_attempt
        FOREIGN KEY (attempt_id)
        REFERENCES paez_hub.assessment_attempts(id)
);

-- 024_create_assessment_exemption_requests.sql

CREATE TABLE IF NOT EXISTS paez_hub.assessment_exemption_requests (
    id CHAR(36) NOT NULL,
    assessment_id CHAR(36) NOT NULL,
    class_id CHAR(36) NOT NULL,
    student_id CHAR(36) NOT NULL,

    reason VARCHAR(500) NOT NULL,

    supporting_file_path VARCHAR(255) NULL,
    supporting_file_name VARCHAR(255) NULL,
    supporting_file_mime VARCHAR(100) NULL,
    supporting_file_size INT UNSIGNED NULL,

    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    requested_at DATETIME NOT NULL,
    reviewed_at DATETIME NULL,
    reviewed_by CHAR(36) NULL,
    review_note VARCHAR(500) NOT NULL DEFAULT '',

    PRIMARY KEY (id),
    UNIQUE KEY unique_student_exemption (assessment_id, student_id),
    INDEX idx_exemption_class_status (class_id, status),

    CONSTRAINT fk_exemption_assessment_class
        FOREIGN KEY (assessment_id, class_id)
        REFERENCES paez_hub.assessment_classes(assessment_id, class_id),

    CONSTRAINT fk_exemption_student
        FOREIGN KEY (student_id)
        REFERENCES paez_hub.users(id),

    CONSTRAINT fk_exemption_reviewer
        FOREIGN KEY (reviewed_by)
        REFERENCES paez_hub.users(id),

    CONSTRAINT chk_exemption_status
        CHECK (status IN ('Pending', 'Approved', 'Rejected'))
);

-- 025_create_assessment_exemption_tokens.sql

CREATE TABLE IF NOT EXISTS paez_hub.assessment_exemption_tokens (
    id CHAR(36) NOT NULL,
    request_id CHAR(36) NOT NULL,
    token_hash VARCHAR(255) NOT NULL,

    starts_at DATETIME NOT NULL,
    expires_at DATETIME NOT NULL,
    created_at DATETIME NOT NULL,
    created_by CHAR(36) NOT NULL,

    used_at DATETIME NULL,
    revoked_at DATETIME NULL,

    PRIMARY KEY (id),
    UNIQUE KEY unique_exemption_request_token (request_id),

    CONSTRAINT fk_exemption_token_request
        FOREIGN KEY (request_id)
        REFERENCES paez_hub.assessment_exemption_requests(id),

    CONSTRAINT fk_exemption_token_creator
        FOREIGN KEY (created_by)
        REFERENCES paez_hub.users(id),

    CONSTRAINT chk_exemption_token_window
        CHECK (expires_at > starts_at)
);

ALTER TABLE paez_hub.assessment_attempts
    ADD COLUMN exemption_token_id CHAR(36) NULL,
    ADD UNIQUE KEY unique_attempt_exemption_token (exemption_token_id),
    ADD CONSTRAINT fk_attempt_exemption_token
        FOREIGN KEY (exemption_token_id)
        REFERENCES paez_hub.assessment_exemption_tokens(id);

-- 026_create_student_academic_details.sql

CREATE TABLE IF NOT EXISTS paez_hub.student_academic_details (
    user_id CHAR(36) NOT NULL,
    grade VARCHAR(20) NOT NULL,
    strand VARCHAR(50) NOT NULL,
    section VARCHAR(40) NOT NULL,

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (user_id),

    CONSTRAINT fk_student_academic_user
        FOREIGN KEY (user_id)
        REFERENCES paez_hub.users(id)
        ON DELETE CASCADE
);

-- 027_create_notification_states.sql

CREATE TABLE IF NOT EXISTS paez_hub.notification_states (
    user_id CHAR(36) NOT NULL,
    notification_hash BINARY(32) NOT NULL,
    notification_id VARCHAR(1024) NOT NULL,

    read_at DATETIME NULL,
    dismissed_at DATETIME NULL,

    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (user_id, notification_hash),

    CONSTRAINT fk_notification_state_user
        FOREIGN KEY (user_id)
        REFERENCES paez_hub.users(id)
        ON DELETE CASCADE
);

-- 028_create_support_reports.sql

CREATE TABLE IF NOT EXISTS paez_hub.support_reports (
    id CHAR(36) NOT NULL,
    report_number BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,

    reporter_id CHAR(36) NOT NULL,
    reporter_role VARCHAR(30) NOT NULL,
    section VARCHAR(40) NULL,

    kind VARCHAR(30) NOT NULL,
    summary VARCHAR(99) NOT NULL,
    description VARCHAR(500) NOT NULL,
    rating TINYINT UNSIGNED NULL,
    device VARCHAR(1024) NOT NULL DEFAULT '',
    environment VARCHAR(40) NOT NULL DEFAULT 'Local hub',

    status VARCHAR(20) NOT NULL DEFAULT 'Open',
    notes VARCHAR(500) NOT NULL DEFAULT '',
    submitted_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    updated_by CHAR(36) NULL,

    PRIMARY KEY (id),
    UNIQUE KEY unique_support_report_number (report_number),
    INDEX idx_support_reporter (reporter_id),
    INDEX idx_support_status (status, submitted_at),

    CONSTRAINT fk_support_reporter
        FOREIGN KEY (reporter_id)
        REFERENCES paez_hub.users(id),

    CONSTRAINT fk_support_report_updater
        FOREIGN KEY (updated_by)
        REFERENCES paez_hub.users(id),

    CONSTRAINT chk_support_kind
        CHECK (kind IN ('Technical issue', 'Assessment error', 'Feedback')),

    CONSTRAINT chk_support_status
        CHECK (status IN ('Open', 'In Progress', 'Resolved')),

    CONSTRAINT chk_support_rating
        CHECK (rating IS NULL OR rating BETWEEN 1 AND 5)
);

CREATE TABLE IF NOT EXISTS paez_hub.support_report_updates (
    id CHAR(36) NOT NULL,
    report_id CHAR(36) NOT NULL,
    change_type VARCHAR(10) NOT NULL,
    previous_value VARCHAR(500) NOT NULL,
    new_value VARCHAR(500) NOT NULL,
    changed_by CHAR(36) NOT NULL,
    changed_at DATETIME NOT NULL,

    PRIMARY KEY (id),
    INDEX idx_support_update_report (report_id, changed_at),

    CONSTRAINT fk_support_update_report
        FOREIGN KEY (report_id)
        REFERENCES paez_hub.support_reports(id),

    CONSTRAINT fk_support_update_actor
        FOREIGN KEY (changed_by)
        REFERENCES paez_hub.users(id),

    CONSTRAINT chk_support_change_type
        CHECK (change_type IN ('status', 'notes'))
);

-- 029_create_staff_invitations.sql

CREATE TABLE IF NOT EXISTS paez_hub.staff_invitations (
    id CHAR(36) NOT NULL,
    email VARCHAR(254) NOT NULL,
    role ENUM('Admin', 'Superadmin') NOT NULL,
    code_hash BINARY(32) NOT NULL,

    created_by CHAR(36) NOT NULL,
    created_at DATETIME NOT NULL,
    expires_at DATETIME NOT NULL,
    revoked_at DATETIME NULL,
    accepted_at DATETIME NULL,
    accepted_user_id CHAR(36) NULL,

    PRIMARY KEY (id),
    UNIQUE KEY unique_staff_invitation_email (email),
    UNIQUE KEY unique_staff_invitation_code (code_hash),
    INDEX idx_staff_invitation_expiry (expires_at),

    CONSTRAINT fk_staff_invitation_creator
        FOREIGN KEY (created_by)
        REFERENCES paez_hub.users(id),

    CONSTRAINT fk_staff_invitation_recipient
        FOREIGN KEY (accepted_user_id)
        REFERENCES paez_hub.users(id),

    CONSTRAINT chk_staff_invitation_window
        CHECK (expires_at > created_at),

    CONSTRAINT chk_staff_invitation_acceptance
        CHECK (
            (accepted_at IS NULL AND accepted_user_id IS NULL)
            OR
            (accepted_at IS NOT NULL AND accepted_user_id IS NOT NULL)
        )
);

-- 030_add_account_suspension.sql

ALTER TABLE paez_hub.users
    ADD COLUMN suspended_at DATETIME NULL,
    ADD COLUMN suspended_by CHAR(36) NULL,
    ADD CONSTRAINT fk_user_suspended_by
        FOREIGN KEY (suspended_by)
        REFERENCES paez_hub.users(id);

CREATE TABLE paez_hub.account_status_audit (
    id CHAR(36) NOT NULL PRIMARY KEY,
    user_id CHAR(36) NOT NULL,
    changed_by CHAR(36) NOT NULL,
    action ENUM('Suspended', 'Resumed') NOT NULL,
    changed_at DATETIME NOT NULL,

    INDEX idx_account_status_history (user_id, changed_at),

    CONSTRAINT fk_account_status_user
        FOREIGN KEY (user_id)
        REFERENCES paez_hub.users(id),

    CONSTRAINT fk_account_status_actor
        FOREIGN KEY (changed_by)
        REFERENCES paez_hub.users(id)
);

-- 031_add_account_deletion.sql

ALTER TABLE paez_hub.users
    ADD COLUMN deleted_at DATETIME NULL,
    ADD COLUMN deleted_by CHAR(36) NULL,
    ADD CONSTRAINT fk_user_deleted_by
        FOREIGN KEY (deleted_by)
        REFERENCES paez_hub.users(id);

ALTER TABLE paez_hub.account_status_audit
    MODIFY COLUMN action
        ENUM('Suspended', 'Resumed', 'Deleted', 'Restored')
        NOT NULL;

-- 032_create_account_role_audit.sql

CREATE TABLE paez_hub.account_role_audit (
    id CHAR(36) NOT NULL PRIMARY KEY,
    user_id CHAR(36) NOT NULL,
    changed_by CHAR(36) NOT NULL,
    previous_role ENUM('Admin', 'Superadmin') NOT NULL,
    new_role ENUM('Student', 'Admin') NOT NULL,
    changed_at DATETIME NOT NULL,

    INDEX idx_account_role_history (user_id, changed_at),

    CONSTRAINT fk_account_role_user
        FOREIGN KEY (user_id)
        REFERENCES paez_hub.users(id),

    CONSTRAINT fk_account_role_actor
        FOREIGN KEY (changed_by)
        REFERENCES paez_hub.users(id)
);