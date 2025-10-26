package Util;

import dao.ActivityLogDAO;
import model.ActivityLog;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

/**
 * Utility class for logging user activities
 */
public class ActivityLogger {
    private static ActivityLogDAO activityDAO = new ActivityLogDAO();
    
    public static void logLogin(HttpServletRequest request, String username, boolean success) {
        String activity = success ? "LOGIN_SUCCESS" : "LOGIN_FAILED";
        String status = success ? "SUCCESS" : "FAILED";
        logActivity(request, username, activity, status);
    }
    
    public static void logLogout(HttpServletRequest request, String username) {
        logActivity(request, username, "LOGOUT", "SUCCESS");
    }
    
    public static void logBooking(HttpServletRequest request, String username, String bookingId) {
        logActivity(request, username, "BOOKING_CREATED: " + bookingId, "SUCCESS");
    }
    
    public static void logProfileUpdate(HttpServletRequest request, String username) {
        logActivity(request, username, "PROFILE_UPDATED", "SUCCESS");
    }
    
    public static void logPasswordChange(HttpServletRequest request, String username) {
        logActivity(request, username, "PASSWORD_CHANGED", "SUCCESS");
    }
    
    public static void logSuspiciousActivity(HttpServletRequest request, String username, String details) {
        logActivity(request, username, "SUSPICIOUS_ACTIVITY: " + details, "WARNING");
    }
    
    private static void logActivity(HttpServletRequest request, String username, String activity, String status) {
        try {
            HttpSession session = request.getSession(false);
            int userId = 0;
            
            if (session != null && session.getAttribute("userId") != null) {
                userId = (Integer) session.getAttribute("userId");
            }
            
            String ipAddress = getClientIpAddress(request);
            
            ActivityLog log = new ActivityLog(userId, username, activity, ipAddress, status);
            activityDAO.logActivity(log);
            
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    
    private static String getClientIpAddress(HttpServletRequest request) {
        String xForwardedFor = request.getHeader("X-Forwarded-For");
        if (xForwardedFor != null && !xForwardedFor.isEmpty()) {
            return xForwardedFor.split(",")[0].trim();
        }
        
        String xRealIp = request.getHeader("X-Real-IP");
        if (xRealIp != null && !xRealIp.isEmpty()) {
            return xRealIp;
        }
        
        return request.getRemoteAddr();
    }
}