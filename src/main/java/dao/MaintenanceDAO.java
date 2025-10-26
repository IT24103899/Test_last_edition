package dao;

import model.MaintenanceSchedule;
import Util.DatabaseConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO class for maintenance scheduling operations
 */
public class MaintenanceDAO {
    
    public boolean scheduleMaintenance(MaintenanceSchedule schedule) {
        String sql = "INSERT INTO maintenance_schedules (bus_number, maintenance_type, scheduled_date, description, " +
                    "status, estimated_hours, estimated_cost, assigned_technician, created_at, notes) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, schedule.getBusNumber());
            stmt.setString(2, schedule.getMaintenanceType());
            stmt.setDate(3, schedule.getScheduledDate());
            stmt.setString(4, schedule.getDescription());
            stmt.setString(5, schedule.getStatus());
            stmt.setInt(6, schedule.getEstimatedHours());
            stmt.setDouble(7, schedule.getEstimatedCost());
            stmt.setString(8, schedule.getAssignedTechnician());
            stmt.setTimestamp(9, schedule.getCreatedAt());
            stmt.setString(10, schedule.getNotes());
            
            return stmt.executeUpdate() > 0;
            
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public List<MaintenanceSchedule> getAllMaintenanceSchedules() {
        List<MaintenanceSchedule> schedules = new ArrayList<>();
        String sql = "SELECT * FROM maintenance_schedules ORDER BY scheduled_date ASC";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                MaintenanceSchedule schedule = new MaintenanceSchedule();
                schedule.setScheduleId(rs.getInt("schedule_id"));
                schedule.setBusNumber(rs.getString("bus_number"));
                schedule.setMaintenanceType(rs.getString("maintenance_type"));
                schedule.setScheduledDate(rs.getDate("scheduled_date"));
                schedule.setDescription(rs.getString("description"));
                schedule.setStatus(rs.getString("status"));
                schedule.setEstimatedHours(rs.getInt("estimated_hours"));
                schedule.setEstimatedCost(rs.getDouble("estimated_cost"));
                schedule.setAssignedTechnician(rs.getString("assigned_technician"));
                schedule.setCreatedAt(rs.getTimestamp("created_at"));
                schedule.setCompletedAt(rs.getTimestamp("completed_at"));
                schedule.setNotes(rs.getString("notes"));
                schedules.add(schedule);
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return schedules;
    }
    
    public List<MaintenanceSchedule> getOverdueMaintenances() {
        List<MaintenanceSchedule> schedules = new ArrayList<>();
        String sql = "SELECT * FROM maintenance_schedules WHERE scheduled_date < CURDATE() AND status != 'COMPLETED' ORDER BY scheduled_date ASC";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                MaintenanceSchedule schedule = new MaintenanceSchedule();
                schedule.setScheduleId(rs.getInt("schedule_id"));
                schedule.setBusNumber(rs.getString("bus_number"));
                schedule.setMaintenanceType(rs.getString("maintenance_type"));
                schedule.setScheduledDate(rs.getDate("scheduled_date"));
                schedule.setDescription(rs.getString("description"));
                schedule.setStatus("OVERDUE");
                schedule.setEstimatedHours(rs.getInt("estimated_hours"));
                schedule.setEstimatedCost(rs.getDouble("estimated_cost"));
                schedule.setAssignedTechnician(rs.getString("assigned_technician"));
                schedule.setCreatedAt(rs.getTimestamp("created_at"));
                schedule.setNotes(rs.getString("notes"));
                schedules.add(schedule);
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return schedules;
    }
    
    public boolean updateMaintenanceStatus(int scheduleId, String status) {
        String sql = "UPDATE maintenance_schedules SET status = ?, completed_at = ? WHERE schedule_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, status);
            stmt.setTimestamp(2, "COMPLETED".equals(status) ? new Timestamp(System.currentTimeMillis()) : null);
            stmt.setInt(3, scheduleId);
            
            return stmt.executeUpdate() > 0;
            
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}