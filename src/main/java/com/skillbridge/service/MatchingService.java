package com.skillbridge.service;

import com.skillbridge.dao.SkillDao;
import com.skillbridge.dao.UserDao;
import com.skillbridge.model.AvailabilitySlot;
import com.skillbridge.model.MatchResult;
import com.skillbridge.model.User;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

/**
 * Rule-based weighted mentor matching service (NOT a trained ML model).
 * Weights (total 100):
 *  - Skill match: 40
 *  - Proficiency: 20
 *  - Availability overlap: 15
 *  - Reliability score: 10
 *  - Average rating: 10
 *  - Preferred language match: 5
 */
@Service
public class MatchingService {

    public static final double WEIGHT_SKILL = 40.0;
    public static final double WEIGHT_PROFICIENCY = 20.0;
    public static final double WEIGHT_AVAILABILITY = 15.0;
    public static final double WEIGHT_RELIABILITY = 10.0;
    public static final double WEIGHT_RATING = 10.0;
    public static final double WEIGHT_LANGUAGE = 5.0;

    private final SkillDao skillDao;
    private final UserDao userDao;

    public MatchingService(SkillDao skillDao, UserDao userDao) {
        this.skillDao = skillDao;
        this.userDao = userDao;
    }

    public List<MatchResult> findBestMentors(Long learnerId, Long skillId, Long excludeMentorId, int limit) {
        User learner = userDao.findById(learnerId)
                .orElseThrow(() -> new IllegalArgumentException("Learner not found."));
        List<AvailabilitySlot> learnerSlots = userDao.findAvailabilityByUser(learnerId);
        List<SkillDao.MentorCandidate> candidates = skillDao.findEligibleMentorsForSkill(skillId, learnerId, excludeMentorId);

        List<MatchResult> results = new ArrayList<>();
        for (SkillDao.MentorCandidate candidate : candidates) {
            List<AvailabilitySlot> mentorSlots = userDao.findAvailabilityByUser(candidate.mentor().getId());
            results.add(scoreCandidate(learner, learnerSlots, candidate.mentor(), mentorSlots, candidate.proficiency()));
        }
        results.sort(Comparator.comparingDouble(MatchResult::getTotalScore).reversed());
        if (limit > 0 && results.size() > limit) {
            return new ArrayList<>(results.subList(0, limit));
        }
        return results;
    }

    /**
     * Pure deterministic scorer exposed for unit testing edge cases (missing data, zero slots, null ratings).
     */
    public MatchResult scoreCandidate(User learner,
                                      List<AvailabilitySlot> learnerSlots,
                                      User mentor,
                                      List<AvailabilitySlot> mentorSlots,
                                      String proficiency) {
        List<String> reasons = new ArrayList<>();

        // 1. Skill match (candidate already teaches the requested skill)
        double skillScore = WEIGHT_SKILL;
        reasons.add("Teaches requested skill (+40)");

        // 2. Proficiency score
        double proficiencyScore = proficiencyPoints(proficiency);
        reasons.add("Proficiency " + (proficiency == null ? "UNSPECIFIED" : proficiency) + " (+" + format(proficiencyScore) + ")");

        // 3. Availability overlap score
        int overlap = countOverlappingSlots(learnerSlots, mentorSlots);
        double availabilityScore;
        if (learnerSlots == null || learnerSlots.isEmpty() || mentorSlots == null || mentorSlots.isEmpty()) {
            availabilityScore = WEIGHT_AVAILABILITY * 0.4; // neutral fallback when schedule data is missing
            reasons.add("Availability data incomplete; neutral score (+" + format(availabilityScore) + ")");
        } else if (overlap >= 2) {
            availabilityScore = WEIGHT_AVAILABILITY;
            reasons.add(overlap + " overlapping time slots (+" + format(availabilityScore) + ")");
        } else if (overlap == 1) {
            availabilityScore = WEIGHT_AVAILABILITY * 0.7;
            reasons.add("1 overlapping time slot (+" + format(availabilityScore) + ")");
        } else {
            availabilityScore = 0.0;
            reasons.add("No overlapping time slots (+0)");
        }

        // 4. Reliability score (0-100 scaled to 10)
        BigDecimal rel = mentor.getReliabilityScore();
        double reliabilityScore = (rel == null ? 0.75 : clamp(rel.doubleValue() / 100.0, 0.0, 1.0)) * WEIGHT_RELIABILITY;
        reasons.add("Reliability " + (rel == null ? "N/A" : format(rel.doubleValue()) + "%") + " (+" + format(reliabilityScore) + ")");

        // 5. Average rating score (0-5 scaled to 10; neutral 3.5/5 if no ratings yet)
        BigDecimal avgRating = mentor.getAverageRating();
        double ratingValue = (avgRating == null || avgRating.doubleValue() <= 0.0) ? 3.5 : avgRating.doubleValue();
        double ratingScore = clamp(ratingValue / 5.0, 0.0, 1.0) * WEIGHT_RATING;
        reasons.add("Rating " + ((avgRating == null || avgRating.doubleValue() <= 0.0) ? "new mentor" : format(ratingValue) + "/5") + " (+" + format(ratingScore) + ")");

        // 6. Language match
        String lLang = learner.getPreferredLanguage();
        String mLang = mentor.getPreferredLanguage();
        double languageScore = (lLang != null && mLang != null && lLang.equalsIgnoreCase(mLang)) ? WEIGHT_LANGUAGE : 0.0;
        if (languageScore > 0) {
            reasons.add("Shared language: " + mLang + " (+5)");
        }

        double total = round2(skillScore + proficiencyScore + availabilityScore + reliabilityScore + ratingScore + languageScore);

        MatchResult result = new MatchResult();
        result.setMentorId(mentor.getId());
        result.setMentorName(mentor.getFullName());
        result.setDepartment(mentor.getDepartment());
        result.setProficiency(proficiency);
        result.setSkillScore(round2(skillScore));
        result.setProficiencyScore(round2(proficiencyScore));
        result.setAvailabilityScore(round2(availabilityScore));
        result.setReliabilityScore(round2(reliabilityScore));
        result.setRatingScore(round2(ratingScore));
        result.setLanguageScore(round2(languageScore));
        result.setTotalScore(total);
        result.setOverlappingSlots(overlap);
        result.setReasons(reasons);
        result.setExplanation("Score " + format(total) + "/100 — " + String.join("; ", reasons));
        return result;
    }

    private double proficiencyPoints(String proficiency) {
        if (proficiency == null) return WEIGHT_PROFICIENCY * 0.5;
        return switch (proficiency.toUpperCase()) {
            case "EXPERT" -> WEIGHT_PROFICIENCY;
            case "ADVANCED" -> WEIGHT_PROFICIENCY * 0.9;
            case "INTERMEDIATE" -> WEIGHT_PROFICIENCY * 0.7;
            default -> WEIGHT_PROFICIENCY * 0.45;
        };
    }

    int countOverlappingSlots(List<AvailabilitySlot> a, List<AvailabilitySlot> b) {
        if (a == null || b == null || a.isEmpty() || b.isEmpty()) return 0;
        int overlaps = 0;
        for (AvailabilitySlot s1 : a) {
            for (AvailabilitySlot s2 : b) {
                if (s1.getDayOfWeek() == s2.getDayOfWeek()
                        && s1.getStartTime().isBefore(s2.getEndTime())
                        && s2.getStartTime().isBefore(s1.getEndTime())) {
                    overlaps++;
                }
            }
        }
        return overlaps;
    }

    private double clamp(double v, double min, double max) {
        return Math.max(min, Math.min(max, v));
    }

    private double round2(double v) {
        return Math.round(v * 100.0) / 100.0;
    }

    private String format(double v) {
        return String.format("%.1f", round2(v));
    }
}
