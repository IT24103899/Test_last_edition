package servlet;

import dao.FeedbackDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

public class RespondFeedbackServlet extends HttpServlet {
    private FeedbackDAO feedbackDAO = new FeedbackDAO();
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        try {
            String action = request.getParameter("action");
            int feedbackId = Integer.parseInt(request.getParameter("feedbackId"));
            Integer adminId = (Integer) request.getSession().getAttribute("userId");
            
            if (adminId == null) {
                response.getWriter().write("{\"success\": false, \"message\": \"Not authenticated\"}");
                return;
            }
            
            boolean success = false;
            
            if ("respond".equals(action)) {
                String adminResponse = request.getParameter("adminResponse");
                success = feedbackDAO.respondToFeedback(feedbackId, adminResponse, adminId);
            } else if ("resolve".equals(action)) {
                success = feedbackDAO.markAsResolved(feedbackId);
            } else if ("delete".equals(action)) {
                success = feedbackDAO.deleteFeedback(feedbackId);
            }
            
            response.getWriter().write("{\"success\": " + success + "}");
            
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("{\"success\": false, \"message\": \"" + e.getMessage() + "\"}");
        }
    }
}