package notification;

import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class NotificationService {
    
    private static final String DB_URL = "jdbc:mysql://localhost:3306/bus_management";
    private static final String DB_USER = "root";
    private static final String DB_PASSWORD = "";
    
    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }
    }
    
    public void scheduleBookingReminder(int bookingId, int userId, String message, LocalDateTime reminderTime) {
        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD)) {
            String query = "INSERT INTO bus_management.bnotification (username, message, type, is_read, created_at) VALUES (?, ?, ?, ?, NOW())";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                stmt.setString(1, String.valueOf(userId));
                stmt.setString(2, message);
                stmt.setString(3, "REMINDER");
                stmt.setBoolean(4, false);
                stmt.executeUpdate();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    public void sendImmediateNotification(int userId, String message, String type) {
        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD)) {
            String query = "INSERT INTO bus_management.bnotification (username, message, type, created_at, is_read) VALUES (?, ?, ?, NOW(), false)";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                stmt.setString(1, String.valueOf(userId));  // Convert userId to string for username
                stmt.setString(2, message);
                stmt.setString(3, type);
                stmt.executeUpdate();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    public List<Notification> getPendingNotifications() {
        List<Notification> notifications = new ArrayList<>();
        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD)) {
            String query = "SELECT * FROM bus_management.bnotification WHERE is_read = false ORDER BY created_at DESC";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                ResultSet rs = stmt.executeQuery();
                while (rs.next()) {
                    Notification notification = new Notification();
                    notification.setId(rs.getInt("id"));
                    notification.setUserId(Integer.parseInt(rs.getString("username")));  // Convert username to userId
                    notification.setMessage(rs.getString("message"));
                    notification.setNotificationType(rs.getString("type"));
                    notification.setStatus(rs.getBoolean("is_read") ? "READ" : "UNREAD");
                    notification.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
                    notifications.add(notification);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return notifications;
    }
    
    public void markNotificationAsSent(int notificationId) {
        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD)) {
            String query = "UPDATE bus_management.bnotification SET is_read = ? WHERE id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                stmt.setBoolean(1, true);
                stmt.setInt(2, notificationId);
                stmt.executeUpdate();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    public List<Notification> getUserNotifications(int userId) {
        List<Notification> notifications = new ArrayList<>();
        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD)) {
            String query = "SELECT * FROM bus_management.bnotification WHERE username = ? ORDER BY created_at DESC LIMIT 20";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                stmt.setString(1, String.valueOf(userId));
                ResultSet rs = stmt.executeQuery();
                while (rs.next()) {
                    Notification notification = new Notification();
                    notification.setId(rs.getInt("id"));
                    notification.setUserId(Integer.parseInt(rs.getString("username")));
                    notification.setMessage(rs.getString("message"));
                    notification.setNotificationType(rs.getString("type"));
                    notification.setStatus(rs.getBoolean("is_read") ? "READ" : "UNREAD");
                    notification.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
                    notifications.add(notification);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return notifications;
    }
    
    public void processPendingNotifications() {
        List<Notification> pending = getPendingNotifications();
        for (Notification notification : pending) {
            // Simulate sending push notification
            System.out.println("Sending notification to user " + notification.getUserId() + ": " + notification.getMessage());
            markNotificationAsSent(notification.getId());
        }
    }
}