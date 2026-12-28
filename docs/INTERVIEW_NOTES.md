# Interview & Viva Notes — SkillBridge AI

1. **Why traditional Spring MVC instead of Spring Boot?**
   To demonstrate deep understanding of servlet lifecycle, `DispatcherServlet`, `AbstractAnnotationConfigDispatcherServletInitializer`, root vs servlet `ApplicationContext`, `ViewResolver`, and manual `HikariCP`/`JdbcTemplate` wiring.

2. **Why `JdbcTemplate` instead of Hibernate/JPA?**
   Gives full control over SQL performance, explicit prepared statements, and atomic conditional updates like preventing negative credit balances in one query without ORM overhead.

3. **Is your matching engine real Machine Learning?**
   No — be honest! It is a **deterministic rule-based weighted scoring engine** (Skill 40, Proficiency 20, Availability 15, Reliability 10, Rating 10, Language 5). That makes every score transparent, explainable, and free of cold-start bias for a campus dataset.

4. **How do you prevent race conditions in the credits wallet?**
   We execute `UPDATE users SET credits_balance = credits_balance + ? WHERE id = ? AND (credits_balance + ?) >= 0` inside `@Transactional`. If 0 rows are affected, the transaction throws `IllegalStateException` and rolls back.

5. **How does Mentor Recovery preserve learning?**
   `enrollment_topic_progress` tracks each topic independently. When reassigning a mentor, only rows where `status <> 'COMPLETED'` are reassigned to the new mentor; completed topics remain preserved with the original mentor's history.

6. **How is the app secured?**
   BCrypt password hashing, HttpOnly session cookies, `SessionAuthInterceptor` enforcing authentication and `ADMIN` role authorization, CSRF tokens on JSP forms, parameterized SQL queries, and JSTL `<c:out>` escaping against XSS.
