package dao;

import model.Bus;
import Util.DatabaseConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BusDAO {

    public List<Bus> getAllBuses() throws SQLException {
        List<Bus> buses = new ArrayList<>();
        String sql = "SELECT * FROM bus_management.buses";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            System.out.println("🚌 DEBUG: Executing SQL: " + sql);
            
            while (rs.next()) {
                Bus bus = new Bus();
                bus.setId(rs.getInt("id"));
                bus.setBusId(rs.getString("bus_id")); 
                bus.setBusName(rs.getString("bus_name"));
                bus.setCapacity(rs.getInt("capacity"));
                bus.setBusType(rs.getString("bus_type"));
                bus.setStatus(rs.getString("status"));
                bus.setModel(rs.getString("model"));
                
                // Debug logging
                System.out.println("🚌 Found bus: " + bus.getBusId() + " - " + bus.getBusName());
                bus.setModel(rs.getString("model"));
                bus.setCapacity(rs.getInt("capacity"));
                bus.setStatus(rs.getString("status"));
                bus.setRoute(rs.getString("route"));
                buses.add(bus);
            }
        } catch (SQLException e) {
            System.err.println("❌ Error getting buses: " + e.getMessage());
            throw e;
        }
        return buses;
    }

    public boolean addBus(Bus bus) throws SQLException {
        String sql = "INSERT INTO bus_management.buses (bus_id, bus_number, bus_name, model, capacity, status, route) VALUES (?, ?, ?, ?, ?, ?, ?)";

        System.out.println("🔍 DEBUG - BusDAO.addBus() called");
        System.out.println("  SQL: " + sql);
        System.out.println("  Values: [" + bus.getBusId() + ", " + bus.getBusNumber() + ", " + bus.getBusName() + ", " + 
                          bus.getModel() + ", " + bus.getCapacity() + ", " + bus.getStatus() + ", " + bus.getRoute() + "]");

        Connection conn = null;
        PreparedStatement stmt = null;

        try {
            conn = DatabaseConnection.getConnection();
            System.out.println("🔗 Database connection established: " + (conn != null));
            if (conn != null) {
                try { System.out.println("🔗 Auto-commit: " + conn.getAutoCommit()); } catch (SQLException ignored) {}
            }

            stmt = conn.prepareStatement(sql);

            // Set parameters with null checks.
            stmt.setString(1, bus.getBusId());
            stmt.setString(2, bus.getBusNumber());
            stmt.setString(3, bus.getBusName());
            stmt.setString(4, bus.getModel());
            stmt.setInt(5, bus.getCapacity());
            stmt.setString(6, bus.getStatus().toLowerCase());
            stmt.setString(7, bus.getRoute());

            // Optional: set query timeout if driver supports it
            try { stmt.setQueryTimeout(30); } catch (Throwable ignored) {}

            System.out.println("🚀 Executing SQL update...");
            System.out.println("⏰ Before executeUpdate - " + new java.util.Date());

            int rowsAffected = stmt.executeUpdate();

            System.out.println("⏰ After executeUpdate - " + new java.util.Date());
            System.out.println("✅ SQL executed successfully. Rows affected: " + rowsAffected);

            return rowsAffected > 0;

        } catch (SQLException e) {
            System.err.println("❌ SQL Error in addBus(): " + e.getMessage());
            System.err.println("❌ SQL State: " + e.getSQLState());
            System.err.println("❌ Error Code: " + e.getErrorCode());
            e.printStackTrace();
            throw e;
        } finally {
            if (stmt != null) {
                try { stmt.close(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
            if (conn != null) {
                try { conn.close(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
        }
    }

    // Helper to test DB connection and a simple query
    public void testConnection() {
        try (Connection conn = DatabaseConnection.getConnection()) {
            System.out.println("✅ Connection test successful: " + (conn != null));
            if (conn != null) {
                try { System.out.println("📊 Database/catalog: " + conn.getCatalog()); } catch (SQLException ignored) {}
                try { System.out.println("🔧 Auto-commit: " + conn.getAutoCommit()); } catch (SQLException ignored) {}

                try (Statement stmt = conn.createStatement();
                     ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM bus_management.buses")) {
                    if (rs.next()) {
                        System.out.println("📈 Current bus count: " + rs.getInt(1));
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("❌ Connection test failed: " + e.getMessage());
            e.printStackTrace();
        }
    }

    // Helper to run a simple insert test
    public boolean testInsert() throws SQLException {
        String sql = "INSERT INTO bus_management.buses (bus_id, bus_number, bus_name, model, capacity, status, route) VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, "TEST-" + System.currentTimeMillis());
            stmt.setString(2, "TEST-NUM-" + System.currentTimeMillis());
            stmt.setString(3, "Test Bus");
            stmt.setString(4, "Test Model");
            stmt.setInt(5, 40);
            stmt.setString(6, "available");
            stmt.setString(7, "Test Route");

            System.out.println("🧪 Testing simple insert...");
            int rows = stmt.executeUpdate();
            System.out.println("🧪 Test insert rows affected: " + rows);
            return rows > 0;
        }
    }

    public void updateBus(Bus bus) throws SQLException {
        // Update all fields except bus_id (which is the primary key)
        String sql = "UPDATE bus_management.buses SET bus_number=?, bus_name=?, model=?, capacity=?, status=?, route=? WHERE bus_id=?";
        
        System.out.println("🔧 Updating bus in database:");
        System.out.println("  SQL: " + sql);
        System.out.println("  bus_id: " + bus.getBusId());
        System.out.println("  bus_number: " + bus.getBusNumber());
        System.out.println("  bus_name: " + bus.getBusName());
        System.out.println("  model: " + bus.getModel());
        System.out.println("  capacity: " + bus.getCapacity());
        System.out.println("  status: " + bus.getStatus());
        System.out.println("  route: " + bus.getRoute());

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, bus.getBusNumber());
            stmt.setString(2, bus.getBusName());
            stmt.setString(3, bus.getModel());
            stmt.setInt(4, bus.getCapacity());
            stmt.setString(5, bus.getStatus());
            stmt.setString(6, bus.getRoute());
            stmt.setString(7, bus.getBusId()); // WHERE clause - original bus_id

            int rowsAffected = stmt.executeUpdate();
            System.out.println("✅ Update completed. Rows affected: " + rowsAffected);
        }
    }

    public void deleteBus(String busId) throws SQLException {
        String sql = "DELETE FROM bus_management.buses WHERE bus_id = ?";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, busId);
            stmt.executeUpdate();
        }
    }

    public Bus getBusById(String busId) throws SQLException {
        String sql = "SELECT * FROM bus_management.buses WHERE bus_id = ?";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, busId);

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Bus bus = new Bus();
                    bus.setId(rs.getInt("id"));
                    bus.setBusId(rs.getString("bus_id"));
                    bus.setBusNumber(rs.getString("bus_number"));
                    bus.setBusName(rs.getString("bus_name"));
                    bus.setCapacity(rs.getInt("capacity"));
                    bus.setBusType(rs.getString("bus_type"));
                    bus.setStatus(rs.getString("status"));
                    bus.setDriverName(rs.getString("driver_name"));
                    bus.setDriverPhone(rs.getString("driver_phone"));
                    bus.setRoute(rs.getString("route"));
                    bus.setFarePerKm(rs.getBigDecimal("fare_per_km"));
                    bus.setRegistrationNumber(rs.getString("registration_number"));
                    bus.setModel(rs.getString("model"));
                    bus.setYearOfManufacture(rs.getInt("year_of_manufacture"));
                    bus.setLastMaintenanceDate(rs.getDate("last_maintenance_date"));
                    bus.setNextMaintenanceDate(rs.getDate("next_maintenance_date"));
                    bus.setCreatedAt(rs.getTimestamp("created_at"));
                    bus.setUpdatedAt(rs.getTimestamp("updated_at"));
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
    
    public List<Bus> searchBuses(String fromCity, String toCity) throws SQLException {
        List<Bus> buses = new ArrayList<>();
        String sql = "SELECT id, bus_id, model, capacity, status, route FROM bus_management.buses " +
                    "WHERE status = 'available' AND (route LIKE ? OR route LIKE ?) ORDER BY id";

        String pattern1 = "%" + fromCity + "%" + toCity + "%";
        String pattern2 = "%" + toCity + "%" + fromCity + "%";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, pattern1);
            stmt.setString(2, pattern2);

            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Bus bus = new Bus();
                    bus.setId(rs.getInt("id"));
                    bus.setBusId(rs.getString("bus_id"));
                    bus.setModel(rs.getString("model"));
                    bus.setCapacity(rs.getInt("capacity"));
                    bus.setStatus(rs.getString("status"));
                    bus.setRoute(rs.getString("route"));
                    buses.add(bus);
                }
            }
        } catch (SQLException e) {
            System.err.println("❌ Error searching buses: " + e.getMessage());
            throw e;
        }
        return buses;
    }
}