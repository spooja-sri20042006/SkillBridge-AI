-- SkillBridge AI — Non-Destructive Multi-Mode Learning Workspace Upgrade (v4)
-- Safe to run multiple times (CREATE TABLE IF NOT EXISTS, INSERT IGNORE).
-- Does NOT drop tables, reset progress, or delete genuine user accounts.

USE skillbridge_ai;

-- 1. Rich Topic Lesson Content
CREATE TABLE IF NOT EXISTS topic_lessons (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    topic_id BIGINT NOT NULL UNIQUE,
    learning_objectives TEXT,
    simple_explanation TEXT NOT NULL,
    detailed_explanation TEXT,
    real_world_example TEXT,
    syntax_guide TEXT,
    code_example TEXT,
    expected_output TEXT,
    common_mistakes TEXT,
    interview_question TEXT,
    revision_summary TEXT,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_lesson_topic FOREIGN KEY (topic_id) REFERENCES skill_topics(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 2. Verified Educational Video & Doc Resources
CREATE TABLE IF NOT EXISTS lesson_resources (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    topic_id BIGINT NOT NULL,
    resource_type ENUM('VIDEO', 'DOC', 'REFERENCE') NOT NULL DEFAULT 'DOC',
    title VARCHAR(160) NOT NULL,
    url VARCHAR(500) NOT NULL,
    provider VARCHAR(80),
    description VARCHAR(300),
    UNIQUE KEY uk_topic_resource_url (topic_id, url(180)),
    CONSTRAINT fk_res_topic FOREIGN KEY (topic_id) REFERENCES skill_topics(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 3. Practice Lab Questions (submissions only; no untrusted server code/SQL execution)
CREATE TABLE IF NOT EXISTS topic_practice_questions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    topic_id BIGINT NOT NULL,
    practice_type ENUM('CODE_EXERCISE', 'SQL_EXERCISE', 'SHORT_ANSWER', 'APTITUDE', 'SPEAKING_PROMPT', 'DESIGN_TASK') NOT NULL DEFAULT 'SHORT_ANSWER',
    prompt TEXT NOT NULL,
    starter_hint VARCHAR(300),
    expected_output TEXT,
    explanation TEXT,
    UNIQUE KEY uk_topic_practice_prompt (topic_id, prompt(150)),
    CONSTRAINT fk_prac_topic FOREIGN KEY (topic_id) REFERENCES skill_topics(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 4. Learning Activity Progress (distinguishes resource access vs submission vs verified)
CREATE TABLE IF NOT EXISTS learning_activity_progress (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id BIGINT NOT NULL,
    topic_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    activity_type ENUM('LESSON_VIEWED', 'RESOURCE_OPENED', 'PRACTICE_SUBMITTED', 'TEACH_BACK_SUBMITTED') NOT NULL,
    verification_status ENUM('ACCESSED', 'SELF_CONFIRMED', 'SUBMITTED', 'SYSTEM_VERIFIED') NOT NULL DEFAULT 'ACCESSED',
    response_text TEXT,
    recorded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_enr_topic_user_activity (enrollment_id, topic_id, user_id, activity_type),
    CONSTRAINT fk_act_enr FOREIGN KEY (enrollment_id) REFERENCES enrollments(id) ON DELETE CASCADE,
    CONSTRAINT fk_act_topic FOREIGN KEY (topic_id) REFERENCES skill_topics(id) ON DELETE CASCADE,
    CONSTRAINT fk_act_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 5. Topic-Specific Mentor Doubt Room
CREATE TABLE IF NOT EXISTS doubt_threads (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id BIGINT NOT NULL,
    topic_id BIGINT NOT NULL,
    learner_id BIGINT NOT NULL,
    mentor_id BIGINT NOT NULL,
    question TEXT NOT NULL,
    mentor_reply TEXT,
    status ENUM('OPEN', 'ANSWERED', 'RESOLVED') NOT NULL DEFAULT 'OPEN',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_doubt_enr FOREIGN KEY (enrollment_id) REFERENCES enrollments(id) ON DELETE CASCADE,
    CONSTRAINT fk_doubt_topic FOREIGN KEY (topic_id) REFERENCES skill_topics(id) ON DELETE CASCADE,
    CONSTRAINT fk_doubt_learner FOREIGN KEY (learner_id) REFERENCES users(id),
    CONSTRAINT fk_doubt_mentor FOREIGN KEY (mentor_id) REFERENCES users(id)
) ENGINE=InnoDB;

-- 6. Teach Back Submissions
CREATE TABLE IF NOT EXISTS teach_back_submissions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id BIGINT NOT NULL,
    topic_id BIGINT NOT NULL,
    learner_id BIGINT NOT NULL,
    explanation_text TEXT NOT NULL,
    example_text TEXT,
    mentor_feedback TEXT,
    status ENUM('SUBMITTED', 'NEEDS_IMPROVEMENT', 'APPROVED') NOT NULL DEFAULT 'SUBMITTED',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_tb_enr_topic_learner (enrollment_id, topic_id, learner_id),
    CONSTRAINT fk_tb_enr FOREIGN KEY (enrollment_id) REFERENCES enrollments(id) ON DELETE CASCADE,
    CONSTRAINT fk_tb_topic FOREIGN KEY (topic_id) REFERENCES skill_topics(id) ON DELETE CASCADE,
    CONSTRAINT fk_tb_learner FOREIGN KEY (learner_id) REFERENCES users(id)
) ENGINE=InnoDB;

-- 7. Peer Learning Groups
CREATE TABLE IF NOT EXISTS learning_groups (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    skill_id BIGINT NOT NULL,
    name VARCHAR(120) NOT NULL UNIQUE,
    description VARCHAR(300),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_grp_skill FOREIGN KEY (skill_id) REFERENCES skills(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS learning_group_members (
    group_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    joined_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (group_id, user_id),
    CONSTRAINT fk_gm_group FOREIGN KEY (group_id) REFERENCES learning_groups(id) ON DELETE CASCADE,
    CONSTRAINT fk_gm_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- 8. Achievements & Badges
CREATE TABLE IF NOT EXISTS achievements (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(40) NOT NULL UNIQUE,
    title VARCHAR(80) NOT NULL,
    description VARCHAR(200) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS user_achievements (
    user_id BIGINT NOT NULL,
    achievement_id INT NOT NULL,
    awarded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, achievement_id),
    CONSTRAINT fk_ua_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_ua_ach FOREIGN KEY (achievement_id) REFERENCES achievements(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ==========================================================================
-- SEED RICH EDUCATIONAL CONTENT (IDEMPOTENT)
-- ==========================================================================

-- Core Java (topics for skill_id = 1)
INSERT IGNORE INTO topic_lessons (topic_id, learning_objectives, simple_explanation, detailed_explanation, real_world_example, syntax_guide, code_example, expected_output, common_mistakes, interview_question, revision_summary)
SELECT t.id,
  'Understand variables, primitive data types, conditionals, and loops.',
  'Java Basics are the building blocks of every Java program: storing data in typed variables and controlling execution flow with if/else and loops.',
  'Java is statically typed — every variable must declare its type (int, double, boolean, String). Control flow directs which code runs based on conditions or repeats work cleanly.',
  'Calculating a student GPA from marks using loops and assigning a grade with if/else.',
  'int x = 10; if (x > 5) { ... } for (int i = 0; i < n; i++) { ... }',
  'int marks = 85;\nString grade = (marks >= 80) ? "A" : "B";\nSystem.out.println("Grade: " + grade);',
  'Grade: A',
  'Using == instead of .equals() when comparing String values; forgetting semicolons.',
  'What is the difference between primitive types and reference types in Java?',
  'Declare clear types, use .equals() for Strings, and keep loops bounded.'
FROM skill_topics t WHERE t.skill_id = 1 AND t.topic_order = 1;

INSERT IGNORE INTO topic_lessons (topic_id, learning_objectives, simple_explanation, detailed_explanation, real_world_example, syntax_guide, code_example, expected_output, common_mistakes, interview_question, revision_summary)
SELECT t.id,
  'Master Encapsulation, Inheritance, Polymorphism, and Abstraction.',
  'OOP organizes code around real-world objects that bundle data (fields) and behavior (methods) safely.',
  'Encapsulation hides fields as private with getters/setters. Inheritance reuses behavior via extends. Polymorphism lets one interface act differently per subtype. Abstraction hides complexity.',
  'A banking app where Account is abstract and SavingsAccount / CurrentAccount override withdraw().',
  'class Student { private String name; public String getName() { return name; } }',
  'class Mentor {\n  void teach() { System.out.println("Teaching peer"); }\n}\nMentor m = new Mentor();\nm.teach();',
  'Teaching peer',
  'Making all fields public (breaks encapsulation); confusing overloading with overriding.',
  'Explain compile-time vs runtime polymorphism with a practical example.',
  'Keep fields private, program to interfaces, and override behavior cleanly.'
FROM skill_topics t WHERE t.skill_id = 1 AND t.topic_order = 2;

INSERT IGNORE INTO topic_lessons (topic_id, learning_objectives, simple_explanation, detailed_explanation, real_world_example, syntax_guide, code_example, expected_output, common_mistakes, interview_question, revision_summary)
SELECT t.id,
  'Handle runtime failures safely with try-catch-finally and custom exceptions.',
  'Exceptions let your program recover gracefully instead of crashing when unexpected errors occur.',
  'Checked exceptions (IOException, SQLException) must be handled or declared; unchecked exceptions (NullPointerException, IllegalArgumentException) happen at runtime.',
  'Handling a missing database connection cleanly in a web API instead of showing a stack trace.',
  'try { ... } catch (Exception ex) { ... } finally { ... }',
  'try {\n  int r = 10 / 2;\n  System.out.println(r);\n} catch (ArithmeticException e) {\n  System.out.println("Cannot divide by zero");\n}',
  '5',
  'Swallowing exceptions in an empty catch block; catching Exception blindly everywhere.',
  'What is the difference between throw and throws, and checked vs unchecked exceptions?',
  'Always handle specific exceptions, log safely without secrets, and release resources.'
FROM skill_topics t WHERE t.skill_id = 1 AND t.topic_order = 3;

INSERT IGNORE INTO topic_lessons (topic_id, learning_objectives, simple_explanation, detailed_explanation, real_world_example, syntax_guide, code_example, expected_output, common_mistakes, interview_question, revision_summary)
SELECT t.id,
  'Choose the right List, Set, or Map for real-world data structures.',
  'Collections give you resizable, ready-made data structures like ArrayList, HashSet, and HashMap.',
  'Use ArrayList for ordered indexed access, HashSet for unique elements, and HashMap for fast key-value lookups (O(1) average).',
  'Storing unique enrolled skill IDs in a Set and mapping userId -> credits in a Map.',
  'List<String> list = new ArrayList<>(); Map<String,Integer> map = new HashMap<>();',
  'List<String> skills = List.of("Java", "SQL", "Spring MVC");\nSystem.out.println("Count: " + skills.size());',
  'Count: 3',
  'Modifying a list inside a for-each loop (ConcurrentModificationException); missing hashCode/equals.',
  'When would you pick HashSet over ArrayList, and how does HashMap handle collisions?',
  'List = ordered/duplicates; Set = unique; Map = key-value lookup.'
FROM skill_topics t WHERE t.skill_id = 1 AND t.topic_order = 4;

INSERT IGNORE INTO topic_lessons (topic_id, learning_objectives, simple_explanation, detailed_explanation, real_world_example, syntax_guide, code_example, expected_output, common_mistakes, interview_question, revision_summary)
SELECT t.id,
  'Write concise data pipelines using lambdas, filter, map, and collect.',
  'Streams process collections declaratively — filter, transform, and summarize data in readable chains.',
  'A Stream does not mutate the original collection. Intermediate ops (filter, map) are lazy; terminal ops (toList, count, reduce) trigger execution.',
  'Filtering only completed topics from an enrollment list and counting them to compute progress %.',
  'items.stream().filter(x -> cond).map(fn).toList();',
  'long done = List.of("COMPLETED","PENDING","COMPLETED").stream()\n  .filter(s -> s.equals("COMPLETED")).count();\nSystem.out.println("Done: " + done);',
  'Done: 2',
  'Reusing a stream after a terminal operation; mutating shared state inside lambdas.',
  'What is the difference between map() and flatMap() in Java Streams?',
  'Streams are lazy, single-use pipelines that make filtering and aggregation clean.'
FROM skill_topics t WHERE t.skill_id = 1 AND t.topic_order = 5;

-- Spring MVC (skill_id = 2)
INSERT IGNORE INTO topic_lessons (topic_id, learning_objectives, simple_explanation, detailed_explanation, real_world_example, syntax_guide, code_example, expected_output, common_mistakes, interview_question, revision_summary)
SELECT t.id,
  'Understand DispatcherServlet, IoC, Controllers, JdbcTemplate, and REST.',
  'Traditional Spring MVC routes every browser request through DispatcherServlet to your Controller, Service, and JdbcTemplate DAO.',
  'Unlike Spring Boot auto-configuration, traditional Spring MVC configures root & servlet contexts explicitly via AppInitializer, RootConfig, and WebConfig — giving complete control and transparency.',
  'SkillBridge AI itself uses DispatcherServlet + ViewResolver for JSP pages and @RestController for /api/v1 JSON APIs.',
  '@Controller / @RestController + @GetMapping / @PostMapping + @RequestParam("name")',
  '@GetMapping("/api/v1/health")\npublic Map<String,String> health() {\n  return Map.of("status", "UP");\n}',
  '{"status":"UP"}',
  'Forgetting explicit @RequestParam names or -parameters flag in Spring 6; mixing ORM assumptions with JdbcTemplate.',
  'How does DispatcherServlet handle a request from browser to JSP or JSON response?',
  'Browser -> DispatcherServlet -> Interceptor -> Controller -> Service -> JdbcTemplate DAO -> MySQL.'
FROM skill_topics t WHERE t.skill_id = 2;

-- MySQL & SQL (skill_id = 3)
INSERT IGNORE INTO topic_lessons (topic_id, learning_objectives, simple_explanation, detailed_explanation, real_world_example, syntax_guide, code_example, expected_output, common_mistakes, interview_question, revision_summary)
SELECT t.id,
  'Design normalized tables, write safe joins, and optimize queries with indexes.',
  'SQL stores structured relational data with foreign keys ensuring integrity and joins combining related tables cleanly.',
  'Normalization removes redundant data (1NF-3NF). Indexes speed up WHERE and JOIN lookups. Parameterized PreparedStatements stop SQL injection.',
  'Joining enrollments with users and skills to display learner and mentor names in one query.',
  'SELECT a.id, b.name FROM table_a a JOIN table_b b ON a.b_id = b.id WHERE a.active = TRUE;',
  'SELECT s.name, COUNT(*) AS learners\nFROM enrollments e JOIN skills s ON e.skill_id = s.id\nGROUP BY s.name;',
  'Spring MVC | 1',
  'Concatenating user input into SQL strings; forgetting WHERE in UPDATE/DELETE.',
  'What is the difference between INNER JOIN and LEFT JOIN?',
  'Normalize schema, index foreign keys, always use prepared statements.'
FROM skill_topics t WHERE t.skill_id = 3;

-- Official Verified Reference Resources (reliable documentation links)
INSERT IGNORE INTO lesson_resources (topic_id, resource_type, title, url, provider, description)
SELECT t.id, 'DOC', 'Oracle Java Tutorials — Official Guide', 'https://docs.oracle.com/javase/tutorial/', 'Oracle', 'Official Java language fundamentals, OOP, Exceptions, and Collections documentation.'
FROM skill_topics t WHERE t.skill_id = 1;

INSERT IGNORE INTO lesson_resources (topic_id, resource_type, title, url, provider, description)
SELECT t.id, 'DOC', 'Spring Framework MVC Reference', 'https://docs.spring.io/spring-framework/reference/web/webmvc.html', 'Spring', 'Official Spring MVC DispatcherServlet, controllers, and REST API documentation.'
FROM skill_topics t WHERE t.skill_id = 2;

INSERT IGNORE INTO lesson_resources (topic_id, resource_type, title, url, provider, description)
SELECT t.id, 'DOC', 'MySQL Official Reference Manual', 'https://dev.mysql.com/doc/refman/8.0/en/', 'MySQL', 'Official guide for SQL syntax, joins, indexes, and InnoDB transactions.'
FROM skill_topics t WHERE t.skill_id = 3;

-- Practice Lab Questions (safe text submissions; no server execution)
INSERT IGNORE INTO topic_practice_questions (topic_id, practice_type, prompt, starter_hint, expected_output, explanation)
SELECT t.id, 'CODE_EXERCISE', 'Write a short Java snippet that stores 3 skill names in an ArrayList and prints only those starting with "J".', 'Use List<String> and startsWith("J").', 'Java', 'Filters elements safely without modifying the original list.'
FROM skill_topics t WHERE t.skill_id = 1;

INSERT IGNORE INTO topic_practice_questions (topic_id, practice_type, prompt, starter_hint, expected_output, explanation)
SELECT t.id, 'SHORT_ANSWER', 'Explain in 2–3 sentences why Spring MVC 6 needs either @RequestParam("name") or the javac -parameters flag.', 'Think about reflection parameter names at runtime.', 'Spring 6 removed LocalVariableTable parameter discovery.', 'Without -parameters or explicit names, Spring throws IllegalArgumentException.'
FROM skill_topics t WHERE t.skill_id = 2;

INSERT IGNORE INTO topic_practice_questions (topic_id, practice_type, prompt, starter_hint, expected_output, explanation)
SELECT t.id, 'SQL_EXERCISE', 'Write a SELECT query (do not run it on production) that lists all ACTIVE enrollments along with learner full_name.', 'JOIN enrollments e ON users u using learner_id.', 'enrollment_id, full_name, status', 'Uses parameterized INNER JOIN filtered by status = ACTIVE.'
FROM skill_topics t WHERE t.skill_id = 3;

-- Learning Groups
INSERT IGNORE INTO learning_groups (skill_id, name, description) VALUES
(1, 'Java Learning Circle', 'Peer practice group for Core Java, OOP, Collections, and Streams.'),
(2, 'Spring MVC Builders', 'Collaborative group building traditional Spring MVC & REST apps.'),
(3, 'SQL Practice Group', 'Daily query modeling, joins, and normalization exercises.');

-- Achievements & Badges
INSERT IGNORE INTO achievements (code, title, description) VALUES
('FIRST_LESSON', 'First Lesson', 'Opened and reviewed your first structured lesson.'),
('TOPIC_MASTER', 'Topic Master', 'Completed your first verified learning topic.'),
('RECOVERY_CHAMPION', 'Recovery Champion', 'Continued learning seamlessly after a mentor handoff.'),
('HELPFUL_MENTOR', 'Helpful Mentor', 'Accepted a peer mentoring request.'),
('PEER_CONTRIBUTOR', 'Peer Contributor', 'Participated in peer skill exchange.');

-- Award sample achievements to demo mentors/learners if present
INSERT IGNORE INTO user_achievements (user_id, achievement_id)
SELECT u.id, a.id FROM users u JOIN achievements a ON a.code = 'HELPFUL_MENTOR' WHERE u.email IN ('arjun@skillbridge.edu', 'karthik@skillbridge.edu', 'priya@skillbridge.edu');

-- Seed sample live session (unique Jitsi room identifier) for active enrollment if none exists
INSERT INTO learning_sessions (enrollment_id, mentor_id, learner_id, topic_id, scheduled_at, duration_minutes, meeting_link, status, session_notes)
SELECT e.id, e.current_mentor_id, e.learner_id,
       (SELECT id FROM skill_topics WHERE skill_id = e.skill_id ORDER BY topic_order LIMIT 1),
       DATE_ADD(NOW(), INTERVAL 2 DAY),
       45,
       CONCAT('https://meet.jit.si/SkillBridge-Demo-E', e.id, '-S', e.skill_id),
       'SCHEDULED',
       'Walkthrough of key concepts, Q&A, and practice review.'
FROM enrollments e
WHERE NOT EXISTS (SELECT 1 FROM learning_sessions ls WHERE ls.enrollment_id = e.id)
LIMIT 3;

-- Seed one sample doubt thread if an active enrollment exists
INSERT INTO doubt_threads (enrollment_id, topic_id, learner_id, mentor_id, question, mentor_reply, status)
SELECT e.id,
       (SELECT id FROM skill_topics WHERE skill_id = e.skill_id ORDER BY topic_order LIMIT 1),
       e.learner_id,
       e.current_mentor_id,
       'When should I use explicit @RequestParam names instead of relying on compiler flags?',
       'Always specify explicit names in @RequestParam and @PathVariable — it works even if someone compiles without -parameters.',
       'ANSWERED'
FROM enrollments e
WHERE NOT EXISTS (SELECT 1 FROM doubt_threads dt WHERE dt.enrollment_id = e.id)
LIMIT 1;
