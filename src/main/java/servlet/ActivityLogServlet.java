package servlet;

import dao.ActivityLogDAO;
import model.ActivityLog;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

public class ActivityLogServlet extends HttpServlet {
    private ActivityLogDAO activityDAO = new ActivityLogDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Get recent activities (last 100)
        List<ActivityLog> recentLogs = activityDAO.getRecentActivities(100);
        
        request.setAttribute("activityLogs", recentLogs);
        request.getRequestDispatcher("/jsp/activity-logs.jsp").forward(request, response);
    }
}