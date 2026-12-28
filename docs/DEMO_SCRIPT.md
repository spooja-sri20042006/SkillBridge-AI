# Live Demo Script — SkillBridge AI

1. **Open Landing Page** (`/`) — highlight the problem (peer learning stops when mentors drop out), tech stack (traditional Spring MVC, no Spring Boot), and click **Check System Status** (`/api/v1/health`).
2. **Register / Login** (`/register` or `/login`) — show starter **50 credits** awarded atomically and logged in `credit_transactions`.
3. **Rule-Based Mentor Matching** (`/dashboard`) — select *Spring MVC* and click **Find Mentors** to show weighted score breakdown (`40/20/15/10/10/5`) and plain-English explanation.
4. **Exchange & Enrollment** — send a request, mentor accepts → `enrollments` row and ordered `enrollment_topic_progress` rows created automatically.
5. **Topic Progress & Atomic Credits** — mark Topic 1 & 2 `COMPLETED` → progress bar updates, 5 credits transfer per completed topic without risking negative balance.
6. **Star Feature — Mentor Recovery** — trigger Mentor Unavailable on the enrollment → show `completedTopics` preserved, `remainingTopics` isolated, and replacement mentor ranked excluding the unavailable mentor.
7. **Admin Console** (`/admin`) — display live metrics, complaints queue, and audit trail showing `RECOVERY_TRIGGERED` / `RECOVERY_ASSIGNED`.
