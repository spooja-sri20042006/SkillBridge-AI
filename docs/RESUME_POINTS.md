# Resume Points — SkillBridge AI

Use these factual bullet points based only on implemented and verified features:

- Built **SkillBridge AI**, a traditional **Spring MVC 6** (non-Spring Boot) peer skill-exchange platform packaged as a Maven WAR on **Apache Tomcat 10.1**, using **Java 17 bytecode**, **JSP/JSTL**, **JdbcTemplate**, **HikariCP**, and **MySQL** (no Hibernate).
- Designed an **explainable rule-based weighted mentor matching engine** (Skill 40, Proficiency 20, Availability 15, Reliability 10, Rating 10, Language 5) with transparent score breakdowns and neutral fallbacks for missing data.
- Implemented a **Mentor Recovery & Handoff service** that preserves completed topic milestones, isolates remaining topics, and ranks eligible replacement mentors excluding the unavailable mentor.
- Engineered an **atomic virtual credit wallet & ledger** using conditional SQL updates inside `@Transactional` boundaries to prevent negative balances and race conditions.
- Secured the application with **BCrypt password hashing**, HttpOnly session cookies, CSRF form tokens, parameterized SQL queries, JSTL output escaping, and a `SessionAuthInterceptor` enforcing `STUDENT`/`ADMIN` role access.
- Added **REST APIs under `/api/v1`**, MCQ assessment auto-scoring, announcements, complaint resolution, user active/inactive governance, audit trail logging, and CSV enrollment export.
- Verified with **8 JUnit 5 / Mockito unit & MockMvc tests** and live end-to-end smoke testing against MySQL and Tomcat 10.1.
