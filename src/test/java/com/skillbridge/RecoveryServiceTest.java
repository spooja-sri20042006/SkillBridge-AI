package com.skillbridge;

import com.skillbridge.dao.EnrollmentDao;
import com.skillbridge.dao.PlatformDao;
import com.skillbridge.dao.UserDao;
import com.skillbridge.model.Enrollment;
import com.skillbridge.model.MatchResult;
import com.skillbridge.model.RecoveryPlan;
import com.skillbridge.model.TopicProgress;
import com.skillbridge.service.MatchingService;
import com.skillbridge.service.RecoveryService;
import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class RecoveryServiceTest {

    @Test
    void preservesCompletedTopicsAndExcludesUnavailableMentor() {
        EnrollmentDao enrollmentDao = mock(EnrollmentDao.class);
        MatchingService matchingService = mock(MatchingService.class);
        UserDao userDao = mock(UserDao.class);
        PlatformDao platformDao = mock(PlatformDao.class);

        Enrollment enrollment = new Enrollment();
        enrollment.setId(10L);
        enrollment.setLearnerId(5L);
        enrollment.setCurrentMentorId(2L);
        enrollment.setSkillId(1L);
        enrollment.setSkillName("Core Java");

        TopicProgress t1 = new TopicProgress();
        t1.setTopicId(101L);
        t1.setTopicTitle("Basics");
        t1.setStatus("COMPLETED");

        TopicProgress t2 = new TopicProgress();
        t2.setTopicId(102L);
        t2.setTopicTitle("OOP");
        t2.setStatus("PENDING");

        MatchResult alt = new MatchResult();
        alt.setMentorId(4L);
        alt.setMentorName("Karthik S");
        alt.setTotalScore(91.5);

        when(enrollmentDao.findEnrollmentById(10L)).thenReturn(Optional.of(enrollment));
        when(enrollmentDao.findTopicProgress(10L)).thenReturn(List.of(t1, t2));
        when(matchingService.findBestMentors(5L, 1L, 2L, 3)).thenReturn(List.of(alt));

        RecoveryService service = new RecoveryService(enrollmentDao, matchingService, userDao, platformDao);
        RecoveryPlan plan = service.buildRecoveryPlan(10L, 3);

        assertEquals("READY", plan.getStatus());
        assertEquals(1, plan.getCompletedTopicsCount());
        assertEquals(1, plan.getRemainingTopicsCount());
        assertEquals(102L, plan.getRemainingTopics().get(0).getTopicId());
        assertEquals(4L, plan.getRecommendedMentors().get(0).getMentorId());
    }
}
