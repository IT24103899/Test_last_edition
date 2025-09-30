package dao;

import Util.DatabaseConnection;
import java.sql.*;
import java.util.HashMap;
import java.util.Map;

public class DashboardStatsDAO {

    public Map<String, Integer> getDashboardStats() throws SQLException {
        Map<String, Integer> stats = new HashMap<>();
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            // Get total users count
            String userSql = "SELECT COUNT(*) as total FROM bus_management.users";
            try (PreparedStatement stmt = conn.prepareStatement(userSql);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    stats.put("totalUsers", rs.getInt("total"));
                }
            }
            
            // Get active buses count
            String busSql = "SELECT COUNT(*) as total FROM bus_management.buses WHERE status = 'available'";
            try (PreparedStatement stmt = conn.prepareStatement(busSql);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    stats.put("activeBuses", rs.getInt("total"));
                }
            }
            
            // Get total schedules count
            String scheduleSql = "SELECT COUNT(*) as total FROM bus_management.schedules";
            try (PreparedStatement stmt = conn.prepareStatement(scheduleSql);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    stats.put("totalSchedules", rs.getInt("total"));
                }
            }
            
            // Get total buses count
            String totalBusSql = "SELECT COUNT(*) as total FROM bus_management.buses";
            try (PreparedStatement stmt = conn.prepareStatement(totalBusSql);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    stats.put("totalBuses", rs.getInt("total"));
                }
            }
        }
        
        return stats;
    }
}