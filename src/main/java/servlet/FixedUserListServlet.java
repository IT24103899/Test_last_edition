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
import java.util.HashSet;
import java.util.Set;

public class FixedUserListServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        try {
            String url = "jdbc:mysql://localhost:3306/bus_management?useSSL=false&serverTimezone=UTC";
            String dbUser = "root";
            String dbPassword = "Bharana@2004";
            
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(url, dbUser, dbPassword);
            
            String sql = "SELECT DISTINCT id, username, full_name, email, role, created_at FROM users ORDER BY id";
            PreparedStatement stmt = conn.prepareStatement(sql);
            ResultSet rs = stmt.executeQuery();
            
            StringBuilder json = new StringBuilder();
            json.append("{\"users\": [");
            
            boolean first = true;
            Set<Integer> seenIds = new HashSet<>();
            
            while (rs.next()) {
                int id = rs.getInt("id");
                if (seenIds.contains(id)) continue; // Skip duplicates
                seenIds.add(id);
                
                if (!first) json.append(",");
                first = false;
                
                json.append("{");
                json.append("\"id\": ").append(id).append(",");
                json.append("\"username\": \"").append(rs.getString("username") != null ? rs.getString("username") : "").append("\",");
                json.append("\"fullName\": \"").append(rs.getString("full_name") != null ? rs.getString("full_name") : "").append("\",");
                json.append("\"email\": \"").append(rs.getString("email") != null ? rs.getString("email") : "").append("\",");
                json.append("\"role\": \"").append(rs.getString("role") != null ? rs.getString("role") : "passenger").append("\",");
                json.append("\"createdAt\": \"").append(rs.getString("created_at") != null ? rs.getString("created_at") : "").append("\"");
                json.append("}");
            }
            
            json.append("]}");
            
            rs.close();
            stmt.close();
            conn.close();
            
            out.print(json.toString());
            
        } catch (Exception e) {
            out.print("{\"error\": \"" + e.getMessage() + "\", \"users\": []}");
        }
    }
}