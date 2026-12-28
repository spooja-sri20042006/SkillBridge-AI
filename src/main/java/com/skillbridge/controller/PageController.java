package com.skillbridge.controller;

import com.skillbridge.dao.EnrollmentDao;
import com.skillbridge.dao.PlatformDao;
import com.skillbridge.dao.SkillDao;
import com.skillbridge.dao.UserDao;
import com.skillbridge.model.User;
import com.skillbridge.security.CsrfUtil;
import com.skillbridge.security.SessionAuthInterceptor;
import com.skillbridge.service.AuthService;
import jakarta.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.Optional;

@Controller
public class PageController {

    private final AuthService authService;
    private final UserDao userDao;
    private final SkillDao skillDao;
    private final EnrollmentDao enrollmentDao;
    private final PlatformDao platformDao;

    public PageController(AuthService authService, UserDao userDao, SkillDao skillDao,
                          EnrollmentDao enrollmentDao, PlatformDao platformDao) {
        this.authService = authService;
        this.userDao = userDao;
        this.skillDao = skillDao;
        this.enrollmentDao = enrollmentDao;
        this.platformDao = platformDao;
    }

    @GetMapping("/login")
    public String loginPage(HttpSession session, Model model) {
        model.addAttribute("csrfToken", CsrfUtil.getOrCreateToken(session));
        return "login";
    }

    @PostMapping("/login")
    public String doLogin(@RequestParam("email") String email,
                          @RequestParam("password") String password,
                          @RequestParam(name = CsrfUtil.PARAM_NAME) String csrfToken,
                          HttpSession session,
                          Model model) {
        if (!CsrfUtil.isValid(session, csrfToken)) {
            model.addAttribute("error", "Invalid session token. Please refresh and try again.");
            model.addAttribute("csrfToken", CsrfUtil.getOrCreateToken(session));
            return "login";
        }
        Optional<User> opt = authService.authenticate(email, password);
        if (opt.isEmpty()) {
            model.addAttribute("error", "Invalid email or password.");
            model.addAttribute("csrfToken", CsrfUtil.getOrCreateToken(session));
            return "login";
        }
        User user = opt.get();
        session.setAttribute(SessionAuthInterceptor.SESSION_USER_ID, user.getId());
        session.setAttribute(SessionAuthInterceptor.SESSION_USER_NAME, user.getFullName());
        session.setAttribute(SessionAuthInterceptor.SESSION_USER_ROLE, user.getRole());
        return "ADMIN".equals(user.getRole()) ? "redirect:/admin" : "redirect:/dashboard";
    }

    @GetMapping("/register")
    public String registerPage(HttpSession session, Model model) {
        model.addAttribute("csrfToken", CsrfUtil.getOrCreateToken(session));
        return "register";
    }

    @PostMapping("/register")
    public String doRegister(@RequestParam("fullName") String fullName,
                             @RequestParam("email") String email,
                             @RequestParam("password") String password,
                             @RequestParam(name = "department", required = false) String department,
                             @RequestParam(name = "academicYear", required = false) Integer academicYear,
                             @RequestParam(name = "preferredLanguage", defaultValue = "English") String preferredLanguage,
                             @RequestParam(name = CsrfUtil.PARAM_NAME) String csrfToken,
                             HttpSession session,
                             Model model) {
        if (!CsrfUtil.isValid(session, csrfToken)) {
            model.addAttribute("error", "Invalid session token. Please refresh and try again.");
            model.addAttribute("csrfToken", CsrfUtil.getOrCreateToken(session));
            return "register";
        }
        try {
            User user = authService.register(fullName, email, password, department, academicYear, preferredLanguage);
            session.setAttribute(SessionAuthInterceptor.SESSION_USER_ID, user.getId());
            session.setAttribute(SessionAuthInterceptor.SESSION_USER_NAME, user.getFullName());
            session.setAttribute(SessionAuthInterceptor.SESSION_USER_ROLE, user.getRole());
            return "redirect:/dashboard";
        } catch (IllegalArgumentException | IllegalStateException ex) {
            model.addAttribute("error", ex.getMessage());
            model.addAttribute("csrfToken", CsrfUtil.getOrCreateToken(session));
            return "register";
        }
    }

    @PostMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/";
    }

    @GetMapping("/dashboard")
    public String dashboard(HttpSession session, Model model) {
        Long userId = (Long) session.getAttribute(SessionAuthInterceptor.SESSION_USER_ID);
        User user = userDao.findById(userId).orElse(null);
        model.addAttribute("user", user);
        model.addAttribute("skills", skillDao.findAllActiveSkills(null, null));
        model.addAttribute("userSkills", skillDao.findUserSkills(userId));
        model.addAttribute("learningEnrollments", enrollmentDao.findEnrollmentsForLearner(userId));
        model.addAttribute("mentoringEnrollments", enrollmentDao.findActiveEnrollmentsForMentor(userId));
        model.addAttribute("notifications", platformDao.findNotificationsForUser(userId));
        model.addAttribute("csrfToken", CsrfUtil.getOrCreateToken(session));
        return "dashboard";
    }

    @GetMapping("/admin")
    public String admin(HttpSession session, Model model) {
        model.addAttribute("metrics", platformDao.getAdminMetrics());
        model.addAttribute("users", userDao.findAllUsers());
        model.addAttribute("complaints", platformDao.findAllComplaints());
        model.addAttribute("auditLogs", platformDao.findRecentAuditLogs());
        model.addAttribute("categories", skillDao.findAllCategories());
        model.addAttribute("csrfToken", CsrfUtil.getOrCreateToken(session));
        return "admin";
    }
}
