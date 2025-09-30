package Util;

import java.security.SecureRandom;
import java.util.Base64;

public class SecurityUtils {
    private static final int TOKEN_LENGTH = 32;
    private static final SecureRandom random = new SecureRandom();

    public static String generateCSRFToken() {
        byte[] token = new byte[TOKEN_LENGTH];
        random.nextBytes(token);
        return Base64.getEncoder().encodeToString(token);
    }

    public static boolean validateCSRFToken(String submittedToken, String sessionToken) {
        if (submittedToken == null || sessionToken == null) {
            return false;
        }
        return submittedToken.equals(sessionToken);
    }
}