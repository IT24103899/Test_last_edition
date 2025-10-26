package dao;

import config.DatabaseConfig;
import model.Notification;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class NotificationDAO {
    
    public boolean saveNotification(String username, String message, String type) {
        String sql = "INSERT INTO bus_management.bnotification (username, message, type, created_at, is_read) VALUES (?, ?, ?, ?, ?)";
        
        System.out.println("📨 Saving new notification...");
        System.out.println("Username: " + username);
        System.out.println("Message: " + message);
        System.out.println("Type: " + type);
        
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, username);
            stmt.setString(2, message);
            stmt.setString(3, type);
            stmt.setTimestamp(4, Timestamp.valueOf(LocalDateTime.now()));
            stmt.setBoolean(5, false);
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
            
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<Notification> getNotificationsForUser(String username) {
        List<Notification> notifications = new ArrayList<>();
        String sql = "SELECT * FROM bus_management.bnotification WHERE username = ? ORDER BY created_at DESC";
        
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, username);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Notification notification = new Notification();
                notification.setId(rs.getInt("id"));
                notification.setUsername(rs.getString("username"));
                notification.setMessage(rs.getString("message"));
                notification.setType(rs.getString("type"));
                notification.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
                notification.setRead(rs.getBoolean("is_read"));
                notifications.add(notification);
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return notifications;
    }

    public boolean markAsRead(int notificationId) {
        String sql = "UPDATE bus_management.bnotification SET is_read = true WHERE id = ?";
        
        try (Connection conn = DatabaseConfig.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, notificationId);
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
            
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean saveBookingNotification(String username, String bookingId, String type, String route) {
        String message;
        if ("CONFIRMATION".equals(type)) {
            message = "Your booking (ID: " + bookingId + ") for route " + route + " has been confirmed. Have a great journey!";
        } else if ("REMINDER".equals(type)) {
            message = "Reminder: Your booking (ID: " + bookingId + ") for route " + route + " is coming up soon. Get ready for your journey!";
        } else {
            message = "Update for your booking (ID: " + bookingId + ")";
        }
        
        return saveNotification(username, message, type);
    }
}