package dao;

import model.Bus;
import Util.DatabaseConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BusDAO {

    public List<Bus> getAllBuses() throws SQLException {
        List<Bus> buses = new ArrayList<>();
        String sql = "SELECT * FROM bus_management.buses ORDER BY id DESC";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                Bus bus = new Bus();
                bus.setId(rs.getInt("id"));
                bus.setBusId(rs.getString("bus_id"));
                bus.setModel(rs.getString("model"));
                bus.setCapacity(rs.getInt("capacity"));
                bus.setStatus(rs.getString("status"));
                bus.setRoute(rs.getString("route"));
                bus.setLastMaintenanceDate(rs.getDate("last_maintenance"));
                bus.setNextMaintenanceDate(rs.getDate("next_maintenance"));
                bus.setCreatedAt(rs.getTimestamp("created_at"));
                buses.add(bus);
            }
        }
        return buses;
    }

    public boolean addBus(Bus bus) throws SQLException {
        String sql = "INSERT INTO bus_management.buses (bus_id, model, capacity, status, route) VALUES (?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, bus.getBusId());
            stmt.setString(2, bus.getModel());
            stmt.setInt(3, bus.getCapacity());
            stmt.setString(4, bus.getStatus());
            stmt.setString(5, bus.getRoute());
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        }
    }

    public void updateBus(Bus bus) throws SQLException {
        String sql = "UPDATE bus_management.buses SET bus_id=?, model=?, capacity=?, status=?, route=? WHERE id=?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, bus.getBusId());
            stmt.setString(2, bus.getModel());
            stmt.setInt(3, bus.getCapacity());
            stmt.setString(4, bus.getStatus());
            stmt.setString(5, bus.getRoute());
            stmt.setInt(6, bus.getId());
            
            stmt.executeUpdate();
        }
    }

    public void deleteBus(int busId) throws SQLException {
        String sql = "DELETE FROM bus_management.buses WHERE id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, busId);
            stmt.executeUpdate();
        }
    }

    public Bus getBusById(int id) throws SQLException {
        String sql = "SELECT * FROM bus_management.buses WHERE id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Bus bus = new Bus();
                    bus.setId(rs.getInt("id"));
                    bus.setBusId(rs.getString("bus_id"));
                    bus.setModel(rs.getString("model"));
                    bus.setCapacity(rs.getInt("capacity"));
                    bus.setStatus(rs.getString("status"));
                    bus.setRoute(rs.getString("route"));
                    bus.setLastMaintenanceDate(rs.getDate("last_maintenance"));
                    bus.setNextMaintenanceDate(rs.getDate("next_maintenance"));
                    bus.setCreatedAt(rs.getTimestamp("created_at"));
                    return bus;
                }
            }
        }
        return null;
    }

    public int[] getBusStatusCounts() throws SQLException {
        int[] counts = new int[4]; // [total, available, maintenance, inactive]
        String sql = "SELECT COUNT(*) as total, " +
                "SUM(CASE WHEN status = 'available' THEN 1 ELSE 0 END) as available, " +
                "SUM(CASE WHEN status = 'maintenance' THEN 1 ELSE 0 END) as maintenance, " +
                "SUM(CASE WHEN status = 'inactive' THEN 1 ELSE 0 END) as inactive " +
                "FROM bus_management.buses";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            if (rs.next()) {
                counts[0] = rs.getInt("total");
                counts[1] = rs.getInt("available");
                counts[2] = rs.getInt("maintenance");
                counts[3] = rs.getInt("inactive");
            }
        }
        return counts;
    }
}