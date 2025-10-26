package util;

import config.DatabaseConfig;
import java.io.BufferedReader;
import java.io.FileReader;
import java.sql.Connection;
import java.sql.Statement;

public class DatabaseSetup {
    public static void main(String[] args) {
        DatabaseConfig databaseConfig = new DatabaseConfig();
        String sqlFilePath = "create_routes_prices_table.sql";
        
        try (Connection conn = databaseConfig.getConnection();
             BufferedReader reader = new BufferedReader(new FileReader(sqlFilePath))) {
            
            StringBuilder script = new StringBuilder();
            String line;
            while ((line = reader.readLine()) != null) {
                if (!line.trim().isEmpty() && !line.trim().startsWith("--")) {
                    script.append(line);
                    if (line.trim().endsWith(";")) {
                        // Execute each complete SQL statement
                        try (Statement stmt = conn.createStatement()) {
                            String sql = script.toString().trim();
                            stmt.execute(sql);
                            System.out.println("Executed SQL statement successfully");
                        }
                        script.setLength(0);
                    }
                }
            }
            System.out.println("Route prices table created and populated successfully!");
            
        } catch (Exception e) {
            System.err.println("Error executing SQL script: " + e.getMessage());
            e.printStackTrace();
        }
    }
}