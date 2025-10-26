package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import loyalty.LoyaltyService;
import loyalty.LoyaltyTransaction;
import com.google.gson.Gson;
import java.io.IOException;
import java.sql.*;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class LoyaltyServlet extends HttpServlet {
    
    private LoyaltyService loyaltyService;
    private Gson gson;
    
    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }
    }
    
    @Override
    public void init() throws ServletException {
        loyaltyService = new LoyaltyService();
        gson = new Gson();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        String action = request.getParameter("action");
        String userIdStr = request.getParameter("userId");
        
        if (userIdStr == null) {
            response.getWriter().write("{\"error\":\"User ID required\"}");
            return;
        }
        
        int userId = Integer.parseInt(userIdStr);
        
        try {
            if ("getPoints".equals(action)) {
                int points = loyaltyService.getUserPoints(userId);
                String tier = loyaltyService.getUserTier(points);
                double discount = loyaltyService.getDiscountPercentage(tier);
                
                Map<String, Object> result = new HashMap<>();
                result.put("success", true);
                result.put("points", points);
                result.put("tier", tier);
                result.put("discount", discount);
                
                response.getWriter().write(gson.toJson(result));
                
            } else if ("getTransactions".equals(action)) {
                List<LoyaltyTransaction> transactions = loyaltyService.getUserTransactions(userId);
                
                Map<String, Object> result = new HashMap<>();
                result.put("success", true);
                result.put("transactions", transactions);
                
                response.getWriter().write(gson.toJson(result));
            }
            
        } catch (Exception e) {
            response.getWriter().write("{\"error\":\"" + e.getMessage() + "\"}");
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        String action = request.getParameter("action");
        
        try {
            if ("redeemPoints".equals(action)) {
                int userId = Integer.parseInt(request.getParameter("userId"));
                int points = Integer.parseInt(request.getParameter("points"));
                String reason = request.getParameter("reason");
                
                boolean success = loyaltyService.redeemPoints(userId, points, reason);
                
                Map<String, Object> result = new HashMap<>();
                result.put("success", success);
                if (success) {
                    result.put("message", "Points redeemed successfully!");
                    result.put("remainingPoints", loyaltyService.getUserPoints(userId));
                } else {
                    result.put("message", "Insufficient points for redemption");
                }
                
                response.getWriter().write(gson.toJson(result));
                
            } else if ("addPoints".equals(action)) {
                int userId = Integer.parseInt(request.getParameter("userId"));
                int points = Integer.parseInt(request.getParameter("points"));
                String reason = request.getParameter("reason");
                
                loyaltyService.addPoints(userId, points, reason);
                
                Map<String, Object> result = new HashMap<>();
                result.put("success", true);
                result.put("message", "Points added successfully!");
                result.put("totalPoints", loyaltyService.getUserPoints(userId));
                
                response.getWriter().write(gson.toJson(result));
            }
            
        } catch (Exception e) {
            response.getWriter().write("{\"error\":\"" + e.getMessage() + "\"}");
        }
    }
    

}