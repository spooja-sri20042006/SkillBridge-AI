package com.skillbridge.service;

import com.skillbridge.dao.PlatformDao;
import com.skillbridge.dao.UserDao;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Atomic credits wallet service with ledger logging.
 * Guarantees balance can never become negative using conditional SQL UPDATE.
 */
@Service
public class CreditService {

    private final UserDao userDao;
    private final PlatformDao platformDao;

    public CreditService(UserDao userDao, PlatformDao platformDao) {
        this.userDao = userDao;
        this.platformDao = platformDao;
    }

    @Transactional
    public int applyTransaction(Long userId, Long enrollmentId, String txType, int amount, String description) {
        if (amount == 0) {
            throw new IllegalArgumentException("Transaction amount cannot be zero.");
        }
        int updated = userDao.adjustCreditsAtomically(userId, amount);
        if (updated == 0) {
            throw new IllegalStateException("Insufficient credits balance for this transaction.");
        }
        int newBalance = userDao.getCreditsBalance(userId);
        platformDao.recordCreditTransaction(userId, enrollmentId, txType, amount, newBalance, description);
        return newBalance;
    }

    @Transactional
    public void transferSessionCredits(Long learnerId, Long mentorId, Long enrollmentId, int credits) {
        if (credits <= 0) {
            throw new IllegalArgumentException("Transfer credits must be positive.");
        }
        if (learnerId.equals(mentorId)) {
            throw new IllegalArgumentException("Cannot transfer credits to yourself.");
        }
        applyTransaction(learnerId, enrollmentId, "SESSION_SPEND", -credits, "Session fee for enrollment #" + enrollmentId);
        applyTransaction(mentorId, enrollmentId, "SESSION_EARN", credits, "Teaching reward for enrollment #" + enrollmentId);
    }
}
