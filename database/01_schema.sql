-- SkillBridge AI — MySQL Schema (Phase 2)
-- Target: MySQL 8+ / InnoDB / utf8mb4
-- Contains foreign keys, constraints, indexes for all core modules.

CREATE DATABASE IF NOT EXISTS skillbridge_ai
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE skillbridge_ai;

-- 1. Users (STUDENT and ADMIN roles)
CREATE TABLE users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(160) NOT NULL UNIQUE,
    password_hash VARCHAR(100) NOT NULL,
    role ENUM('STUDENT', 'ADMIN') NOT NULL DEFAULT 'STUDENT',
    department VARCHAR(80),
    academic_year TINYINT,
    preferred_language VARCHAR(40) NOT NULL DEFAULT 'English',
    bio TEXT,
    credits_balance INT NOT NULL DEFAULT 50,
    reliability_score DECIMAL(5,2) NOT NULL DEFAULT 100.00,
    average_rating DECIMAL(3,2) NOT NULL DEFAULT 0.00,
    total_ratings INT NOT NULL DEFAULT 0,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    is_mentor_available BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_users_credits_nonneg CHECK (credits_balance >= 0),
    CONSTRAINT chk_users_reliability CHECK (reliability_score >= 0 AND reliability_score <= 100),
    CONSTRAINT chk_users_rating CHECK (average_rating >= 0 AND average_rating <= 5)
) ENGINE=InnoDB;

CREATE INDEX idx_users_role_active ON users(role, is_active);

-- 2. Skill Categories
CREATE TABLE skill_categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(80) NOT NULL UNIQUE,
    description VARCHAR(255)
) ENGINE=InnoDB;

-- 3. Skills Catalog
CREATE TABLE skills (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    difficulty_level ENUM('BEGINNER', 'INTERMEDIATE', 'ADVANCED') NOT NULL DEFAULT 'BEGINNER',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_skills_category FOREIGN KEY (category_id) REFERENCES skill_categories(id)
) ENGINE=InnoDB;

CREATE INDEX idx_skills_category ON skills(category_id, is_active);

-- 4. Ordered Topics per Skill (for topic-wise tracking & recovery)
CREATE TABLE skill_topics (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    skill_id BIGINT NOT NULL,
    topic_order INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    summary VARCHAR(500),
    estimated_minutes INT NOT NULL DEFAULT 45,
    UNIQUE KEY uk_skill_topic_order (skill_id, topic_order),
    CONSTRAINT fk_topics_skill FOREIGN KEY (skill_id) REFERENCES skills(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 5. User Skills (TEACH or LEARN)
CREATE TABLE user_skills (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    skill_id BIGINT NOT NULL,
    skill_role ENUM('TEACH', 'LEARN') NOT NULL,
    proficiency ENUM('BEGINNER', 'INTERMEDIATE', 'ADVANCED', 'EXPERT') NOT NULL DEFAULT 'BEGINNER',
    years_or_months_exp INT NOT NULL DEFAULT 0,
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
    notes VARCHAR(255),
    UNIQUE KEY uk_user_skill_role (user_id, skill_id, skill_role),
    CONSTRAINT fk_user_skills_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_user_skills_skill FOREIGN KEY (skill_id) REFERENCES skills(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE INDEX idx_user_skills_lookup ON user_skills(skill_id, skill_role, is_available);

-- 6. User Weekly Availability Slots
CREATE TABLE availability_slots (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    day_of_week TINYINT NOT NULL, -- 1=Mon .. 7=Sun
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    CONSTRAINT fk_availability_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT chk_availability_day CHECK (day_of_week BETWEEN 1 AND 7),
    CONSTRAINT chk_availability_time CHECK (end_time > start_time)
) ENGINE=InnoDB;

CREATE INDEX idx_availability_user_day ON availability_slots(user_id, day_of_week);

-- 7. Exchange Requests
CREATE TABLE exchange_requests (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    learner_id BIGINT NOT NULL,
    mentor_id BIGINT NOT NULL,
    skill_id BIGINT NOT NULL,
    match_score DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    match_explanation VARCHAR(500),
    message VARCHAR(500),
    preferred_slot VARCHAR(120),
    status ENUM('PENDING', 'ACCEPTED', 'REJECTED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    responded_at TIMESTAMP NULL,
    CONSTRAINT fk_req_learner FOREIGN KEY (learner_id) REFERENCES users(id),
    CONSTRAINT fk_req_mentor FOREIGN KEY (mentor_id) REFERENCES users(id),
    CONSTRAINT fk_req_skill FOREIGN KEY (skill_id) REFERENCES skills(id)
) ENGINE=InnoDB;

CREATE INDEX idx_req_mentor_status ON exchange_requests(mentor_id, status);
CREATE INDEX idx_req_learner_status ON exchange_requests(learner_id, status);

-- 8. Learning Enrollments (supports mentor recovery & handoff)
CREATE TABLE enrollments (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    learner_id BIGINT NOT NULL,
    current_mentor_id BIGINT NOT NULL,
    original_mentor_id BIGINT NOT NULL,
    skill_id BIGINT NOT NULL,
    request_id BIGINT NULL,
    status ENUM('ACTIVE', 'NEEDS_RECOVERY', 'RECOVERED', 'COMPLETED', 'DROPPED') NOT NULL DEFAULT 'ACTIVE',
    recovery_count INT NOT NULL DEFAULT 0,
    progress_percent DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    started_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP NULL,
    CONSTRAINT fk_enr_learner FOREIGN KEY (learner_id) REFERENCES users(id),
    CONSTRAINT fk_enr_current_mentor FOREIGN KEY (current_mentor_id) REFERENCES users(id),
    CONSTRAINT fk_enr_original_mentor FOREIGN KEY (original_mentor_id) REFERENCES users(id),
    CONSTRAINT fk_enr_skill FOREIGN KEY (skill_id) REFERENCES skills(id),
    CONSTRAINT fk_enr_request FOREIGN KEY (request_id) REFERENCES exchange_requests(id)
) ENGINE=InnoDB;

CREATE INDEX idx_enr_learner ON enrollments(learner_id, status);
CREATE INDEX idx_enr_mentor ON enrollments(current_mentor_id, status);

-- 9. Topic-Wise Learning Progress
CREATE TABLE enrollment_topic_progress (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id BIGINT NOT NULL,
    topic_id BIGINT NOT NULL,
    status ENUM('PENDING', 'IN_PROGRESS', 'COMPLETED') NOT NULL DEFAULT 'PENDING',
    mentor_id BIGINT NULL,
    notes VARCHAR(500),
    completed_at TIMESTAMP NULL,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_enrollment_topic (enrollment_id, topic_id),
    CONSTRAINT fk_prog_enrollment FOREIGN KEY (enrollment_id) REFERENCES enrollments(id) ON DELETE CASCADE,
    CONSTRAINT fk_prog_topic FOREIGN KEY (topic_id) REFERENCES skill_topics(id),
    CONSTRAINT fk_prog_mentor FOREIGN KEY (mentor_id) REFERENCES users(id)
) ENGINE=InnoDB;

-- 10. Learning Sessions
CREATE TABLE learning_sessions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id BIGINT NOT NULL,
    mentor_id BIGINT NOT NULL,
    learner_id BIGINT NOT NULL,
    topic_id BIGINT NULL,
    scheduled_at DATETIME NOT NULL,
    duration_minutes INT NOT NULL DEFAULT 60,
    meeting_link VARCHAR(255),
    status ENUM('SCHEDULED', 'COMPLETED', 'MISSED', 'CANCELLED') NOT NULL DEFAULT 'SCHEDULED',
    session_notes TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_sess_enrollment FOREIGN KEY (enrollment_id) REFERENCES enrollments(id) ON DELETE CASCADE,
    CONSTRAINT fk_sess_mentor FOREIGN KEY (mentor_id) REFERENCES users(id),
    CONSTRAINT fk_sess_learner FOREIGN KEY (learner_id) REFERENCES users(id),
    CONSTRAINT fk_sess_topic FOREIGN KEY (topic_id) REFERENCES skill_topics(id)
) ENGINE=InnoDB;

-- 11. Mentor Recovery Events (Handoff History)
CREATE TABLE recovery_events (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id BIGINT NOT NULL,
    old_mentor_id BIGINT NOT NULL,
    new_mentor_id BIGINT NULL,
    reason VARCHAR(255) NOT NULL,
    completed_topics_count INT NOT NULL DEFAULT 0,
    remaining_topics_count INT NOT NULL DEFAULT 0,
    remaining_topic_ids VARCHAR(500),
    recommended_score DECIMAL(5,2),
    status ENUM('OPEN', 'ASSIGNED', 'NO_MATCH_FOUND') NOT NULL DEFAULT 'OPEN',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMP NULL,
    CONSTRAINT fk_rec_enrollment FOREIGN KEY (enrollment_id) REFERENCES enrollments(id) ON DELETE CASCADE,
    CONSTRAINT fk_rec_old_mentor FOREIGN KEY (old_mentor_id) REFERENCES users(id),
    CONSTRAINT fk_rec_new_mentor FOREIGN KEY (new_mentor_id) REFERENCES users(id)
) ENGINE=InnoDB;

-- 12. Credit Wallet Transaction Ledger (atomic, no negative balance)
CREATE TABLE credit_transactions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    enrollment_id BIGINT NULL,
    tx_type ENUM('WELCOME_BONUS', 'SESSION_EARN', 'SESSION_SPEND', 'RECOVERY_REFUND', 'ADMIN_ADJUST') NOT NULL,
    amount INT NOT NULL, -- positive for credit, negative for debit
    balance_after INT NOT NULL,
    description VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_credit_user FOREIGN KEY (user_id) REFERENCES users(id),
    CONSTRAINT fk_credit_enrollment FOREIGN KEY (enrollment_id) REFERENCES enrollments(id),
    CONSTRAINT chk_balance_after_nonneg CHECK (balance_after >= 0)
) ENGINE=InnoDB;

CREATE INDEX idx_credit_user_time ON credit_transactions(user_id, created_at);

-- 13. Reviews & Ratings
CREATE TABLE reviews (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id BIGINT NOT NULL,
    reviewer_id BIGINT NOT NULL,
    reviewee_id BIGINT NOT NULL,
    rating TINYINT NOT NULL,
    comment VARCHAR(500),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_rev_enrollment FOREIGN KEY (enrollment_id) REFERENCES enrollments(id),
    CONSTRAINT fk_rev_reviewer FOREIGN KEY (reviewer_id) REFERENCES users(id),
    CONSTRAINT fk_rev_reviewee FOREIGN KEY (reviewee_id) REFERENCES users(id),
    CONSTRAINT chk_review_rating CHECK (rating BETWEEN 1 AND 5),
    UNIQUE KEY uk_review_unique (enrollment_id, reviewer_id, reviewee_id)
) ENGINE=InnoDB;

-- 14. Basic Skill Assessments
CREATE TABLE assessments (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id BIGINT NOT NULL,
    topic_id BIGINT NULL,
    learner_id BIGINT NOT NULL,
    score_percent DECIMAL(5,2) NOT NULL,
    passed BOOLEAN NOT NULL,
    remarks VARCHAR(255),
    taken_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_assess_enrollment FOREIGN KEY (enrollment_id) REFERENCES enrollments(id),
    CONSTRAINT fk_assess_topic FOREIGN KEY (topic_id) REFERENCES skill_topics(id),
    CONSTRAINT fk_assess_learner FOREIGN KEY (learner_id) REFERENCES users(id)
) ENGINE=InnoDB;

-- 15. Notifications
CREATE TABLE notifications (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    title VARCHAR(140) NOT NULL,
    message VARCHAR(500) NOT NULL,
    notif_type ENUM('INFO', 'MATCH', 'SESSION', 'RECOVERY', 'CREDIT', 'ADMIN') NOT NULL DEFAULT 'INFO',
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notif_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE INDEX idx_notif_user_read ON notifications(user_id, is_read, created_at);

-- 16. Complaints
CREATE TABLE complaints (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    reporter_id BIGINT NOT NULL,
    against_user_id BIGINT NULL,
    enrollment_id BIGINT NULL,
    subject VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    status ENUM('OPEN', 'IN_REVIEW', 'RESOLVED', 'DISMISSED') NOT NULL DEFAULT 'OPEN',
    admin_note VARCHAR(500),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMP NULL,
    CONSTRAINT fk_comp_reporter FOREIGN KEY (reporter_id) REFERENCES users(id),
    CONSTRAINT fk_comp_against FOREIGN KEY (against_user_id) REFERENCES users(id),
    CONSTRAINT fk_comp_enrollment FOREIGN KEY (enrollment_id) REFERENCES enrollments(id)
) ENGINE=InnoDB;

-- 17. Audit Logs
CREATE TABLE audit_logs (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    actor_user_id BIGINT NULL,
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(60) NOT NULL,
    entity_id BIGINT NULL,
    details VARCHAR(500),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_audit_actor FOREIGN KEY (actor_user_id) REFERENCES users(id)
) ENGINE=InnoDB;

CREATE INDEX idx_audit_time ON audit_logs(created_at);
