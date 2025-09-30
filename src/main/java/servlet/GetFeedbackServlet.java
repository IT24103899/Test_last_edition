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

@WebServlet("/get-feedback")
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
            List<Feedback> feedbackList = feedbackDAO.getAllFeedback();
            result.put("success", true);
            result.put("feedback", feedbackList);
            
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "Error loading feedback: " + e.getMessage());
            e.printStackTrace();
        }
        
        response.getWriter().write(gson.toJson(result));
    }
}