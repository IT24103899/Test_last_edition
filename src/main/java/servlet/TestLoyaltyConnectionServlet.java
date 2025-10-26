package servlet;

import config.DatabaseConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.*;

public class TestLoyaltyConnectionServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        response.setCharacterEncoding("UTF-8");
        
        StringBuilder html = new StringBuilder();
        html.append("<h2>Database Connection Test:</h2>");
        
        try (Connection conn = DatabaseConfig.getConnectionWithFallback()) {
            html.append("<p>✅ Database connection successful!</p>");
            
            // Test users table
            String query = "SELECT id, full_name, loyalty_points FROM users LIMIT 5";
            try (PreparedStatement stmt = conn.prepareStatement(query)) {
                ResultSet rs = stmt.executeQuery();
                html.append("<h3>Users Table:</h3>");
                html.append("<table border='1'>");
                html.append("<tr><th>ID</th><th>Name</th><th>Loyalty Points</th></tr>");
                while (rs.next()) {
                    html.append("<tr>");
                    html.append("<td>").append(rs.getInt("id")).append("</td>");
                    html.append("<td>").append(rs.getString("full_name")).append("</td>");
                    html.append("<td>").append(rs.getInt("loyalty_points")).append("</td>");
                    html.append("</tr>");
                }
                html.append("</table>");
            }
            
            // Test loyalty_transactions table
            try {
                String query2 = "SELECT COUNT(*) FROM loyalty_transactions";
                try (PreparedStatement stmt = conn.prepareStatement(query2)) {
                    ResultSet rs = stmt.executeQuery();
                    if (rs.next()) {
                        html.append("<p>✅ loyalty_transactions table exists with ").append(rs.getInt(1)).append(" records</p>");
                    }
                }
            } catch (SQLException e) {
                html.append("<p>❌ loyalty_transactions table error: ").append(e.getMessage()).append("</p>");
            }
            
        } catch (SQLException e) {
            html.append("<p>❌ Database error: ").append(e.getMessage()).append("</p>");
        }
        
        response.getWriter().write(html.toString());
    }
}