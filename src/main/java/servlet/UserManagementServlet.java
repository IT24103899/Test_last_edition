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
import java.sql.ResultSet;

public class UserManagementServlet extends HttpServlet {
    
    private Connection getConnection() throws Exception {
        String url = "jdbc:mysql://localhost:3306/bus_management?useSSL=false&serverTimezone=UTC";
        String dbUser = "root";
        String dbPassword = "Bharana@2004";
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(url, dbUser, dbPassword);
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        try (Connection conn = getConnection()) {
            String sql = "SELECT id, username, full_name, email, role, created_at FROM users ORDER BY id";
            PreparedStatement stmt = conn.prepareStatement(sql);
            ResultSet rs = stmt.executeQuery();
            
            StringBuilder json = new StringBuilder();
            json.append("{\"users\": [");
            
            boolean first = true;
            while (rs.next()) {
                if (!first) json.append(",");
                first = false;
                
                json.append("{");
                json.append("\"id\": ").append(rs.getInt("id")).append(",");
                
                String username = rs.getString("username");
                String fullName = rs.getString("full_name");
                String email = rs.getString("email");
                String role = rs.getString("role");
                String createdAt = rs.getString("created_at");
                
                json.append("\"username\": \"").append(username != null ? username : "").append("\",");
                json.append("\"fullName\": \"").append(fullName != null ? fullName : "").append("\",");
                json.append("\"email\": \"").append(email != null ? email : "").append("\",");
                json.append("\"phone\": \"\",");
                json.append("\"role\": \"").append(role != null ? role : "passenger").append("\",");
                json.append("\"createdAt\": \"").append(createdAt != null ? createdAt : "").append("\"");
                json.append("}");
            }
            
            json.append("]}");
            out.print(json.toString());
            System.out.println("✅ User data sent: " + json.toString());
            
        } catch (Exception e) {
            System.err.println("❌ Error in UserManagementServlet: " + e.getMessage());
            e.printStackTrace();
            out.print("{\"error\": \"" + e.getMessage() + "\", \"users\": []}");
        }
    }
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        try {
            String action = request.getParameter("action");
            
            if ("update".equals(action)) {
                String id = request.getParameter("id");
                String username = request.getParameter("username");
                String fullName = request.getParameter("fullName");
                String email = request.getParameter("email");
                String role = request.getParameter("role");
                
                if (id == null || id.trim().isEmpty()) {
                    out.print("{\"success\": false, \"error\": \"User ID is required\"}");
                    return;
                }
                
                if (username == null || username.trim().isEmpty()) {
                    out.print("{\"success\": false, \"error\": \"Username is required\"}");
                    return;
                }
                
                if (fullName == null || fullName.trim().isEmpty()) {
                    out.print("{\"success\": false, \"error\": \"Full name is required\"}");
                    return;
                }
                
                if (email == null || email.trim().isEmpty()) {
                    out.print("{\"success\": false, \"error\": \"Email is required\"}");
                    return;
                }
                
                if (role == null || role.trim().isEmpty()) {
                    out.print("{\"success\": false, \"error\": \"Role is required\"}");
                    return;
                }
                
                try (Connection conn = getConnection()) {
                    String sql = "UPDATE users SET username = ?, full_name = ?, email = ?, role = ? WHERE id = ?";
                    PreparedStatement stmt = conn.prepareStatement(sql);
                    stmt.setString(1, username.trim());
                    stmt.setString(2, fullName.trim());
                    stmt.setString(3, email.trim());
                    stmt.setString(4, role.trim());
                    stmt.setInt(5, Integer.parseInt(id.trim()));
                    
                    int rowsUpdated = stmt.executeUpdate();
                    
                    if (rowsUpdated > 0) {
                        out.print("{\"success\": true, \"message\": \"User updated successfully\"}");
                    } else {
                        out.print("{\"success\": false, \"error\": \"User not found or no changes made\"}");
                    }
                }
                
            } else if ("add".equals(action)) {
                // Add user logic here
                out.print("{\"success\": false, \"error\": \"Add functionality not implemented\"}");
                
            } else if ("delete".equals(action)) {
                // Delete user logic here
                out.print("{\"success\": false, \"error\": \"Delete functionality not implemented\"}");
                
            } else {
                out.print("{\"success\": false, \"error\": \"Invalid action: " + action + "\"}");
            }
            
        } catch (NumberFormatException e) {
            out.print("{\"success\": false, \"error\": \"Invalid user ID format\"}");
        } catch (Exception e) {
            out.print("{\"success\": false, \"error\": \"Database error: " + e.getMessage() + "\"}");
        }
    }
}