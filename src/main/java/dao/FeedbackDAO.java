package dao;

import Util.DatabaseConnection;
import model.Feedback;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class FeedbackDAO {
    
    public boolean submitFeedback(Feedback feedback) {
        String sql = "INSERT INTO bus_management.feedback (user_id, booking_id, rating, feedback_text, feedback_type) VALUES (?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, feedback.getUserId());
            stmt.setInt(2, feedback.getBookingId());
            stmt.setInt(3, feedback.getRating());
            stmt.setString(4, feedback.getFeedbackText());
            stmt.setString(5, feedback.getFeedbackType());
            
            int result = stmt.executeUpdate();
            
            if (result > 0) {
                createAdminMessage("feedback", feedback.getUserId(), 
                    "New Feedback Received", 
                    "Rating: " + feedback.getRating() + "/5 - " + feedback.getFeedbackText());
                return true;
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    public List<Feedback> getAllFeedback() {
        List<Feedback> feedbacks = new ArrayList<>();
        String sql = "SELECT f.*, COALESCE(u.full_name, 'Unknown User') as fullName FROM bus_management.feedback f LEFT JOIN bus_management.users u ON f.user_id = u.id ORDER BY f.created_at DESC";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                Feedback feedback = new Feedback();
                feedback.setId(rs.getInt("id"));
                feedback.setUserId(rs.getInt("user_id"));
                feedback.setBookingId(rs.getInt("booking_id"));
                feedback.setRating(rs.getInt("rating"));
                feedback.setFeedbackText(rs.getString("feedback_text"));
                feedback.setFeedbackType(rs.getString("feedback_type"));
                feedback.setStatus(rs.getString("status"));
                feedback.setCreatedAt(rs.getTimestamp("created_at"));
                feedback.setUserName(rs.getString("fullName"));
                feedbacks.add(feedback);
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return feedbacks;
    }
    
    private void createAdminMessage(String type, int referenceId, String title, String message) {
        String sql = "INSERT INTO admin_messages (message_type, reference_id, title, message, priority) VALUES (?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, type);
            stmt.setInt(2, referenceId);
            stmt.setString(3, title);
            stmt.setString(4, message);
            stmt.setString(5, "medium");
            stmt.executeUpdate();
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}