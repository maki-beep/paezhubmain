-- Run against the PaezHub database configured in database.php.
-- 0 = pending, 1 = approved, 2 = rejected. Existing enrollments stay approved.
ALTER TABLE class_enrollments
    ADD COLUMN status TINYINT UNSIGNED NOT NULL DEFAULT 1,
    ADD INDEX idx_class_enrollment_status (class_id, status),
    ADD CONSTRAINT chk_class_enrollment_status CHECK (status IN (0, 1, 2));

CREATE TABLE module_posts (
    id CHAR(36) NOT NULL PRIMARY KEY,
    module_id CHAR(36) NOT NULL,
    class_id CHAR(36) NOT NULL,
    author_id CHAR(36) NOT NULL,
    kind ENUM('notice', 'comment') NOT NULL,
    body VARCHAR(2000) NOT NULL,
    created_at TIMESTAMP(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    INDEX idx_module_posts (module_id, class_id, created_at, id),
    FOREIGN KEY (module_id, class_id) REFERENCES module_classes(module_id, class_id),
    FOREIGN KEY (author_id) REFERENCES users(id)
);

CREATE TABLE assessment_attachments (
    id CHAR(36) NOT NULL PRIMARY KEY,
    assessment_id CHAR(36) NOT NULL,
    attempt_id CHAR(36) NULL,
    question_id CHAR(36) NULL,
    original_name VARCHAR(255) NOT NULL,
    mime_type VARCHAR(100) NOT NULL,
    contents LONGBLOB NOT NULL,
    received_after_deadline BOOLEAN NOT NULL DEFAULT FALSE,
    INDEX idx_assessment_attachment_scope (assessment_id, attempt_id, question_id),
    FOREIGN KEY (assessment_id) REFERENCES assessments(id),
    FOREIGN KEY (attempt_id) REFERENCES assessment_attempts(id)
);

CREATE TABLE assessment_essay_scores (
    attempt_id CHAR(36) NOT NULL,
    question_id CHAR(36) NOT NULL,
    points INT UNSIGNED NOT NULL,
    PRIMARY KEY (attempt_id, question_id),
    FOREIGN KEY (attempt_id) REFERENCES assessment_attempts(id),
    FOREIGN KEY (question_id) REFERENCES assessment_questions(id)
);
