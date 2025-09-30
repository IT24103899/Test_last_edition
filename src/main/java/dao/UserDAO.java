package dao;

import model.User;
import Util.DatabaseConnection;
import org.mindrot.jbcrypt.BCrypt;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {

    public List<User> getAllUsers() throws SQLException {
        List<User> users = new ArrayList<>();
        String sql = "SELECT DISTINCT id, username, password, full_name, email, role, created_at FROM bus_management.users ORDER BY created_at DESC";
        
        System.out.println("🔍 Starting getAllUsers() method");
        System.out.println("📝 SQL Query: " + sql);

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            System.out.println("✅ Query executed successfully");
            int count = 0;
            
            while (rs.next()) {
                count++;
                User user = new User();
                user.setId(rs.getInt("id"));
                user.setUsername(rs.getString("username"));
                user.setFullName(rs.getString("full_name"));
                user.setEmail(rs.getString("email"));
                user.setRole(rs.getString("role"));
                user.setCreatedAt(rs.getString("created_at"));
                users.add(user);
                
                System.out.println("👤 User " + count + ": ID=" + user.getId() + 
                    ", Username=" + user.getUsername() + 
                    ", FullName=" + user.getFullName() + 
                    ", Email=" + user.getEmail() + 
                    ", Role=" + user.getRole());
            }
            
            System.out.println("📊 Total users fetched: " + users.size());
            
        } catch (SQLException e) {
            System.err.println("❌ Error in getAllUsers: " + e.getMessage());
            e.printStackTrace();
            throw e;
        }
        
        System.out.println("🔚 Fetched users: " + users.size() + " users");
        return users;
    }

    public void addUser(User user) throws SQLException {
        String sql = "INSERT INTO bus_management.users (full_name, email, username, password, role) " +
                     "VALUES (?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            // Handle null values properly
            stmt.setString(1, user.getFullName());
            stmt.setString(2, user.getEmail());
            stmt.setString(3, user.getUsername());
            stmt.setString(4, user.getPassword());
            stmt.setString(5, user.getRole());
            
            int rowsAffected = stmt.executeUpdate();
            
            if (rowsAffected == 0) {
                throw new SQLException("User addition failed, no rows affected");
            }
        }
    }

    public int[] getUserRoleCounts() throws SQLException {
        int[] counts = new int[4]; // [total, admin, staff, passenger]
        String sql = "SELECT COUNT(*) as total, " +
                "SUM(CASE WHEN role = 'admin' THEN 1 ELSE 0 END) as admin, " +
                "SUM(CASE WHEN role = 'staff' THEN 1 ELSE 0 END) as staff, " +
                "SUM(CASE WHEN role = 'passenger' THEN 1 ELSE 0 END) as passenger " +
                "FROM bus_management.users";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            if (rs.next()) {
                counts[0] = rs.getInt("total");
                counts[1] = rs.getInt("admin");
                counts[2] = rs.getInt("staff");
                counts[3] = rs.getInt("passenger");
            }
        }
        return counts;
    }

    public void deleteUser(int userId) throws SQLException {
        String sql = "DELETE FROM bus_management.users WHERE id = ?";
        
        System.out.println("🗑️ Starting deleteUser for ID: " + userId);
        System.out.println("📝 SQL Query: " + sql);
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, userId);
            int rowsAffected = stmt.executeUpdate();
            
            System.out.println("📊 Rows affected: " + rowsAffected);
            
            if (rowsAffected > 0) {
                System.out.println("✅ User deleted successfully from database");
            } else {
                System.out.println("⚠️ No user found with ID: " + userId);
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Error in deleteUser: " + e.getMessage());
            e.printStackTrace();
            throw e;
        }
    }
    
    public void updateUser(User user) throws SQLException {
        String sql = "UPDATE bus_management.users SET " +
                     "full_name = ?, " +
                     "email = ?, " +
                     "username = ?, " +
                     (user.getPassword() != null ? "password = ?, " : "") +
                     "role = ? " +
                     "WHERE id = ?";
        
        System.out.println("✏️ Starting updateUser for ID: " + user.getId());
        System.out.println("📝 SQL: " + sql);
        
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            conn.setAutoCommit(false); // Start transaction
            
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                int paramIndex = 1;
                
                stmt.setString(paramIndex++, user.getFullName());
                stmt.setString(paramIndex++, user.getEmail());
                stmt.setString(paramIndex++, user.getUsername());
                
                if (user.getPassword() != null) {
                    stmt.setString(paramIndex++, user.getPassword());
                }
                
                stmt.setString(paramIndex++, user.getRole());
                stmt.setInt(paramIndex, user.getId());
                
                int rowsAffected = stmt.executeUpdate();
                System.out.println("📊 Rows affected: " + rowsAffected);
                
                if (rowsAffected == 0) {
                    conn.rollback(); // Rollback on error
                    throw new SQLException("User update failed, no rows affected");
                }
                
                conn.commit(); // Commit transaction
                System.out.println("✅ Transaction committed successfully");
                
            } catch (SQLException e) {
                conn.rollback(); // Rollback on error
                System.err.println("❌ Transaction rolled back: " + e.getMessage());
                throw e;
            }
        } catch (SQLException e) {
            System.err.println("❌ Error in updateUser: " + e.getMessage());
            throw e;
        } finally {
            if (conn != null) {
                try {
                    conn.close();
                } catch (SQLException e) {
                    System.err.println("❌ Error closing connection: " + e.getMessage());
                }
            }
        }
    }
    
    public User getUserById(int id) throws SQLException {
        String sql = "SELECT * FROM bus_management.users WHERE id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    User user = new User();
                    user.setId(rs.getInt("id"));
                    user.setFullName(rs.getString("full_name"));
                    user.setEmail(rs.getString("email"));
                    user.setUsername(rs.getString("username"));
                    user.setPassword(rs.getString("password"));
                    user.setRole(rs.getString("role"));
                    user.setCreatedAt(rs.getString("created_at"));
                    return user;
                }
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Error in getUserById: " + e.getMessage());
            throw e;
        }
        
        return null;
    }
    
    public boolean usernameExists(String username) throws SQLException {
        String sql = "SELECT COUNT(*) FROM bus_management.users WHERE username = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, username);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Error checking username: " + e.getMessage());
            throw e;
        }
        
        return false;
    }
    
    public User getUserWithPassword(int id) throws SQLException {
        String sql = "SELECT id, full_name, email, username, password, role, created_at " +
                     "FROM bus_management.users WHERE id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    User user = new User();
                    user.setId(rs.getInt("id"));
                    user.setFullName(rs.getString("full_name"));
                    user.setEmail(rs.getString("email"));
                    user.setUsername(rs.getString("username"));
                    user.setPassword(rs.getString("password"));
                    user.setRole(rs.getString("role"));
                    user.setCreatedAt(rs.getString("created_at"));
                    return user;
                }
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Error in getUserWithPassword: " + e.getMessage());
            throw e;
        }
        
        return null;
    }
    
    public boolean verifyPassword(int userId, String password) throws SQLException {
        User user = getUserWithPassword(userId);
        if (user == null || user.getPassword() == null) {
            return false;
        }
        return BCrypt.checkpw(password, user.getPassword());
    }
    
    public User getUserByUsername(String username) throws SQLException {
        String sql = "SELECT id, full_name, email, username, password, role, created_at " +
                     "FROM bus_management.users WHERE username = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, username);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    User user = new User();
                    user.setId(rs.getInt("id"));
                    user.setFullName(rs.getString("full_name"));
                    user.setEmail(rs.getString("email"));
                    user.setUsername(rs.getString("username"));
                    user.setPassword(rs.getString("password"));
                    user.setRole(rs.getString("role"));
                    user.setCreatedAt(rs.getString("created_at"));
                    return user;
                }
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Error in getUserByUsername: " + e.getMessage());
            throw e;
        }
        
        return null;
    }
    
    public boolean updateUserProfile(String username, String fullName, String email, String phone, 
                                   String address, String dateOfBirth, String emergencyContact) throws SQLException {
        String sql = "UPDATE bus_management.users SET full_name = ?, email = ? WHERE username = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, fullName);
            stmt.setString(2, email);
            stmt.setString(3, username);
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
            
        } catch (SQLException e) {
            System.err.println("❌ Error updating profile: " + e.getMessage());
            throw e;
        }
    }
    
    public boolean updatePassword(String username, String currentPassword, String newPassword) throws SQLException {
        System.out.println("🔑 Starting password update for user: " + username);
        
        // First verify current password
        User user = getUserByUsername(username);
        if (user == null) {
            System.out.println("❌ User not found: " + username);
            return false;
        }
        
        System.out.println("🔍 Current password in DB: " + user.getPassword());
        System.out.println("🔍 Provided current password: " + currentPassword);
        
        // Check if current password matches (handle both plain text and BCrypt)
        boolean passwordMatches = false;
        try {
            // Try BCrypt first
            passwordMatches = BCrypt.checkpw(currentPassword, user.getPassword());
            System.out.println("✅ BCrypt verification successful");
        } catch (IllegalArgumentException e) {
            // If BCrypt fails, try plain text comparison
            passwordMatches = currentPassword.equals(user.getPassword());
            System.out.println("🔄 Using plain text comparison: " + passwordMatches);
        }
        
        if (!passwordMatches) {
            System.out.println("❌ Password verification failed");
            return false;
        }
        
        // Hash new password and update
        String hashedPassword = BCrypt.hashpw(newPassword, BCrypt.gensalt());
        System.out.println("🔒 New hashed password: " + hashedPassword);
        
        String sql = "UPDATE bus_management.users SET password = ? WHERE username = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, hashedPassword);
            stmt.setString(2, username);
            
            int rowsAffected = stmt.executeUpdate();
            System.out.println("📊 Rows affected: " + rowsAffected);
            
            if (rowsAffected > 0) {
                System.out.println("✅ Password updated successfully in database");
            }
            
            return rowsAffected > 0;
            
        } catch (SQLException e) {
            System.err.println("❌ Error updating password: " + e.getMessage());
            throw e;
        }
    }
}