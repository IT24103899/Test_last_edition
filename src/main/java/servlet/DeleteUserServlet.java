package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import dao.UserDAO;
import com.google.gson.Gson;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.Map;


public class DeleteUserServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        // Check if user is admin
        HttpSession session = request.getSession();
        String userRole = (String) session.getAttribute("userRole");
        String currentUserId = (String) session.getAttribute("loggedInUser");
        
        Map<String, Object> result = new HashMap<>();
        
        if (!"admin".equals(userRole)) {
            result.put("success", false);
            result.put("message", "Unauthorized access. Admin privileges required.");
            out.print(new Gson().toJson(result));
            return;
        }
        
        try {
            // Get user ID to delete
            String userIdStr = request.getParameter("userId");
            
            if (userIdStr == null || userIdStr.trim().isEmpty()) {
                result.put("success", false);
                result.put("message", "User ID is required");
                out.print(new Gson().toJson(result));
                return;
            }
            
            int userId = Integer.parseInt(userIdStr);
            
            // Prevent admin from deleting themselves
            UserDAO userDAO = new UserDAO();
            String usernameToDelete = userDAO.getUserById(userId).getUsername();
            
            if (currentUserId != null && currentUserId.equals(usernameToDelete)) {
                result.put("success", false);
                result.put("message", "Cannot delete your own account while logged in");
                out.print(new Gson().toJson(result));
                return;
            }
            
            // Delete user from database
            boolean success = userDAO.deleteUser(userId);
            
            if (success) {
                result.put("success", true);
                result.put("message", "User account terminated successfully");
            } else {
                result.put("success", false);
                result.put("message", "Failed to delete user. User may not exist or has associated data.");
            }
            
        } catch (NumberFormatException e) {
            result.put("success", false);
            result.put("message", "Invalid user ID format");
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "System error: " + e.getMessage());
        }
        
        out.print(new Gson().toJson(result));
        out.flush();
    }
}