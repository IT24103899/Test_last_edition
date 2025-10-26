package util;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ConcurrentHashMap;
import java.util.Map;

public class NotificationService {
    
    private static Map<String, List<Notification>> userNotifications = new ConcurrentHashMap<>();
    
    public static void addNotification(String username, String type, String title, String message) {
        Notification notification = new Notification(type, title, message, System.currentTimeMillis());
        
        userNotifications.computeIfAbsent(username, k -> new ArrayList<>()).add(notification);
        
        System.out.println("📢 Notification sent to " + username + ": " + title);
    }
    
    public static List<Notification> getNotifications(String username) {
        return userNotifications.getOrDefault(username, new ArrayList<>());
    }
    
    public static void clearNotifications(String username) {
        userNotifications.remove(username);
    }
    
    public static class Notification {
        public String type;
        public String title;
        public String message;
        public long timestamp;
        
        public Notification(String type, String title, String message, long timestamp) {
            this.type = type;
            this.title = title;
            this.message = message;
            this.timestamp = timestamp;
        }
    }
}