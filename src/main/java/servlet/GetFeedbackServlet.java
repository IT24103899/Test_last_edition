package servlet;

import dao.FeedbackDAO;
import model.Feedback;
import Util.HarmfulContentDetector;
import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.google.gson.JsonArray;
import com.google.gson.JsonElement;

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
            
            // Add harmful content detection
            JsonArray feedbackArray = new JsonArray();
            for (Feedback feedback : feedbackList) {
                JsonObject feedbackObj = gson.toJsonTree(feedback).getAsJsonObject();
                
                boolean isHarmful = HarmfulContentDetector.isHarmful(feedback.getFeedbackText());
                String harmfulReason = HarmfulContentDetector.getHarmfulReason(feedback.getFeedbackText());
                
                feedbackObj.addProperty("isHarmful", isHarmful);
                if (harmfulReason != null) {
                    feedbackObj.addProperty("harmfulReason", harmfulReason);
                }
                
                feedbackArray.add(feedbackObj);
            }
            
            result.put("success", true);
            result.put("feedback", feedbackArray);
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