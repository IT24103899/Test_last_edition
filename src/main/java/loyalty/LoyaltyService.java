package loyalty;

import Util.DatabaseConnection;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class LoyaltyService {
    
    // Points calculation rules
    private static final int POINTS_PER_RUPEE = 1; // 1 point per LKR spent
    private static final int BOOKING_BONUS_POINTS = 50; // Bonus for each booking
    private static final int REFERRAL_POINTS = 500; // Points for successful referral
    
    public void awardBookingPoints(int userId, double bookingAmount) {
        int points = (int) (bookingAmount * POINTS_PER_RUPEE) + BOOKING_BONUS_POINTS;
        addPoints(userId, points, "Booking reward");
    }
    
    public void addPoints(int userId, int points, String reason) {
        try (Connection conn = DatabaseConnection.getConnection()) {
            // Add points to user's total
            String updateQuery = "UPDATE users SET loyalty_points = COALESCE(loyalty_points, 0) + ? WHERE id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(updateQuery)) {
                stmt.setInt(1, points);
                stmt.setInt(2, userId);
                stmt.executeUpdate();
            }
            
            // Record transaction
            String insertQuery = "INSERT INTO loyalty_transactions (user_id, points, transaction_type, reason, created_at) VALUES (?, ?, 'EARNED', ?, NOW())";
            try (PreparedStatement stmt = conn.prepareStatement(insertQuery)) {
                stmt.setInt(1, userId);
                stmt.setInt(2, points);
                stmt.setString(3, reason);
                stmt.executeUpdate();
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    public boolean redeemPoints(int userId, int points, String reason) {
        try (Connection conn = DatabaseConnection.getConnection()) {
            // Check if user has enough points
            int currentPoints = getUserPoints(userId);
            if (currentPoints < points) {
                return false;
            }
            
            // Deduct points
            String updateQuery = "UPDATE users SET loyalty_points = loyalty_points - ? WHERE id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(updateQuery)) {
                stmt.setInt(1, points);
                stmt.setInt(2, userId);
                stmt.executeUpdate();
            }
            
            // Record transaction
            String insertQuery = "INSERT INTO loyalty_transactions (user_id, points, transaction_type, reason, created_at) VALUES (?, ?, 'REDEEMED', ?, NOW())";
            try (PreparedStatement stmt = conn.prepareStatement(insertQuery)) {
                stmt.setInt(1, userId);
                stmt.setInt(2, points);
                stmt.setString(3, reason);
                stmt.executeUpdate();
            }
            
            return true;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public int getUserPoints(int userId) {
        try (Connection conn = DatabaseConnection.getConnection()) {
            String query = "SELECT COALESCE(loyalty_points, 0) FROM users WHERE id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                stmt.setInt(1, userId);
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }
    
    public List<LoyaltyTransaction> getUserTransactions(int userId) {
        List<LoyaltyTransaction> transactions = new ArrayList<>();
        try (Connection conn = DatabaseConnection.getConnection()) {
            String query = "SELECT * FROM loyalty_transactions WHERE user_id = ? ORDER BY created_at DESC LIMIT 20";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                stmt.setInt(1, userId);
                ResultSet rs = stmt.executeQuery();
                while (rs.next()) {
                    LoyaltyTransaction transaction = new LoyaltyTransaction();
                    transaction.setId(rs.getInt("id"));
                    transaction.setUserId(rs.getInt("user_id"));
                    transaction.setPoints(rs.getInt("points"));
                    transaction.setTransactionType(rs.getString("transaction_type"));
                    transaction.setReason(rs.getString("reason"));
                    transaction.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
                    transactions.add(transaction);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return transactions;
    }
    
    public String getUserTier(int points) {
        if (points >= 10000) return "PLATINUM";
        if (points >= 5000) return "GOLD";
        if (points >= 2000) return "SILVER";
        return "BRONZE";
    }
    
    public double getDiscountPercentage(String tier) {
        switch (tier) {
            case "PLATINUM": return 15.0;
            case "GOLD": return 10.0;
            case "SILVER": return 5.0;
            default: return 0.0;
        }
    }
}