package com.skillbridge.service;

import com.skillbridge.dao.PlatformDao;
import com.skillbridge.dao.UserDao;
import com.skillbridge.model.User;
import com.skillbridge.security.PasswordService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;

@Service
public class AuthService {

    private static final int WELCOME_CREDITS = 50;

    private final UserDao userDao;
    private final PlatformDao platformDao;
    private final PasswordService passwordService;

    public AuthService(UserDao userDao, PlatformDao platformDao, PasswordService passwordService) {
        this.userDao = userDao;
        this.platformDao = platformDao;
        this.passwordService = passwordService;
    }

    @Transactional
    public User register(String fullName, String email, String plainPassword,
                         String department, Integer academicYear, String preferredLanguage) {
        if (fullName == null || fullName.isBlank()) {
            throw new IllegalArgumentException("Full name is required.");
        }
        if (email == null || !email.contains("@")) {
            throw new IllegalArgumentException("A valid email address is required.");
        }
        if (userDao.findByEmail(email).isPresent()) {
            throw new IllegalStateException("An account with this email already exists.");
        }

        User user = new User();
        user.setFullName(fullName.trim());
        user.setEmail(email.trim().toLowerCase());
        user.setPasswordHash(passwordService.hash(plainPassword));
        user.setRole("STUDENT");
        user.setDepartment(department);
        user.setAcademicYear(academicYear);
        user.setPreferredLanguage(preferredLanguage == null || preferredLanguage.isBlank() ? "English" : preferredLanguage.trim());
        user.setCreditsBalance(WELCOME_CREDITS);

        Long id = userDao.createUser(user);
        user.setId(id);

        platformDao.recordCreditTransaction(id, null, "WELCOME_BONUS", WELCOME_CREDITS, WELCOME_CREDITS,
                "Welcome credits for joining SkillBridge AI");
        platformDao.createNotification(id, "Welcome to SkillBridge AI!",
                "You received " + WELCOME_CREDITS + " starter credits. Add your skills and availability to get matched.", "INFO");
        platformDao.logAudit(id, "USER_REGISTERED", "USER", id, "Registered student account");
        return user;
    }

    public Optional<User> authenticate(String email, String plainPassword) {
        if (email == null || plainPassword == null) {
            return Optional.empty();
        }
        Optional<User> opt = userDao.findByEmail(email.trim());
        if (opt.isEmpty()) {
            return Optional.empty();
        }
        User user = opt.get();
        if (!user.isActive()) {
            return Optional.empty();
        }
        if (!passwordService.matches(plainPassword, user.getPasswordHash())) {
            return Optional.empty();
        }
        return Optional.of(user);
    }
}
