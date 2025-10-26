package Util;

import jakarta.servlet.ServletContextListener;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.annotation.WebListener;
import java.sql.Driver;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Enumeration;

@WebListener
public class DatabaseCleanupListener implements ServletContextListener {
    
    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        // Cleanup MySQL connections and threads
        try {
            // Deregister JDBC drivers
            Enumeration<Driver> drivers = DriverManager.getDrivers();
            while (drivers.hasMoreElements()) {
                Driver driver = drivers.nextElement();
                if (driver.getClass().getName().contains("mysql")) {
                    DriverManager.deregisterDriver(driver);
                    System.out.println("✅ MySQL driver deregistered: " + driver.getClass().getName());
                }
            }
            
            // Force MySQL cleanup thread shutdown
            try {
                Class<?> cleanupThreadClass = Class.forName("com.mysql.cj.jdbc.AbandonedConnectionCleanupThread");
                cleanupThreadClass.getMethod("checkedShutdown").invoke(null);
                System.out.println("✅ MySQL cleanup thread shutdown");
            } catch (Exception e) {
                System.out.println("⚠️ MySQL cleanup thread shutdown failed: " + e.getMessage());
            }
            
        } catch (SQLException e) {
            System.err.println("❌ Error during database cleanup: " + e.getMessage());
        }
    }
    
    @Override
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println("✅ Database cleanup listener initialized");
    }
}