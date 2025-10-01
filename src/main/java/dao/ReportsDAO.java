package dao;

import Util.DatabaseConnection;
import java.sql.*;
import java.util.HashMap;
import java.util.Map;
import java.util.ArrayList;
import java.util.List;

public class ReportsDAO {
    
    public Map<String, Object> getReportsData() throws SQLException {
        Map<String, Object> data = new HashMap<>();
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            // Get total revenue from bookings
            String revenueSql = "SELECT COALESCE(SUM(total_fare), 0) as totalRevenue FROM booked WHERE status != 'cancelled'";
            try (PreparedStatement stmt = conn.prepareStatement(revenueSql);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    data.put("totalRevenue", rs.getDouble("totalRevenue"));
                }
            }
            
            // Get total bookings count
            String bookingsSql = "SELECT COUNT(*) as totalBookings FROM booked";
            try (PreparedStatement stmt = conn.prepareStatement(bookingsSql);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    data.put("totalBookings", rs.getInt("totalBookings"));
                }
            }
            
            // Get active routes count
            String routesSql = "SELECT COUNT(DISTINCT route) as activeRoutes FROM bus_management.schedules";
            try (PreparedStatement stmt = conn.prepareStatement(routesSql);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    data.put("activeRoutes", rs.getInt("activeRoutes"));
                }
            }
            
            // Get average rating from feedback
            String ratingSql = "SELECT COALESCE(AVG(rating), 0) as avgRating FROM bus_management.feedback";
            try (PreparedStatement stmt = conn.prepareStatement(ratingSql);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    data.put("avgRating", Math.round(rs.getDouble("avgRating") * 10.0) / 10.0);
                }
            }
            
            // Get monthly revenue data for chart
            String monthlyRevenueSql = "SELECT MONTH(booking_date) as month, YEAR(booking_date) as year, SUM(total_fare) as revenue FROM booked WHERE booking_date >= DATE_SUB(NOW(), INTERVAL 6 MONTH) AND status != 'cancelled' GROUP BY YEAR(booking_date), MONTH(booking_date) ORDER BY year, month";
            List<Map<String, Object>> monthlyRevenue = new ArrayList<>();
            try (PreparedStatement stmt = conn.prepareStatement(monthlyRevenueSql);
                 ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> monthData = new HashMap<>();
                    monthData.put("month", rs.getInt("month"));
                    monthData.put("year", rs.getInt("year"));
                    monthData.put("revenue", rs.getDouble("revenue"));
                    monthlyRevenue.add(monthData);
                }
            }
            data.put("monthlyRevenue", monthlyRevenue);
            
            // Get booking distribution by status
            String bookingDistSql = "SELECT status, COUNT(*) as count FROM booked GROUP BY status";
            Map<String, Integer> bookingDistribution = new HashMap<>();
            try (PreparedStatement stmt = conn.prepareStatement(bookingDistSql);
                 ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    bookingDistribution.put(rs.getString("status"), rs.getInt("count"));
                }
            }
            data.put("bookingDistribution", bookingDistribution);
            
            // Get top routes by bookings
            String topRoutesSql = "SELECT route, COUNT(*) as bookings FROM booked GROUP BY route ORDER BY bookings DESC LIMIT 5";
            List<Map<String, Object>> topRoutes = new ArrayList<>();
            try (PreparedStatement stmt = conn.prepareStatement(topRoutesSql);
                 ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> routeData = new HashMap<>();
                    routeData.put("route", rs.getString("route"));
                    routeData.put("bookings", rs.getInt("bookings"));
                    topRoutes.add(routeData);
                }
            }
            data.put("topRoutes", topRoutes);
            
            // Get recent growth metrics
            String growthSql = "SELECT " +
                "(SELECT COUNT(*) FROM booked WHERE booking_date >= DATE_SUB(NOW(), INTERVAL 1 MONTH)) as thisMonth, " +
                "(SELECT COUNT(*) FROM booked WHERE booking_date >= DATE_SUB(NOW(), INTERVAL 2 MONTH) AND booking_date < DATE_SUB(NOW(), INTERVAL 1 MONTH)) as lastMonth";
            try (PreparedStatement stmt = conn.prepareStatement(growthSql);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    int thisMonth = rs.getInt("thisMonth");
                    int lastMonth = rs.getInt("lastMonth");
                    double growth = lastMonth > 0 ? ((double)(thisMonth - lastMonth) / lastMonth) * 100 : 0;
                    data.put("monthlyGrowth", Math.round(growth * 10.0) / 10.0);
                }
            }
            
            // Get feedback statistics
            String feedbackStatsSql = "SELECT " +
                "COUNT(*) as totalFeedback, " +
                "AVG(rating) as avgRating, " +
                "COUNT(CASE WHEN status = 'pending' THEN 1 END) as pendingFeedback " +
                "FROM bus_management.feedback";
            try (PreparedStatement stmt = conn.prepareStatement(feedbackStatsSql);
                 ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    data.put("totalFeedback", rs.getInt("totalFeedback"));
                    data.put("feedbackRating", Math.round(rs.getDouble("avgRating") * 10.0) / 10.0);
                    data.put("pendingFeedback", rs.getInt("pendingFeedback"));
                }
            }
        }
        
        return data;
    }
}