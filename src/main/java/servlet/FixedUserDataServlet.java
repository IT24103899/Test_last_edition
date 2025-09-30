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

public class FixedUserDataServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        try {
            // Direct database connection
            String url = "jdbc:mysql://localhost:3306/bus_management?useSSL=false&serverTimezone=UTC";
            String dbUser = "root";
            String dbPassword = "Bharana@2004";
            
            System.out.println("🔄 Attempting to connect to database...");
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(url, dbUser, dbPassword);
            System.out.println("✅ Database connection successful");
            
            String sql = "SELECT * FROM users ORDER BY created_at DESC";
            PreparedStatement stmt = conn.prepareStatement(sql);
            ResultSet rs = stmt.executeQuery();
            System.out.println("✅ Query executed successfully");
            
            StringBuilder json = new StringBuilder();
            json.append("{\"users\": [");
            
            boolean first = true;
            int userCount = 0;
            while (rs.next()) {
                userCount++;
                if (!first) json.append(",");
                first = false;
                
                json.append("{");
                json.append("\"id\": ").append(rs.getInt("id")).append(",");
                String username = rs.getString("username");
                String fullName = rs.getString("full_name");
                String email = rs.getString("email");
                String role = rs.getString("role");
                
                json.append("\"username\": \"").append(username != null ? username : "N/A").append("\",");
                json.append("\"fullName\": \"").append(fullName != null ? fullName : "N/A").append("\",");
                json.append("\"email\": \"").append(email != null ? email : "N/A").append("\",");
                json.append("\"role\": \"").append(role != null ? role : "passenger").append("\",");
                json.append("\"createdAt\": \"").append(rs.getString("created_at") != null ? rs.getString("created_at") : "").append("\"");
                json.append("}");
            }
            
            json.append("], \"counts\": {\"total\": 0, \"admin\": 0, \"staff\": 0, \"passenger\": 0}}");
            
            rs.close();
            stmt.close();
            conn.close();
            
            System.out.println("📊 Found " + userCount + " users in database");
            System.out.println("📝 JSON Response: " + json.toString());
            out.print(json.toString());
            System.out.println("✅ Fetched users successfully");
            
        } catch (Exception e) {
            System.err.println("❌ Error: " + e.getMessage());
            out.print("{\"error\": \"Failed to load users\", \"users\": []}");
        }
    }
}