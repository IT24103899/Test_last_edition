package Util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DatabaseConnection {
    // ✅ CORRECT URL FORMAT - NO /Schemas/ - WITH SSL PARAMETER
    private static final String URL = "jdbc:mysql://localhost:3306/bus_management?useSSL=false&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASSWORD = "Bharana@2004"; // Your actual password
    private static final String DRIVER = "com.mysql.cj.jdbc.Driver";

    static {
        try {
            Class.forName(DRIVER);
            System.out.println("✅ MySQL Driver loaded successfully");
        } catch (ClassNotFoundException e) {
            System.err.println("❌ MySQL Driver NOT found: " + e.getMessage());
            throw new ExceptionInInitializerError(e);
        }
    }

    public static Connection getConnection() throws SQLException {
        try {
            Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
            System.out.println("✅ Database connection established");
            return conn;
        } catch (SQLException e) {
            System.err.println("❌ Database connection FAILED: " + e.getMessage());
            throw e;
        }
    }
}