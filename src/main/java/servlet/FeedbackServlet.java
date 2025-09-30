package servlet;

import dao.FeedbackDAO;
import model.Feedback;
import com.google.gson.Gson;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/submit-feedback")
public class FeedbackServlet extends HttpServlet {
    private FeedbackDAO feedbackDAO = new FeedbackDAO();
    private Gson gson = new Gson();
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        
        Map<String, Object> result = new HashMap<>();
        
        if (userId == null) {
            result.put("success", false);
            result.put("message", "Please login to submit feedback");
            response.getWriter().write(gson.toJson(result));
            return;
        }
        
        try {
            int rating = Integer.parseInt(request.getParameter("rating"));
            String feedbackText = request.getParameter("feedbackText");
            String feedbackType = request.getParameter("feedbackType");
            String bookingIdStr = request.getParameter("bookingId");
            
            int bookingId = 0;
            if (bookingIdStr != null && !bookingIdStr.isEmpty()) {
                bookingId = Integer.parseInt(bookingIdStr);
            }
            
            Feedback feedback = new Feedback(userId, bookingId, rating, feedbackText, feedbackType);
            
            if (feedbackDAO.submitFeedback(feedback)) {
                result.put("success", true);
                result.put("message", "Feedback submitted successfully!");
            } else {
                result.put("success", false);
                result.put("message", "Failed to submit feedback");
            }
            
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "Error: " + e.getMessage());
            e.printStackTrace();
        }
        
        response.getWriter().write(gson.toJson(result));
    }
}