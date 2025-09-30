package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;

public class TestUpdateServlet extends HttpServlet {
    
    private Connection getConnection() throws Exception {
        String url = "jdbc:mysql://localhost:3306/bus_management?useSSL=false&serverTimezone=UTC";
        String dbUser = "root";
        String dbPassword = "Bharana@2004";
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(url, dbUser, dbPassword);
    }
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        try (Connection conn = getConnection()) {
            // Get parameters
            String action = request.getParameter("action");
            String id = request.getParameter("id");
            String username = request.getParameter("username");
            String fullName = request.getParameter("fullName");
            String email = request.getParameter("email");
            String role = request.getParameter("role");
            
            // Debug output
            StringBuilder debug = new StringBuilder();
            debug.append("{");
            debug.append("\"debug\": true,");
            debug.append("\"action\": \"").append(action).append("\",");
            debug.append("\"id\": \"").append(id).append("\",");
            debug.append("\"username\": \"").append(username).append("\",");
            debug.append("\"fullName\": \"").append(fullName).append("\",");
            debug.append("\"email\": \"").append(email).append("\",");
            debug.append("\"role\": \"").append(role).append("\",");
            
            if ("update".equals(action) && id != null) {
                String sql = "UPDATE users SET username = ?, full_name = ?, email = ?, role = ? WHERE id = ?";
                PreparedStatement stmt = conn.prepareStatement(sql);
                stmt.setString(1, username);
                stmt.setString(2, fullName);
                stmt.setString(3, email);
                stmt.setString(4, role);
                stmt.setInt(5, Integer.parseInt(id));
                
                int result = stmt.executeUpdate();
                debug.append("\"rowsAffected\": ").append(result).append(",");
                debug.append("\"success\": ").append(result > 0);
            } else {
                debug.append("\"error\": \"Invalid action or missing ID\"");
            }
            
            debug.append("}");
            out.print(debug.toString());
            
        } catch (Exception e) {
            out.print("{\"success\": false, \"error\": \"" + e.getMessage() + "\"}");
        }
    }
}