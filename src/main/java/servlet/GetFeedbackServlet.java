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

public class GetFeedbackServlet extends HttpServlet {
    private FeedbackDAO feedbackDAO = new FeedbackDAO();
    private Gson gson = new Gson();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        Map<String, Object> result = new HashMap<>();
        
        try {
            System.out.println("GetFeedbackServlet: Starting to load feedback...");
            List<Feedback> feedbackList = feedbackDAO.getAllFeedback();
            System.out.println("GetFeedbackServlet: Loaded " + feedbackList.size() + " feedback items");
            
            result.put("success", true);
            result.put("feedback", feedbackList);
            result.put("count", feedbackList.size());
            
        } catch (Exception e) {
            System.err.println("GetFeedbackServlet Error: " + e.getMessage());
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "Error loading feedback: " + e.getMessage());
        }
        
        String jsonResponse = gson.toJson(result);
        System.out.println("GetFeedbackServlet: Sending response: " + jsonResponse);
        response.getWriter().write(jsonResponse);
    }
}