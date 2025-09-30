package servlet;

import dao.DashboardStatsDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Map;

public class AdminDashboardServlet extends HttpServlet {
    
    private DashboardStatsDAO dashboardStatsDAO = new DashboardStatsDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String userRole = (String) session.getAttribute("userRole");
        
        if (session.getAttribute("loggedInUser") == null || !"admin".equals(userRole)) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }
        
        try {
            Map<String, Integer> stats = dashboardStatsDAO.getDashboardStats();
            request.setAttribute("dashboardStats", stats);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Failed to load dashboard statistics");
        }
        
        request.getRequestDispatcher("/jsp/admin-dashboard.jsp").forward(request, response);
    }
}