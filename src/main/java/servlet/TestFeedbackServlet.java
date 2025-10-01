package servlet;

import dao.FeedbackDAO;
import model.Feedback;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

public class TestFeedbackServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        
        FeedbackDAO feedbackDAO = new FeedbackDAO();
        
        // Create sample feedback data
        Feedback feedback1 = new Feedback(1, 1, 5, "Excellent service! The bus was clean and on time.", "compliment");
        Feedback feedback2 = new Feedback(2, 2, 3, "The bus was late by 30 minutes. Please improve punctuality.", "complaint");
        Feedback feedback3 = new Feedback(3, 3, 4, "Good overall experience. Could use better air conditioning.", "suggestion");
        Feedback feedback4 = new Feedback(1, 4, 2, "Very uncomfortable seats and rude driver behavior.", "complaint");
        Feedback feedback5 = new Feedback(2, 5, 5, "Amazing journey! Will definitely book again.", "compliment");
        
        StringBuilder result = new StringBuilder();
        result.append("<h2>Sample Feedback Creation Results:</h2>");
        
        // Insert sample feedback
        if (feedbackDAO.submitFeedback(feedback1)) {
            result.append("<p>✅ Feedback 1 created successfully</p>");
        } else {
            result.append("<p>❌ Failed to create Feedback 1</p>");
        }
        
        if (feedbackDAO.submitFeedback(feedback2)) {
            result.append("<p>✅ Feedback 2 created successfully</p>");
        } else {
            result.append("<p>❌ Failed to create Feedback 2</p>");
        }
        
        if (feedbackDAO.submitFeedback(feedback3)) {
            result.append("<p>✅ Feedback 3 created successfully</p>");
        } else {
            result.append("<p>❌ Failed to create Feedback 3</p>");
        }
        
        if (feedbackDAO.submitFeedback(feedback4)) {
            result.append("<p>✅ Feedback 4 created successfully</p>");
        } else {
            result.append("<p>❌ Failed to create Feedback 4</p>");
        }
        
        if (feedbackDAO.submitFeedback(feedback5)) {
            result.append("<p>✅ Feedback 5 created successfully</p>");
        } else {
            result.append("<p>❌ Failed to create Feedback 5</p>");
        }
        
        result.append("<br><a href='").append(request.getContextPath()).append("/jsp/admin-feedback.jsp'>Go to Feedback Management</a>");
        
        response.getWriter().write(result.toString());
    }
}