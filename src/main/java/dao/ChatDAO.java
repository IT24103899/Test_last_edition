package dao;

import Util.DatabaseConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ChatDAO {
    
    public boolean saveMessage(String sender, String recipient, String message, String senderRole) {
        String sql = "INSERT INTO chat_messages (sender, recipient, message, sender_role) VALUES (?, ?, ?, ?)";
        
        System.out.println("\n=== CHAT DAO DEBUG ===");
        System.out.println("Sender: " + sender);
        System.out.println("Recipient: " + recipient);
        System.out.println("Message: " + message);
        System.out.println("Role: " + senderRole);
        System.out.println("SQL: " + sql);
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            System.out.println("✅ Database connection established");
            
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setString(1, sender);
                stmt.setString(2, recipient);
                stmt.setString(3, message);
                stmt.setString(4, senderRole);
                
                System.out.println("Executing SQL insert...");
                int result = stmt.executeUpdate();
                System.out.println("✅ Chat message saved! Rows affected: " + result);
                return result > 0;
            }
            
        } catch (SQLException e) {
            System.err.println("❌ SQL ERROR: " + e.getMessage());
            System.err.println("❌ SQL State: " + e.getSQLState());
            System.err.println("❌ Error Code: " + e.getErrorCode());
            e.printStackTrace();
            return false;
        }
    }
    
    public List<ChatMessage> getConversation(String user1, String user2) {
        List<ChatMessage> messages = new ArrayList<>();
        String sql = "SELECT * FROM chat_messages WHERE " +
                    "(sender = ? AND recipient = ?) OR (sender = ? AND recipient = ?) " +
                    "ORDER BY created_at ASC";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, user1);
            stmt.setString(2, user2);
            stmt.setString(3, user2);
            stmt.setString(4, user1);
            
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                ChatMessage msg = new ChatMessage();
                msg.id = rs.getInt("id");
                msg.sender = rs.getString("sender");
                msg.recipient = rs.getString("recipient");
                msg.message = rs.getString("message");
                msg.senderRole = rs.getString("sender_role");
                msg.timestamp = rs.getTimestamp("created_at").getTime();
                messages.add(msg);
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Error loading conversation: " + e.getMessage());
            e.printStackTrace();
        }
        
        return messages;
    }
    
    public List<String> getAllCustomers() {
        List<String> customers = new ArrayList<>();
        String sql = "SELECT DISTINCT sender FROM chat_messages WHERE sender_role = 'passenger' ORDER BY sender";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                customers.add(rs.getString("sender"));
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Error loading customers: " + e.getMessage());
            e.printStackTrace();
        }
        
        return customers;
    }
    
    public static class ChatMessage {
        public int id;
        public String sender;
        public String recipient;
        public String message;
        public String senderRole;
        public long timestamp;
    }
}