package com.skillbridge.model;

import java.math.BigDecimal;
import java.time.Instant;

public class User {
    private Long id;
    private String fullName;
    private String email;
    private String passwordHash;
    private String role; // STUDENT or ADMIN
    private String department;
    private Integer academicYear;
    private String preferredLanguage;
    private String bio;
    private int creditsBalance;
    private BigDecimal reliabilityScore;
    private BigDecimal averageRating;
    private int totalRatings;
    private boolean active;
    private boolean mentorAvailable;
    private Instant createdAt;

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPasswordHash() { return passwordHash; }
    public void setPasswordHash(String passwordHash) { this.passwordHash = passwordHash; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public String getDepartment() { return department; }
    public void setDepartment(String department) { this.department = department; }

    public Integer getAcademicYear() { return academicYear; }
    public void setAcademicYear(Integer academicYear) { this.academicYear = academicYear; }

    public String getPreferredLanguage() { return preferredLanguage; }
    public void setPreferredLanguage(String preferredLanguage) { this.preferredLanguage = preferredLanguage; }

    public String getBio() { return bio; }
    public void setBio(String bio) { this.bio = bio; }

    public int getCreditsBalance() { return creditsBalance; }
    public void setCreditsBalance(int creditsBalance) { this.creditsBalance = creditsBalance; }

    public BigDecimal getReliabilityScore() { return reliabilityScore; }
    public void setReliabilityScore(BigDecimal reliabilityScore) { this.reliabilityScore = reliabilityScore; }

    public BigDecimal getAverageRating() { return averageRating; }
    public void setAverageRating(BigDecimal averageRating) { this.averageRating = averageRating; }

    public int getTotalRatings() { return totalRatings; }
    public void setTotalRatings(int totalRatings) { this.totalRatings = totalRatings; }

    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }

    public boolean isMentorAvailable() { return mentorAvailable; }
    public void setMentorAvailable(boolean mentorAvailable) { this.mentorAvailable = mentorAvailable; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
