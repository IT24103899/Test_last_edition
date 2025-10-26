package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.*;

public class MySQLPasswordTestServlet extends HttpServlet {
    
    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        response.setCharacterEncoding("UTF-8");
        
        StringBuilder html = new StringBuilder();
        html.append("<h2>MySQL Password Test Results:</h2>");
        
        // Test common passwords
        String[] passwords = {"", "root", "password", "admin", "123456"};
        
        for (String pwd : passwords) {
            try (Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/bus_management", "root", pwd)) {
                html.append("<p>✅ SUCCESS: Password '").append(pwd.isEmpty() ? "(empty)" : pwd).append("' works!</p>");
                
                // Test a simple query
                try (Statement stmt = conn.createStatement()) {
                    ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM users");
                    if (rs.next()) {
                        html.append("<p>Database has ").append(rs.getInt(1)).append(" users</p>");
                    }
                }
                break; // Stop on first success
                
            } catch (SQLException e) {
                html.append("<p>❌ FAILED: Password '").append(pwd.isEmpty() ? "(empty)" : pwd).append("' - ").append(e.getMessage()).append("</p>");
            }
        }
        
        response.getWriter().write(html.toString());
    }
}