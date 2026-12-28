# REST API Reference (`/api/v1`)

All endpoints return JSON. Protected endpoints require an active authenticated session cookie (`401 Unauthorized` otherwise). Admin endpoints require role `ADMIN` (`403 Forbidden`).

## Public
| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/api/v1/health` | Application & DB health check |
| `POST` | `/api/v1/auth/register` | Register a student account (+50 welcome credits) |
| `POST` | `/api/v1/auth/login` | Authenticate with email/password, creates session |
| `GET` | `/api/v1/categories` | List skill categories |
| `GET` | `/api/v1/skills?q=&categoryId=` | Search/filter active skills |
| `GET` | `/api/v1/skills/{id}/topics` | Ordered syllabus topics for a skill |

## Authenticated (STUDENT / ADMIN)
| Method | Path | Description |
|--------|------|-------------|
| `POST` | `/api/v1/auth/logout` | Invalidate current session |
| `GET` | `/api/v1/auth/me` | Current user profile |
| `GET/POST` | `/api/v1/profile/skills` | List or upsert user's `TEACH`/`LEARN` skills |
| `GET/PUT` | `/api/v1/profile/availability` | Get or replace weekly availability slots |
| `GET` | `/api/v1/matches?skillId=&limit=&excludeMentorId=` | Ranked mentor recommendations with explanations |
| `GET/POST` | `/api/v1/requests` | List incoming/outgoing or create exchange request |
| `POST` | `/api/v1/requests/{id}/accept` | Accept request & auto-create enrollment + topics |
| `POST` | `/api/v1/requests/{id}/reject` | Reject exchange request |
| `GET` | `/api/v1/enrollments` | Active learning & mentoring enrollments |
| `GET` | `/api/v1/enrollments/{id}` | Enrollment detail with topic-wise progress |
| `PUT` | `/api/v1/enrollments/{id}/topics/{topicId}` | Update topic status (`PENDING`/`IN_PROGRESS`/`COMPLETED`); transfers 5 credits atomically on completion |
| `POST` | `/api/v1/enrollments/{id}/sessions` | Schedule a learning session |
| `GET` | `/api/v1/recovery/{enrollmentId}/plan` | View preserved completed vs remaining topics + ranked replacement mentors |
| `POST` | `/api/v1/recovery/{enrollmentId}/trigger` | Mark mentor unavailable & record recovery event |
| `POST` | `/api/v1/recovery/{enrollmentId}/assign` | Assign replacement mentor for remaining topics only |
| `GET` | `/api/v1/wallet` | Credits balance and ledger history |
| `POST` | `/api/v1/reviews` | Submit 1–5 rating and recalculate mentor average |
| `POST` | `/api/v1/assessments` | Record topic assessment score |
| `GET` | `/api/v1/notifications` | Recent notifications |
| `POST` | `/api/v1/notifications/{id}/read` | Mark notification read |
| `POST` | `/api/v1/complaints` | Submit complaint for admin review |

## Admin Only
| Method | Path | Description |
|--------|------|-------------|
| `GET` | `/api/v1/admin/metrics` | Dashboard counts |
| `GET` | `/api/v1/admin/complaints` | All complaints |
| `GET` | `/api/v1/admin/audit-logs` | Recent audit trail |
| `POST` | `/api/v1/admin/skills` | Add new skill to catalog |
