package dao;

import model.Schedule;
import Util.DatabaseConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ScheduleDAO {

    public List<Schedule> getAllSchedules() throws SQLException {
        List<Schedule> schedules = new ArrayList<>();
        String sql = "SELECT * FROM bus_management.schedules ORDER BY departure_time";
        
        System.out.println("🔍 ScheduleDAO: Executing query: " + sql);
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            int count = 0;
            while (rs.next()) {
                Schedule schedule = new Schedule();
                schedule.setId(rs.getInt("id"));
                schedule.setRoute(rs.getString("route"));
                schedule.setDepartureTime(rs.getTime("departure_time"));
                schedule.setArrivalTime(rs.getTime("arrival_time"));
                schedule.setBusId(rs.getString("bus_id"));
                schedule.setFrequency(rs.getString("frequency"));
                schedule.setCreatedAt(rs.getTimestamp("created_at"));
                schedules.add(schedule);
                count++;
                System.out.println("📋 Schedule loaded: ID=" + schedule.getId() + ", Route=" + schedule.getRoute() + ", Bus=" + schedule.getBusId() + ", Departure=" + schedule.getDepartureTime() + ", Arrival=" + schedule.getArrivalTime() + ", Frequency=" + schedule.getFrequency());
                System.out.println("   Raw DB values: id=" + rs.getInt("id") + ", route=" + rs.getString("route") + ", bus_id=" + rs.getString("bus_id") + ", departure=" + rs.getTime("departure_time") + ", arrival=" + rs.getTime("arrival_time"));
            }
            System.out.println("✅ Total schedules loaded: " + count);
        } catch (Exception e) {
            System.err.println("❌ Error in getAllSchedules: " + e.getMessage());
            e.printStackTrace();
            throw e;
        }
        return schedules;
    }

    public boolean addSchedule(Schedule schedule) throws SQLException {
        String sql = "INSERT INTO bus_management.schedules (route, departure_time, arrival_time, bus_id, frequency) VALUES (?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, schedule.getRoute());
            stmt.setTime(2, schedule.getDepartureTime());
            stmt.setTime(3, schedule.getArrivalTime());
            stmt.setString(4, schedule.getBusId());
            stmt.setString(5, schedule.getFrequency());
            
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean updateSchedule(Schedule schedule) throws SQLException {
        String sql = "UPDATE bus_management.schedules SET route=?, departure_time=?, arrival_time=?, bus_id=?, frequency=? WHERE id=?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, schedule.getRoute());
            stmt.setTime(2, schedule.getDepartureTime());
            stmt.setTime(3, schedule.getArrivalTime());
            stmt.setString(4, schedule.getBusId());
            stmt.setString(5, schedule.getFrequency());
            stmt.setInt(6, schedule.getId());
            
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean deleteSchedule(int id) throws SQLException {
        String sql = "DELETE FROM bus_management.schedules WHERE id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean hasConflict(String busId, Time departureTime, Time arrivalTime, int excludeId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM bus_management.schedules WHERE bus_id = ? AND id != ? AND " +
                    "((departure_time <= ? AND arrival_time > ?) OR (departure_time < ? AND arrival_time >= ?))";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, busId);
            stmt.setInt(2, excludeId);
            stmt.setTime(3, departureTime);
            stmt.setTime(4, departureTime);
            stmt.setTime(5, arrivalTime);
            stmt.setTime(6, arrivalTime);
            
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next() && rs.getInt(1) > 0;
            }
        }
    }
}