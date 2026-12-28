<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Register — SkillBridge AI</title>
    <%@ include file="fragments/head.jspf" %>
</head>
<body class="sb-body">
<div class="sb-auth-shell">
    <aside class="sb-auth-visual">
        <div><a class="sb-brand" href="<c:url value='/'/>">SkillBridge <span>AI</span></a></div>
        <div>
            <p class="sb-eyebrow mb-2">Starter Credits</p>
            <h2 class="display-6 mb-3">Start with 50 free skill credits.</h2>
            <p class="sb-muted small mb-0">Teach your strengths to earn credits, learn new subjects from peers, and keep every completed topic safe.</p>
        </div>
    </aside>

    <main class="sb-auth-panel">
        <div class="sb-auth-card">
            <p class="sb-eyebrow mb-1">Student Registration</p>
            <h1 class="h3 mb-4">Create your account</h1>

            <c:if test="${not empty error}">
                <div class="sb-alert sb-alert-error mb-3" role="alert"><c:out value="${error}"/></div>
            </c:if>

            <form method="post" action="<c:url value='/register'/>">
                <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
                <div class="mb-3">
                    <label for="fullName" class="sb-label d-block">Full Name</label>
                    <input type="text" id="fullName" name="fullName" class="form-control" placeholder="Pooja R" required>
                </div>
                <div class="mb-3">
                    <label for="email" class="sb-label d-block">College Email</label>
                    <input type="email" id="email" name="email" class="form-control" placeholder="name@college.edu" required autocomplete="email">
                </div>
                <div class="mb-3">
                    <label for="password" class="sb-label d-block">Password (minimum 8 characters)</label>
                    <div class="sb-pw-toggle">
                        <input type="password" id="password" name="password" class="form-control pe-5" minlength="8" required autocomplete="new-password">
                        <button type="button" class="sb-pw-btn" onclick="togglePw('password', this)">Show</button>
                    </div>
                </div>
                <div class="row g-2 mb-4">
                    <div class="col-md-5">
                        <label for="department" class="sb-label d-block">Department</label>
                        <input type="text" id="department" name="department" class="form-control" placeholder="CSE">
                    </div>
                    <div class="col-md-3">
                        <label for="academicYear" class="sb-label d-block">Year</label>
                        <select id="academicYear" name="academicYear" class="form-select">
                            <option value="1">1</option><option value="2">2</option><option value="3">3</option><option value="4" selected>4</option>
                        </select>
                    </div>
                    <div class="col-md-4">
                        <label for="preferredLanguage" class="sb-label d-block">Language</label>
                        <select id="preferredLanguage" name="preferredLanguage" class="form-select">
                            <option value="English">English</option><option value="Tamil">Tamil</option><option value="Hindi">Hindi</option><option value="Telugu">Telugu</option>
                        </select>
                    </div>
                </div>
                <button type="submit" class="btn btn-sb-primary w-100">Create Account</button>
            </form>

            <hr class="sb-divider">
            <p class="text-center sb-muted small mb-0">
                Already registered? <a href="<c:url value='/login'/>" class="fw-semibold text-decoration-none">Sign in</a>
            </p>
        </div>
    </main>
</div>
<script>
function togglePw(id, btn) {
    const el = document.getElementById(id);
    const show = el.type === 'password';
    el.type = show ? 'text' : 'password';
    btn.textContent = show ? 'Hide' : 'Show';
}
</script>
</body>
</html>
