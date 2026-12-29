# SkillBridge AI

**Intelligent Peer Skill Exchange, Learning Tracking & Recovery Platform**

A traditional **Spring MVC 6** (non-Spring Boot) CSE final-year web application packaged as a Maven WAR on **Apache Tomcat 10.1**, backed by **MySQL** via **JdbcTemplate** & **HikariCP**.

> **Honest Note:** Mentor recommendation uses a deterministic **explainable rule-based weighted scoring algorithm** (not a trained machine learning model).

## Core Features
- **Authentication & Role Security:** Student/Admin roles, BCrypt password hashing (`jBCrypt`), HttpOnly session cookies, CSRF form tokens, `SessionAuthInterceptor` (`401`/`403` enforcement).
- **Explainable Mentor Matching:** Weighted scoring out of 100 — Skill (40), Proficiency (20), Availability Overlap (15), Reliability (10), Rating (10), Preferred Language (5) — with plain-English explanations and neutral fallbacks for missing data.
- **Skill Exchange & Topic-Wise Progress:** Request/accept workflow, ordered syllabus checklists, automatic progress percentage calculation.
- **Mentor Recovery & Handoff:** Preserves completed topics, isolates remaining topics, excludes unavailable mentor, ranks replacement mentors, logs handoff history.
- **Atomic Virtual Credit Wallet:** Conditional SQL balance updates inside `@Transactional` prevent negative balances.
- **Timed MCQ Practice Assessments:** One question at a time, question navigator, countdown timer with auto-submit, server-side scoring, no answer leak prior to submission, attempt history.
- **Announcements, Notifications & Governance:** Admin user active/disable toggle, skill catalog management, complaint resolution, audit log, CSV enrollment export (`/api/v1/admin/reports/enrollments.csv`).

## Tech Stack
- **Backend:** Java 17 compatible bytecode (`--release 17`, `-parameters`), Spring MVC 6.1, Spring JDBC / `JdbcTemplate`, Jackson, `jBCrypt`, HikariCP
- **Frontend:** JSP / JSTL 3.0, Bootstrap 5, modular CSS (`variables`, `base`, `layout`, `components`, `auth`, `dashboard`, `responsive`), Vanilla JS
- **Database:** MySQL 8+ (InnoDB, foreign keys, CHECK constraints, indexes)
- **Server & Build:** Maven WAR, Apache Tomcat 10.1 (Jakarta EE 10 / Servlet 6.0)
- **Testing:** JUnit 5, Mockito, Spring MockMvc

## Architecture
```text
Browser (JSP + JSTL + Modular SaaS CSS + Vanilla JS)
   ├── Page Requests  ──► PageController / HomeController ──► /WEB-INF/views/*.jsp
   └── REST (fetch)   ──► /api/v1/* Controllers           ──► JSON / CSV
                                    │
                         SessionAuthInterceptor
                                    │
         Service Layer (MatchingService, RecoveryService, CreditService, AuthService)
                                    │
          DAO Layer (UserDao, SkillDao, EnrollmentDao, PlatformDao — JdbcTemplate)
                                    │
                         MySQL (skillbridge_ai)
```

## Setup & Deployment
1. **Database:** Run in order on MySQL:
   - `database/01_schema.sql`
   - `database/02_seed.sql`
   - `database/03_upgrade_v2.sql` (non-destructive v2 upgrade)
2. **Credentials (never commit secrets):**
   - Set environment variables: `DB_URL`, `DB_USER`, `DB_PASSWORD`
   - OR copy `src/main/resources/db.example.properties` → `src/main/resources/db.local.properties` (git-ignored).
3. **Build & Test:**
   ```powershell
   mvn clean test package
   ```
4. **Deploy to Apache Tomcat 10.1:**
   Copy `target/skillbridge-ai.war` to `C:\tomcat10\webapps\skillbridge-ai.war` and start Tomcat.
5. **Open:**
   - App: `http://localhost:8080/skillbridge-ai/`
   - Health check: `http://localhost:8080/skillbridge-ai/api/v1/health`

## Verified Test Results
- `mvn clean test package`: **8 tests run, 0 failed, 0 errors, 0 skipped — BUILD SUCCESS**
- Live Tomcat 10.1 + MySQL E2E tests **PASSED**: health (`database: UP`), admin/student/mentor logins, `401`/`403` security guards, live matching (`Arjun Kumar: 92.7`), exchange request → accept, topic progress (`20.00%`), mentor recovery (`preserved=1, remaining=4, status=RECOVERED`), atomic wallet (`50 → 45`), MCQ quiz (`noAnswerLeak=True`), CSV export (`HTTP 200 text/csv;charset=UTF-8`).

## Documentation
- [PROJECT_STATUS.md](docs/PROJECT_STATUS.md)
- [ARCHITECTURE.md](docs/ARCHITECTURE.md)
- [DATABASE_SCHEMA.md](docs/DATABASE_SCHEMA.md)
- [API.md](docs/API.md)
- [TEST_REPORT.md](docs/TEST_REPORT.md)
- [DEMO_GUIDE.md](docs/DEMO_GUIDE.md)
- [INTERVIEW_NOTES.md](docs/INTERVIEW_NOTES.md)
- [RESUME_POINTS.md](docs/RESUME_POINTS.md)

## 🚀 Live Demo

🔗 **https://skillbridge-ai-production-7a7996d0.up.railway.app/login**

> A live full-stack application hosted on Railway.
