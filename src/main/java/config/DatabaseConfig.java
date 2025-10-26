package config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DatabaseConfig {
    
    private static final String DB_URL = "jdbc:mysql://localhost:3306/bus_management?useSSL=false&serverTimezone=UTC";
    private static final String DB_USER = "root";
    private static final String DB_PASSWORD = "Bharana@2004";
    
    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }
    }
    
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
    }
    
    public static Connection getConnectionWithFallback() throws SQLException {
        String[] passwords = {"Bharana@2004", "root", "", "password", "admin"};
        
        SQLException lastException = null;
        
        for (String password : passwords) {
            try {
                return DriverManager.getConnection(DB_URL, DB_USER, password);
            } catch (SQLException e) {
                lastException = e;
            }
        }
        
        throw lastException;
    }
}