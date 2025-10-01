package servlet;

import dao.FeedbackDAO;
import model.Feedback;
import com.google.gson.Gson;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/get-notifications")
public class GetNotificationsServlet extends HttpServlet {
    private FeedbackDAO feedbackDAO = new FeedbackDAO();
    private Gson gson = new Gson();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        Map<String, Object> result = new HashMap<>();
        
        try {
            Integer userId = (Integer) request.getSession().getAttribute("userId");
            
            if (userId == null) {
                result.put("success", false);
                result.put("message", "User not logged in");
                response.getWriter().write(gson.toJson(result));
                return;
            }
            
            List<Feedback> notifications = feedbackDAO.getUserFeedbackWithResponses(userId);
            
            result.put("success", true);
            result.put("notifications", notifications);
            result.put("count", notifications.size());
            
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "Error loading notifications: " + e.getMessage());
        }
        
        response.getWriter().write(gson.toJson(result));
    }
}