package servlet;

import Util.DatabaseConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.*;

public class CheckTableStructureServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        response.setCharacterEncoding("UTF-8");
        
        StringBuilder html = new StringBuilder();
        html.append("<h2>Database Table Structure Check:</h2>");
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            // Check users table structure
            html.append("<h3>Users Table Structure:</h3>");
            DatabaseMetaData metaData = conn.getMetaData();
            ResultSet columns = metaData.getColumns(null, null, "users", null);
            
            html.append("<table border='1'>");
            html.append("<tr><th>Column</th><th>Type</th><th>Nullable</th></tr>");
            
            boolean hasLoyaltyPoints = false;
            while (columns.next()) {
                String columnName = columns.getString("COLUMN_NAME");
                String dataType = columns.getString("TYPE_NAME");
                String nullable = columns.getString("IS_NULLABLE");
                
                if ("loyalty_points".equals(columnName)) {
                    hasLoyaltyPoints = true;
                }
                
                html.append("<tr>");
                html.append("<td>").append(columnName).append("</td>");
                html.append("<td>").append(dataType).append("</td>");
                html.append("<td>").append(nullable).append("</td>");
                html.append("</tr>");
            }
            html.append("</table>");
            
            if (!hasLoyaltyPoints) {
                html.append("<p style='color: red;'>❌ loyalty_points column is MISSING!</p>");
                html.append("<p>Adding loyalty_points column...</p>");
                
                // Add the missing column
                String alterQuery = "ALTER TABLE users ADD COLUMN loyalty_points INT DEFAULT 0";
                try (Statement stmt = conn.createStatement()) {
                    stmt.executeUpdate(alterQuery);
                    html.append("<p style='color: green;'>✅ loyalty_points column added successfully!</p>");
                }
            } else {
                html.append("<p style='color: green;'>✅ loyalty_points column exists!</p>");
            }
            
            // Check if loyalty_transactions table exists
            html.append("<h3>Loyalty Transactions Table:</h3>");
            try {
                String checkQuery = "SELECT COUNT(*) FROM loyalty_transactions";
                try (Statement stmt = conn.createStatement()) {
                    ResultSet rs = stmt.executeQuery(checkQuery);
                    if (rs.next()) {
                        html.append("<p style='color: green;'>✅ loyalty_transactions table exists with ").append(rs.getInt(1)).append(" records</p>");
                    }
                }
            } catch (SQLException e) {
                html.append("<p style='color: red;'>❌ loyalty_transactions table missing: ").append(e.getMessage()).append("</p>");
                html.append("<p>Creating loyalty_transactions table...</p>");
                
                String createQuery = "CREATE TABLE loyalty_transactions (" +
                    "id INT AUTO_INCREMENT PRIMARY KEY, " +
                    "user_id INT NOT NULL, " +
                    "points INT NOT NULL, " +
                    "transaction_type ENUM('EARNED', 'REDEEMED') NOT NULL, " +
                    "reason VARCHAR(255), " +
                    "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
                    "FOREIGN KEY (user_id) REFERENCES users(id)" +
                    ")";
                
                try (Statement stmt = conn.createStatement()) {
                    stmt.executeUpdate(createQuery);
                    html.append("<p style='color: green;'>✅ loyalty_transactions table created successfully!</p>");
                }
            }
            
        } catch (SQLException e) {
            html.append("<p style='color: red;'>❌ Database error: ").append(e.getMessage()).append("</p>");
        }
        
        response.getWriter().write(html.toString());
    }
}