<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Admin Console — SkillBridge AI</title>
    <%@ include file="fragments/head.jspf" %>
</head>
<body class="sb-body">
<div class="sb-app-shell">
    <aside class="sb-sidebar" aria-label="Admin navigation">
        <a class="sb-brand mb-4 d-block" href="<c:url value='/admin'/>">SkillBridge <span>AI</span></a>
        <p class="sb-eyebrow px-2 mb-2">Administration</p>
        <a class="sb-side-link active" href="#metrics">Overview</a>
        <a class="sb-side-link" href="#users">Users</a>
        <a class="sb-side-link" href="#add-skill">Skill Catalog</a>
        <a class="sb-side-link" href="#announcements">Announcements</a>
        <a class="sb-side-link" href="#complaints">Complaints</a>
        <a class="sb-side-link" href="#audit">Audit Log</a>
        <div class="mt-auto pt-3 border-top border-secondary">
            <a class="btn btn-sb-outline btn-sb-sm w-100 mb-2" href="<c:url value='/api/v1/admin/reports/enrollments.csv'/>">Export CSV Report</a>
            <form method="post" action="<c:url value='/logout'/>" class="m-0">
                <button type="submit" class="btn btn-sb-primary btn-sb-sm w-100">Sign Out</button>
            </form>
        </div>
    </aside>

    <main class="sb-main">
        <div id="adminBanner" class="d-none" role="status" aria-live="polite"></div>

        <section id="metrics" class="mb-4">
            <p class="sb-eyebrow mb-1">Governance</p>
            <h1 class="h2 mb-3">Platform Overview</h1>
            <div class="row g-3">
                <div class="col-6 col-md-4 col-xl-2"><div class="sb-card p-3"><div class="small sb-muted">Users</div><div class="sb-stat-value"><c:out value="${metrics.totalUsers}"/></div></div></div>
                <div class="col-6 col-md-4 col-xl-2"><div class="sb-card p-3"><div class="small sb-muted">Skills</div><div class="sb-stat-value"><c:out value="${metrics.totalSkills}"/></div></div></div>
                <div class="col-6 col-md-4 col-xl-2"><div class="sb-card p-3"><div class="small sb-muted">Active</div><div class="sb-stat-value"><c:out value="${metrics.activeEnrollments}"/></div></div></div>
                <div class="col-6 col-md-4 col-xl-2"><div class="sb-card p-3"><div class="small sb-muted">Recoveries</div><div class="sb-stat-value"><c:out value="${metrics.recoveryEvents}"/></div></div></div>
                <div class="col-6 col-md-4 col-xl-2"><div class="sb-card p-3"><div class="small sb-muted">Completed</div><div class="sb-stat-value"><c:out value="${metrics.completedEnrollments}"/></div></div></div>
                <div class="col-6 col-md-4 col-xl-2"><div class="sb-card p-3"><div class="small sb-muted">Complaints</div><div class="sb-stat-value"><c:out value="${metrics.openComplaints}"/></div></div></div>
            </div>
        </section>

        <section id="users" class="sb-card p-4 mb-4">
            <h2 class="h5 mb-3">User Management</h2>
            <div class="table-responsive">
                <table class="table sb-table">
                    <thead><tr><th>Name</th><th>Email</th><th>Role</th><th>Credits</th><th>Status</th><th>Action</th></tr></thead>
                    <tbody>
                        <c:forEach items="${users}" var="u">
                            <tr>
                                <td><c:out value="${u.fullName}"/></td>
                                <td class="small sb-muted"><c:out value="${u.email}"/></td>
                                <td><span class="sb-badge"><c:out value="${u.role}"/></span></td>
                                <td><c:out value="${u.creditsBalance}"/></td>
                                <td><span class="sb-badge ${u.active ? 'sb-badge-success' : 'sb-badge-danger'}">${u.active ? 'Active' : 'Disabled'}</span></td>
                                <td>
                                    <button type="button" class="btn btn-sb-outline btn-sb-sm" onclick="toggleUser(<c:out value='${u.id}'/>, ${u.active ? 'false' : 'true'})">
                                        ${u.active ? 'Disable' : 'Activate'}
                                    </button>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </section>

        <div class="row g-4 mb-4">
            <div class="col-lg-6">
                <section id="add-skill" class="sb-card p-4 h-100">
                    <h2 class="h5 mb-3">Add Skill to Catalog</h2>
                    <form id="adminSkillForm" class="vstack gap-2">
                        <select id="catId" class="form-select">
                            <c:forEach items="${categories}" var="cat">
                                <option value="<c:out value='${cat.id}'/>"><c:out value="${cat.name}"/></option>
                            </c:forEach>
                        </select>
                        <input type="text" id="skillName" class="form-control" placeholder="e.g. Spoken English" required>
                        <select id="skillDiff" class="form-select">
                            <option value="BEGINNER">Beginner</option><option value="INTERMEDIATE">Intermediate</option><option value="ADVANCED">Advanced</option>
                        </select>
                        <button type="submit" class="btn btn-sb-primary btn-sb-sm align-self-start">Create Skill</button>
                    </form>
                </section>
            </div>
            <div class="col-lg-6">
                <section id="announcements" class="sb-card p-4 h-100">
                    <h2 class="h5 mb-3">Publish Announcement</h2>
                    <form id="annForm" class="vstack gap-2">
                        <input type="text" id="annTitle" class="form-control" placeholder="Announcement title" required>
                        <textarea id="annBody" class="form-control" rows="2" placeholder="Message visible to students" required></textarea>
                        <button type="submit" class="btn btn-sb-primary btn-sb-sm align-self-start">Publish</button>
                    </form>
                </section>
            </div>
        </div>

        <section id="complaints" class="sb-card p-4 mb-4">
            <h2 class="h5 mb-3">Complaints Queue</h2>
            <c:choose>
                <c:when test="${empty complaints}"><div class="sb-empty">No complaints submitted.</div></c:when>
                <c:otherwise>
                    <div class="table-responsive">
                        <table class="table sb-table">
                            <thead><tr><th>Reporter</th><th>Subject</th><th>Status</th><th>Action</th></tr></thead>
                            <tbody>
                                <c:forEach items="${complaints}" var="comp">
                                    <tr>
                                        <td><c:out value="${comp.reporter_name}"/></td>
                                        <td><c:out value="${comp.subject}"/></td>
                                        <td><span class="sb-badge sb-badge-amber"><c:out value="${comp.status}"/></span></td>
                                        <td>
                                            <c:if test="${comp.status == 'OPEN'}">
                                                <button type="button" class="btn btn-sb-primary btn-sb-sm" onclick="resolveComplaint(<c:out value='${comp.id}'/>)">Mark Resolved</button>
                                            </c:if>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>

        <section id="audit" class="sb-card p-4">
            <h2 class="h5 mb-3">Recent Audit Trail</h2>
            <div class="table-responsive">
                <table class="table sb-table">
                    <thead><tr><th>Time</th><th>Actor</th><th>Action</th><th>Entity</th><th>Details</th></tr></thead>
                    <tbody>
                        <c:forEach items="${auditLogs}" var="log">
                            <tr>
                                <td class="small sb-muted"><c:out value="${log.created_at}"/></td>
                                <td><c:out value="${log.actor_name}"/></td>
                                <td><span class="sb-badge"><c:out value="${log.action}"/></span></td>
                                <td><c:out value="${log.entity_type}"/></td>
                                <td class="small sb-muted"><c:out value="${log.details}"/></td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </section>
    </main>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
<script src="<c:url value='/assets/js/app.js'/>"></script>
<script>
const adminApi = '<c:url value="/api/v1/admin"/>';
const banner = document.getElementById('adminBanner');
document.getElementById('adminSkillForm').addEventListener('submit', async (ev) => {
    ev.preventDefault();
    try {
        await SkillBridge.api(adminApi + '/skills', { method: 'POST', body: JSON.stringify({ categoryId: Number(document.getElementById('catId').value), name: document.getElementById('skillName').value, difficultyLevel: document.getElementById('skillDiff').value, description: '' }) });
        SkillBridge.showBanner(banner, 'Skill added to catalog.', false);
        document.getElementById('skillName').value = '';
    } catch (e) { SkillBridge.showBanner(banner, e.message, true); }
});
document.getElementById('annForm').addEventListener('submit', async (ev) => {
    ev.preventDefault();
    try {
        await SkillBridge.api(adminApi + '/announcements', { method: 'POST', body: JSON.stringify({ title: document.getElementById('annTitle').value, body: document.getElementById('annBody').value }) });
        SkillBridge.showBanner(banner, 'Announcement published.', false);
        ev.target.reset();
    } catch (e) { SkillBridge.showBanner(banner, e.message, true); }
});
async function toggleUser(id, active) {
    try {
        await SkillBridge.api(adminApi + '/users/' + id + '/status', { method: 'PUT', body: JSON.stringify({ active }) });
        location.reload();
    } catch (e) { SkillBridge.showBanner(banner, e.message, true); }
}
async function resolveComplaint(id) {
    try {
        await SkillBridge.api(adminApi + '/complaints/' + id + '/resolve', { method: 'PUT', body: JSON.stringify({ status: 'RESOLVED', adminNote: 'Resolved via admin console' }) });
        location.reload();
    } catch (e) { SkillBridge.showBanner(banner, e.message, true); }
}
</script>
</body>
</html>
