package dao;

import model.RoutePrice;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import config.DatabaseConfig;

public class RoutePriceDAO {
    private final DatabaseConfig databaseConfig;

    public RoutePriceDAO() {
        databaseConfig = new DatabaseConfig();
    }

    public List<RoutePrice> getAllRoutes() throws SQLException {
        List<RoutePrice> routes = new ArrayList<>();
        String query = "SELECT * FROM route_prices ORDER BY from_city, to_city";
        
        try (Connection conn = databaseConfig.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                RoutePrice route = new RoutePrice();
                route.setId(rs.getInt("id"));
                route.setFromCity(rs.getString("from_city"));
                route.setToCity(rs.getString("to_city"));
                route.setBasePrice(rs.getDouble("base_price"));
                route.setDistanceKm(rs.getInt("distance_km"));
                route.setEstimatedTime(rs.getString("estimated_time"));
                routes.add(route);
            }
        }
        return routes;
    }

    public RoutePrice getRoutePrice(String fromCity, String toCity) throws SQLException {
        String query = "SELECT * FROM route_prices WHERE from_city = ? AND to_city = ?";
        
        try (Connection conn = databaseConfig.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setString(1, fromCity);
            stmt.setString(2, toCity);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    RoutePrice route = new RoutePrice();
                    route.setId(rs.getInt("id"));
                    route.setFromCity(rs.getString("from_city"));
                    route.setToCity(rs.getString("to_city"));
                    route.setBasePrice(rs.getDouble("base_price"));
                    route.setDistanceKm(rs.getInt("distance_km"));
                    route.setEstimatedTime(rs.getString("estimated_time"));
                    return route;
                }
            }
        }
        return null;
    }

    public void addRoute(RoutePrice route) throws SQLException {
        String query = "INSERT INTO route_prices (from_city, to_city, base_price, distance_km, estimated_time) VALUES (?, ?, ?, ?, ?)";
        
        try (Connection conn = databaseConfig.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setString(1, route.getFromCity());
            stmt.setString(2, route.getToCity());
            stmt.setDouble(3, route.getBasePrice());
            stmt.setInt(4, route.getDistanceKm());
            stmt.setString(5, route.getEstimatedTime());
            
            stmt.executeUpdate();
        }
    }

    public void updateRoute(RoutePrice route) throws SQLException {
        String query = "UPDATE route_prices SET base_price = ?, distance_km = ?, estimated_time = ? WHERE from_city = ? AND to_city = ?";
        
        try (Connection conn = databaseConfig.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setDouble(1, route.getBasePrice());
            stmt.setInt(2, route.getDistanceKm());
            stmt.setString(3, route.getEstimatedTime());
            stmt.setString(4, route.getFromCity());
            stmt.setString(5, route.getToCity());
            
            stmt.executeUpdate();
        }
    }

    public void deleteRoute(int id) throws SQLException {
        String query = "DELETE FROM route_prices WHERE id = ?";
        
        try (Connection conn = databaseConfig.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, id);
            stmt.executeUpdate();
        }
    }
}