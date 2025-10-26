package setup;

import config.DatabaseConfig;
import java.sql.Connection;
import java.sql.Statement;

public class SetupRoutesPrices {
    public static void main(String[] args) {
        String createTable = "CREATE TABLE IF NOT EXISTS route_prices (" +
            "id INT PRIMARY KEY AUTO_INCREMENT," +
            "from_city VARCHAR(100) NOT NULL," +
            "to_city VARCHAR(100) NOT NULL," +
            "base_price DECIMAL(10,2) NOT NULL," +
            "distance_km INT," +
            "estimated_time VARCHAR(50)," +
            "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP," +
            "updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP," +
            "UNIQUE KEY unique_route (from_city, to_city)" +
            ")";

        String insertRoutes = "INSERT INTO route_prices (from_city, to_city, base_price, distance_km, estimated_time) VALUES " +
            "('Colombo', 'Kandy', 1500.00, 115, '3 hours')," +
            "('Colombo', 'Galle', 1200.00, 119, '2.5 hours')," +
            "('Colombo', 'Jaffna', 2500.00, 364, '7 hours')," +
            "('Kandy', 'Nuwara Eliya', 1000.00, 76, '2.5 hours')," +
            "('Galle', 'Matara', 500.00, 32, '1 hour')," +
            "('Colombo', 'Negombo', 800.00, 37, '1 hour')," +
            "('Kandy', 'Dambulla', 900.00, 72, '1.5 hours')," +
            "('Colombo', 'Anuradhapura', 1800.00, 199, '4 hours') " +
            "ON DUPLICATE KEY UPDATE " +
            "base_price = VALUES(base_price), " +
            "distance_km = VALUES(distance_km), " +
            "estimated_time = VALUES(estimated_time)";

        try {
            DatabaseConfig config = new DatabaseConfig();
            try (Connection conn = config.getConnection();
                 Statement stmt = conn.createStatement()) {
                
                // Create table
                stmt.execute(createTable);
                System.out.println("Route prices table created successfully");
                
                // Insert sample data
                stmt.execute(insertRoutes);
                System.out.println("Sample routes inserted successfully");
                
            }
        } catch (Exception e) {
            System.err.println("Error setting up route prices: " + e.getMessage());
            e.printStackTrace();
        }
    }
}