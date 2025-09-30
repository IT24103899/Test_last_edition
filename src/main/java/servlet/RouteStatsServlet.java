package servlet;

import Util.DatabaseConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class RouteStatsServlet extends HttpServlet {
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        try {
            int totalRoutes = 0;
            
            String sql = "SELECT COUNT(*) as route_count FROM bus_management.routes";
            
            try (Connection conn = DatabaseConnection.getConnection();
                 PreparedStatement stmt = conn.prepareStatement(sql);
                 ResultSet rs = stmt.executeQuery()) {
                
                if (rs.next()) {
                    totalRoutes = rs.getInt("route_count");
                }
            }
            
            out.print("{");
            out.print("\"totalRoutes\":" + totalRoutes);
            out.print("}");
            
        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"error\":\"Failed to load route stats\"}");
        }
    }
}