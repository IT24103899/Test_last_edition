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

public class TestUserConnectionServlet extends HttpServlet {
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
            
            String sql = "SELECT * FROM users";
            PreparedStatement stmt = conn.prepareStatement(sql);
            ResultSet rs = stmt.executeQuery();
            
            StringBuilder json = new StringBuilder();
            json.append("{\"users\": [");
            
            boolean first = true;
            int count = 0;
            while (rs.next()) {
                count++;
                if (!first) json.append(",");
                first = false;
                
                json.append("{");
                json.append("\"id\": ").append(rs.getInt("id")).append(",");
                json.append("\"username\": \"").append(rs.getString("username")).append("\",");
                json.append("\"fullName\": \"").append(rs.getString("full_name")).append("\",");
                json.append("\"email\": \"").append(rs.getString("email")).append("\",");
                json.append("\"role\": \"").append(rs.getString("role")).append("\",");
                json.append("\"createdAt\": \"").append(rs.getString("created_at")).append("\"");
                json.append("}");
            }
            
            json.append("], \"total\": ").append(count).append("}");
            
            rs.close();
            stmt.close();
            conn.close();
            
            out.print(json.toString());
            
        } catch (Exception e) {
            out.print("{\"error\": \"" + e.getMessage() + "\", \"users\": [], \"total\": 0}");
        }
    }
}