package servlet;

import dao.DashboardStatsDAO;
import com.google.gson.Gson;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.Map;

public class DashboardStatsServlet extends HttpServlet {
    
    private DashboardStatsDAO dashboardStatsDAO = new DashboardStatsDAO();
    private Gson gson = new Gson();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        System.out.println("🔍 DashboardStatsServlet: GET request received");
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.setHeader("Access-Control-Allow-Origin", "*");
        
        try {
            System.out.println("📊 Fetching dashboard stats...");
            Map<String, Integer> stats = dashboardStatsDAO.getDashboardStats();
            System.out.println("✅ Stats retrieved: " + stats);
            
            // Ensure we have some default values if database is empty
            if (stats.isEmpty()) {
                stats.put("totalUsers", 0);
                stats.put("activeBuses", 0);
                stats.put("totalSchedules", 0);
                stats.put("totalBuses", 0);
            }
            
            String jsonResponse = gson.toJson(stats);
            System.out.println("📤 Sending JSON: " + jsonResponse);
            
            response.getWriter().write(jsonResponse);
        } catch (Exception e) {
            System.err.println("❌ Error in DashboardStatsServlet: " + e.getMessage());
            e.printStackTrace();
            
            // Send fallback data
            String fallbackJson = "{\"totalUsers\":0,\"activeBuses\":0,\"totalSchedules\":0,\"totalBuses\":0,\"error\":\"" + e.getMessage() + "\"}";
            response.getWriter().write(fallbackJson);
        }
    }
}