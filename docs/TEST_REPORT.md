# Test Report — SkillBridge AI

Date: 2026-12-28  
Environment: JDK 23.0.1 compiling with `--release 17` (`-parameters`), Apache Maven 3.9.12, Apache Tomcat 10.1, MySQL (`localhost:3306/skillbridge_ai`)

## 1. Automated Unit Tests (`mvn clean test package`)
| Test Class | Tests Run | Failures | Errors | Skipped | What Is Verified |
|------------|-----------|----------|--------|---------|------------------|
| `HealthApiControllerTest` | 2 | 0 | 0 | 0 | `/api/v1/health` returns `UP` when DB responds and `UNAVAILABLE` on DB exception |
| `MatchingServiceTest` | 2 | 0 | 0 | 0 | Weighted score formula (40/20/15/10/10/5 = 100) & missing availability / null rating fallback |
| `PageControllerBindingTest` | 1 | 0 | 0 | 0 | `GET /register` (`200`) and `POST /register` (`302 -> /dashboard`) explicit parameter binding |
| `PasswordServiceTest` | 2 | 0 | 0 | 0 | BCrypt hashing, verification, mismatch rejection & min 8-char password |
| `RecoveryServiceTest` | 1 | 0 | 0 | 0 | Preserves completed topics, isolates remaining topics, excludes unavailable mentor |
| **Total** | **8** | **0** | **0** | **0** | **BUILD SUCCESS** |

## 2. Live Integration Verification (Tomcat 10.1 + MySQL)
| Check | Result |
|-------|--------|
| `GET /api/v1/health` | HTTP `200` — `{"status":"UP","database":"UP"}` |
| `GET /login` | HTTP `200` |
| Unauthenticated `GET /dashboard` | Redirected to `/login` |
| Unauthenticated `GET /api/v1/auth/me` | HTTP `401` |
| Unauthenticated `GET /api/v1/admin/metrics` | HTTP `401` |
| `GET /api/v1/skills` & `/categories` | HTTP `200` (seeded MySQL rows) |
| `POST /api/v1/auth/register` | HTTP `201` — `id=7`, `role=STUDENT`, `credits=50` |
| `GET /api/v1/wallet` | `balance=50`, `txCount=1` |
| `POST /api/v1/profile/skills` | `Skill profile updated.` |
| `PUT /api/v1/profile/availability` | `Availability slots updated. count=1` |
| `GET /api/v1/matches?skillId=2&limit=5` | `3` mentors ranked; top `Arjun Kumar` score `92.7` |
| `GET /api/v1/admin/metrics` as `STUDENT` | HTTP `403` (Forbidden) |
| `POST /api/v1/auth/logout` | Session invalidated; subsequent `/me` returns `401` |
| `POST /api/v1/auth/login` (wrong password) | HTTP `401` |
| `POST /api/v1/auth/login` (valid password) | HTTP `200` (`id=7`) |
| `GET /api/v1/notifications` | `count=1` |

## Not Yet End-to-End Tested Live
- Full two-student browser flow for Exchange Request Accept -> Topic Completion credit transfer -> Mentor Recovery Handoff -> Admin complaint resolution.
