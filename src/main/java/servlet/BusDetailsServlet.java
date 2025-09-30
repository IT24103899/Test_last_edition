package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class BusDetailsServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        String busId = request.getParameter("id");
        
        try {
            String url = "jdbc:mysql://localhost:3306/bus_management?useSSL=false&serverTimezone=UTC";
            String dbUser = "root";
            String dbPassword = "Bharana@2004";
            
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(url, dbUser, dbPassword);
            
            String sql = "SELECT * FROM buses WHERE bus_id = ?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, busId);
            
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                StringBuilder json = new StringBuilder();
                json.append("{");
                json.append("\"id\": \"").append(rs.getString("bus_id")).append("\",");
                json.append("\"busName\": \"").append(rs.getString("model")).append("\",");
                json.append("\"route\": \"").append(rs.getString("route")).append("\",");
                json.append("\"departureTime\": \"08:00\",");
                json.append("\"arrivalTime\": \"12:00\",");
                json.append("\"capacity\": ").append(rs.getInt("capacity")).append(",");
                json.append("\"price\": 500.00");
                json.append("}");
                
                response.getWriter().write(json.toString());
            } else {
                response.getWriter().write("{\"error\": \"Bus not found\"}");
            }
            
            rs.close();
            stmt.close();
            conn.close();
            
        } catch (Exception e) {
            response.getWriter().write("{\"error\": \"Failed to load bus details\"}");
        }
    }
}