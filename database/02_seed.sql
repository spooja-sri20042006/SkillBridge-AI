-- SkillBridge AI — Demo Seed Data (Phase 2)
-- Demo password for all seeded accounts (BCrypt hash of 'SkillBridge@123' should be updated/verified by app seeder or replace with valid BCrypt hash).

USE skillbridge_ai;

INSERT INTO skill_categories (name, description) VALUES
('Programming', 'Core programming languages and software engineering'),
('Web Development', 'Frontend, backend, and full-stack web technologies'),
('Data & Databases', 'SQL, relational databases, and data structures'),
('Career & Soft Skills', 'Communication, resume building, and interview prep');

INSERT INTO skills (category_id, name, description, difficulty_level) VALUES
(1, 'Core Java', 'OOP, Collections, Exceptions, Streams and Multithreading', 'BEGINNER'),
(2, 'Spring MVC', 'Traditional Spring MVC with DispatcherServlet, JSP, and REST APIs', 'INTERMEDIATE'),
(3, 'MySQL & SQL', 'Schema design, joins, indexing, transactions, and optimization', 'BEGINNER'),
(1, 'Data Structures & Algorithms', 'Arrays, Linked Lists, Trees, Graphs, and Problem Solving', 'INTERMEDIATE'),
(4, 'Technical Interview Prep', 'System basics, HR questions, and coding interview strategy', 'BEGINNER');

-- Ordered topics for Core Java
INSERT INTO skill_topics (skill_id, topic_order, title, summary, estimated_minutes) VALUES
(1, 1, 'Java Basics & Syntax', 'Variables, data types, control flow, and loops', 45),
(1, 2, 'OOP Principles', 'Classes, objects, inheritance, polymorphism, encapsulation, abstraction', 60),
(1, 3, 'Exception Handling', 'try-catch-finally, checked vs unchecked, custom exceptions', 45),
(1, 4, 'Collections Framework', 'List, Set, Map, iterators, and comparators', 60),
(1, 5, 'Java 8+ Streams & Lambdas', 'Functional interfaces, stream pipelines, map/filter/reduce', 60);

-- Ordered topics for Spring MVC
INSERT INTO skill_topics (skill_id, topic_order, title, summary, estimated_minutes) VALUES
(2, 1, 'Spring Core & IoC', 'Dependency Injection, Beans, ApplicationContext', 45),
(2, 2, 'DispatcherServlet & Config', 'WebApplicationInitializer, ViewResolver, HandlerMapping', 60),
(2, 3, 'Controllers & JSP/JSTL', 'Request mapping, form binding, JSTL tags, validation', 60),
(2, 4, 'JdbcTemplate & Transactions', 'Prepared statements, RowMapper, @Transactional', 60),
(2, 5, 'REST APIs with JSON', '@RestController, HTTP status codes, exception handling', 60);

-- Ordered topics for MySQL & SQL
INSERT INTO skill_topics (skill_id, topic_order, title, summary, estimated_minutes) VALUES
(3, 1, 'ER Modeling & Normalization', '1NF, 2NF, 3NF, primary and foreign keys', 45),
(3, 2, 'CRUD & Filtering', 'SELECT, INSERT, UPDATE, DELETE, WHERE, ORDER BY', 45),
(3, 3, 'Joins & Subqueries', 'INNER, LEFT, RIGHT joins, correlated subqueries', 60),
(3, 4, 'Indexes & Query Performance', 'B-tree indexes, EXPLAIN, composite keys', 60);

-- Ordered topics for DSA
INSERT INTO skill_topics (skill_id, topic_order, title, summary, estimated_minutes) VALUES
(4, 1, 'Time & Space Complexity', 'Big-O analysis and recursion basics', 45),
(4, 2, 'Arrays & Strings', 'Two pointers, sliding window, prefix sums', 60),
(4, 3, 'Stacks, Queues & Linked Lists', 'Pointer manipulation and classic patterns', 60),
(4, 4, 'Trees & Graphs', 'BFS, DFS, binary search trees', 75);

-- Ordered topics for Interview Prep
INSERT INTO skill_topics (skill_id, topic_order, title, summary, estimated_minutes) VALUES
(5, 1, 'Resume & Project Storytelling', 'STAR method and quantifying impact', 45),
(5, 2, 'Core CS Rapid Revision', 'OS, DBMS, CN, OOP interview questions', 60),
(5, 3, 'Mock Technical Interview', 'Live coding walkthrough and feedback', 60);

-- Valid BCrypt hash of demo password 'SkillBridge@123' (generated with jBCrypt 0.4, cost 10).
INSERT INTO users (full_name, email, password_hash, role, department, academic_year, preferred_language, bio, credits_balance, reliability_score, average_rating, total_ratings, is_mentor_available) VALUES
('Admin User', 'admin@skillbridge.edu', '$2a$10$/Naww7oonLWcVQty6HiqeOJeSQIeTMSyXi9pe67ZjlkcHvT611bey', 'ADMIN', 'CSE', 4, 'English', 'Platform administrator', 100, 100.00, 5.00, 1, FALSE),
('Arjun Kumar', 'arjun@skillbridge.edu', '$2a$10$/Naww7oonLWcVQty6HiqeOJeSQIeTMSyXi9pe67ZjlkcHvT611bey', 'STUDENT', 'CSE', 4, 'Tamil', 'Java & Spring MVC mentor', 80, 96.00, 4.80, 12, TRUE),
('Priya Nair', 'priya@skillbridge.edu', '$2a$10$/Naww7oonLWcVQty6HiqeOJeSQIeTMSyXi9pe67ZjlkcHvT611bey', 'STUDENT', 'IT', 3, 'English', 'SQL and Backend developer', 65, 92.50, 4.60, 8, TRUE),
('Karthik S', 'karthik@skillbridge.edu', '$2a$10$/Naww7oonLWcVQty6HiqeOJeSQIeTMSyXi9pe67ZjlkcHvT611bey', 'STUDENT', 'CSE', 4, 'Tamil', 'Competitive programmer & Java peer tutor', 70, 94.00, 4.70, 10, TRUE),
('Pooja R', 'pooja@skillbridge.edu', '$2a$10$/Naww7oonLWcVQty6HiqeOJeSQIeTMSyXi9pe67ZjlkcHvT611bey', 'STUDENT', 'CSE', 3, 'Tamil', 'Learning Spring MVC & DSA, teaching SQL basics', 50, 98.00, 4.90, 3, TRUE);

-- Teaching & Learning skill mappings
INSERT INTO user_skills (user_id, skill_id, skill_role, proficiency, years_or_months_exp, is_available) VALUES
(2, 1, 'TEACH', 'ADVANCED', 24, TRUE),
(2, 2, 'TEACH', 'ADVANCED', 18, TRUE),
(3, 2, 'TEACH', 'INTERMEDIATE', 12, TRUE),
(3, 3, 'TEACH', 'ADVANCED', 20, TRUE),
(4, 1, 'TEACH', 'ADVANCED', 22, TRUE),
(4, 4, 'TEACH', 'EXPERT', 30, TRUE),
(4, 2, 'TEACH', 'INTERMEDIATE', 10, TRUE),
(5, 3, 'TEACH', 'INTERMEDIATE', 8, TRUE),
(5, 2, 'LEARN', 'BEGINNER', 1, TRUE),
(5, 4, 'LEARN', 'BEGINNER', 2, TRUE);

-- Availability slots (1=Mon .. 7=Sun)
INSERT INTO availability_slots (user_id, day_of_week, start_time, end_time) VALUES
(2, 1, '18:00:00', '20:00:00'),
(2, 3, '18:00:00', '20:00:00'),
(3, 1, '18:30:00', '20:30:00'),
(3, 5, '17:00:00', '19:00:00'),
(4, 1, '18:00:00', '21:00:00'),
(4, 3, '19:00:00', '21:00:00'),
(5, 1, '18:00:00', '20:00:00'),
(5, 3, '18:30:00', '20:30:00');
