package dao;

import model.BusLocation;
import Util.DatabaseConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * DAO class for bus location tracking operations
 */
public class BusLocationDAO {
    
    public boolean updateBusLocation(BusLocation location) {
        String sql = "INSERT INTO bus_locations (bus_number, latitude, longitude, speed, direction, status, current_route, last_update) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?) " +
                    "ON DUPLICATE KEY UPDATE latitude=?, longitude=?, speed=?, direction=?, status=?, current_route=?, last_update=?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            // Insert values
            stmt.setString(1, location.getBusNumber());
            stmt.setDouble(2, location.getLatitude());
            stmt.setDouble(3, location.getLongitude());
            stmt.setDouble(4, location.getSpeed());
            stmt.setString(5, location.getDirection());
            stmt.setString(6, location.getStatus());
            stmt.setString(7, location.getCurrentRoute());
            stmt.setTimestamp(8, location.getLastUpdate());
            
            // Update values
            stmt.setDouble(9, location.getLatitude());
            stmt.setDouble(10, location.getLongitude());
            stmt.setDouble(11, location.getSpeed());
            stmt.setString(12, location.getDirection());
            stmt.setString(13, location.getStatus());
            stmt.setString(14, location.getCurrentRoute());
            stmt.setTimestamp(15, location.getLastUpdate());
            
            return stmt.executeUpdate() > 0;
            
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public List<BusLocation> getAllBusLocations() {
        List<BusLocation> locations = new ArrayList<>();
        String sql = "SELECT * FROM bus_locations ORDER BY last_update DESC";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                BusLocation location = new BusLocation();
                location.setLocationId(rs.getInt("location_id"));
                location.setBusNumber(rs.getString("bus_number"));
                location.setLatitude(rs.getDouble("latitude"));
                location.setLongitude(rs.getDouble("longitude"));
                location.setSpeed(rs.getDouble("speed"));
                location.setDirection(rs.getString("direction"));
                location.setStatus(rs.getString("status"));
                location.setCurrentRoute(rs.getString("current_route"));
                location.setLastUpdate(rs.getTimestamp("last_update"));
                locations.add(location);
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return locations;
    }
    
    public BusLocation getBusLocation(String busNumber) {
        String sql = "SELECT * FROM bus_locations WHERE bus_number = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, busNumber);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                BusLocation location = new BusLocation();
                location.setLocationId(rs.getInt("location_id"));
                location.setBusNumber(rs.getString("bus_number"));
                location.setLatitude(rs.getDouble("latitude"));
                location.setLongitude(rs.getDouble("longitude"));
                location.setSpeed(rs.getDouble("speed"));
                location.setDirection(rs.getString("direction"));
                location.setStatus(rs.getString("status"));
                location.setCurrentRoute(rs.getString("current_route"));
                location.setLastUpdate(rs.getTimestamp("last_update"));
                return location;
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return null;
    }
}