-- SkillBridge AI — Non-Destructive Schema Upgrade v2
-- Safe to run repeatedly on an existing skillbridge_ai database.
-- Does NOT drop tables or overwrite real user data.

USE skillbridge_ai;

-- 1. Fix placeholder demo BCrypt hash ONLY on the 5 seeded demo accounts (demo password: SkillBridge@123)
UPDATE users
SET password_hash = '$2a$10$/Naww7oonLWcVQty6HiqeOJeSQIeTMSyXi9pe67ZjlkcHvT611bey'
WHERE email IN ('admin@skillbridge.edu', 'arjun@skillbridge.edu', 'priya@skillbridge.edu', 'karthik@skillbridge.edu', 'pooja@skillbridge.edu')
  AND password_hash = '$2a$10$7EqJtq98hPqEX7fNZaFWoO5rN4T3aV7Q1lJ6t5kY7c6n0q9t8q1eS';

-- 2. Departments lookup
CREATE TABLE IF NOT EXISTS departments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(20) NOT NULL UNIQUE,
    name VARCHAR(120) NOT NULL
) ENGINE=InnoDB;

INSERT IGNORE INTO departments (code, name) VALUES
('CSE', 'Computer Science & Engineering'),
('IT', 'Information Technology'),
('ECE', 'Electronics & Communication'),
('EEE', 'Electrical & Electronics'),
('MECH', 'Mechanical Engineering'),
('AI&DS', 'Artificial Intelligence & Data Science');

-- 3. Session Attendance
CREATE TABLE IF NOT EXISTS attendance (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    session_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    status ENUM('PRESENT', 'ABSENT', 'LATE') NOT NULL DEFAULT 'PRESENT',
    marked_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_attendance_session_user (session_id, user_id),
    CONSTRAINT fk_att_session FOREIGN KEY (session_id) REFERENCES learning_sessions(id) ON DELETE CASCADE,
    CONSTRAINT fk_att_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 4. Assessment MCQ Question Bank
CREATE TABLE IF NOT EXISTS assessment_questions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    skill_id BIGINT NOT NULL,
    question_text VARCHAR(500) NOT NULL,
    option_a VARCHAR(255) NOT NULL,
    option_b VARCHAR(255) NOT NULL,
    option_c VARCHAR(255) NOT NULL,
    option_d VARCHAR(255) NOT NULL,
    correct_option ENUM('A', 'B', 'C', 'D') NOT NULL,
    UNIQUE KEY uk_skill_question (skill_id, question_text(150)),
    CONSTRAINT fk_aq_skill FOREIGN KEY (skill_id) REFERENCES skills(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 5. Assessment Attempts
CREATE TABLE IF NOT EXISTS assessment_attempts (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    skill_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    total_questions INT NOT NULL,
    correct_answers INT NOT NULL,
    score_percent DECIMAL(5,2) NOT NULL,
    passed BOOLEAN NOT NULL,
    submitted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_attempt_skill FOREIGN KEY (skill_id) REFERENCES skills(id),
    CONSTRAINT fk_attempt_user FOREIGN KEY (user_id) REFERENCES users(id)
) ENGINE=InnoDB;

-- 6. Platform Announcements
CREATE TABLE IF NOT EXISTS announcements (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(160) NOT NULL,
    body TEXT NOT NULL,
    created_by BIGINT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ann_user FOREIGN KEY (created_by) REFERENCES users(id)
) ENGINE=InnoDB;

-- 7. Expand non-technical & technical skill catalog
INSERT IGNORE INTO skill_categories (name, description) VALUES
('Communication & Languages', 'Spoken English, public speaking, and presentation skills'),
('Design & Creativity', 'UI/UX design, visual storytelling, and prototyping'),
('Aptitude & Reasoning', 'Quantitative aptitude, logical reasoning, and verbal prep');

INSERT IGNORE INTO skills (category_id, name, description, difficulty_level)
SELECT id, 'Python Programming', 'Core Python, data handling, functions, and scripting basics', 'BEGINNER'
FROM skill_categories WHERE name = 'Programming';

INSERT IGNORE INTO skills (category_id, name, description, difficulty_level)
SELECT id, 'HTML, CSS & JavaScript', 'Responsive layouts, Flexbox/Grid, DOM scripting, and accessibility', 'BEGINNER'
FROM skill_categories WHERE name = 'Web Development';

INSERT IGNORE INTO skills (category_id, name, description, difficulty_level)
SELECT id, 'Spoken English & Fluency', 'Everyday conversation, pronunciation, and confidence building', 'BEGINNER'
FROM skill_categories WHERE name = 'Communication & Languages';

INSERT IGNORE INTO skills (category_id, name, description, difficulty_level)
SELECT id, 'Public Speaking', 'Stage presence, structuring talks, and persuasive delivery', 'INTERMEDIATE'
FROM skill_categories WHERE name = 'Communication & Languages';

INSERT IGNORE INTO skills (category_id, name, description, difficulty_level)
SELECT id, 'UI Design Fundamentals', 'Typography, color hierarchy, wireframing, and layout systems', 'BEGINNER'
FROM skill_categories WHERE name = 'Design & Creativity';

INSERT IGNORE INTO skills (category_id, name, description, difficulty_level)
SELECT id, 'Quantitative Aptitude', 'Percentages, ratios, probability, and placement test speed', 'BEGINNER'
FROM skill_categories WHERE name = 'Aptitude & Reasoning';

-- 8. Seed MCQ questions (Core Java skill_id = 1, Spring MVC skill_id = 2)
INSERT IGNORE INTO assessment_questions (skill_id, question_text, option_a, option_b, option_c, option_d, correct_option) VALUES
(1, 'Which OOP principle hides internal state and requires interaction via public methods?', 'Polymorphism', 'Encapsulation', 'Inheritance', 'Overloading', 'B'),
(1, 'Which Java collection guarantees unique elements with no duplicates?', 'ArrayList', 'LinkedList', 'HashSet', 'Vector', 'C'),
(1, 'Which block always executes after try-catch (unless JVM exits)?', 'throw', 'throws', 'finally', 'catch', 'C'),
(2, 'What is the front controller in traditional Spring MVC?', 'DispatcherServlet', 'ViewResolver', 'JdbcTemplate', 'RestController', 'A'),
(2, 'Which Spring class executes parameterized SQL safely with RowMapper?', 'HibernateSession', 'JdbcTemplate', 'EntityManager', 'CriteriaBuilder', 'B');

INSERT IGNORE INTO announcements (title, body, is_active)
SELECT 'Welcome to SkillBridge AI', 'Complete your teach/learn skill profile and weekly availability to receive explainable peer mentor matches.', TRUE
WHERE NOT EXISTS (SELECT 1 FROM announcements LIMIT 1);
