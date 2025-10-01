package servlet;

import Util.DatabaseConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class TestDatabaseServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        StringBuilder result = new StringBuilder();
        
        result.append("<h2>Database Connection Test</h2>");
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            if (conn != null) {
                result.append("<p>✅ Database connection successful!</p>");
                
                // Check if feedback table exists
                String checkTableSql = "SHOW TABLES LIKE 'feedback'";
                try (PreparedStatement stmt = conn.prepareStatement(checkTableSql);
                     ResultSet rs = stmt.executeQuery()) {
                    
                    if (rs.next()) {
                        result.append("<p>✅ Feedback table exists</p>");
                        
                        // Count feedback records
                        String countSql = "SELECT COUNT(*) as count FROM bus_management.feedback";
                        try (PreparedStatement countStmt = conn.prepareStatement(countSql);
                             ResultSet countRs = countStmt.executeQuery()) {
                            
                            if (countRs.next()) {
                                int count = countRs.getInt("count");
                                result.append("<p>📊 Total feedback records: ").append(count).append("</p>");
                                
                                if (count == 0) {
                                    result.append("<p>⚠️ No feedback data found. <a href='")
                                          .append(request.getContextPath())
                                          .append("/test-feedback'>Click here to create sample data</a></p>");
                                }
                            }
                        }
                        
                        // Show table structure
                        String describeSql = "DESCRIBE bus_management.feedback";
                        try (PreparedStatement descStmt = conn.prepareStatement(describeSql);
                             ResultSet descRs = descStmt.executeQuery()) {
                            
                            result.append("<h3>Feedback Table Structure:</h3><table border='1'>");
                            result.append("<tr><th>Field</th><th>Type</th><th>Null</th><th>Key</th><th>Default</th></tr>");
                            
                            while (descRs.next()) {
                                result.append("<tr>")
                                      .append("<td>").append(descRs.getString("Field")).append("</td>")
                                      .append("<td>").append(descRs.getString("Type")).append("</td>")
                                      .append("<td>").append(descRs.getString("Null")).append("</td>")
                                      .append("<td>").append(descRs.getString("Key")).append("</td>")
                                      .append("<td>").append(descRs.getString("Default")).append("</td>")
                                      .append("</tr>");
                            }
                            result.append("</table>");
                        }
                        
                    } else {
                        result.append("<p>❌ Feedback table does not exist</p>");
                    }
                }
                
            } else {
                result.append("<p>❌ Failed to connect to database</p>");
            }
            
        } catch (Exception e) {
            result.append("<p>❌ Database error: ").append(e.getMessage()).append("</p>");
            e.printStackTrace();
        }
        
        result.append("<br><a href='").append(request.getContextPath()).append("/jsp/admin-feedback.jsp'>Go to Feedback Management</a>");
        
        response.getWriter().write(result.toString());
    }
}