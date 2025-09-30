package servlet;

import dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

public class DeleteUserServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json");
        response.getWriter().write("{\"error\": \"Use POST method to delete users\"}");
    }
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        
        System.out.println("📬 DeleteUserServlet received POST request");
        String userIdParam = request.getParameter("id");
        System.out.println("🏷️ Received ID parameter: " + userIdParam);
        
        try {
            if (userIdParam == null || userIdParam.trim().isEmpty()) {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write("{\"error\": \"User ID is required\", \"success\": false}");
                return;
            }
            
            int userId = Integer.parseInt(userIdParam.trim());
            System.out.println("🗑️ Attempting to delete user ID: " + userId);
            
            UserDAO userDAO = new UserDAO();
            userDAO.deleteUser(userId);
            
            System.out.println("✅ SUCCESS: Deleted user ID " + userId);
            response.getWriter().write("{\"success\": true}");
            
        } catch (NumberFormatException e) {
            System.err.println("❌ Invalid user ID format: " + userIdParam);
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"error\": \"Invalid user ID format\", \"success\": false}");
        } catch (Exception e) {
            System.err.println("❌ ERROR in DeleteUserServlet: " + e.getMessage());
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"error\": \"Failed to delete user: " + e.getMessage() + "\", \"success\": false}");
        }
    }
}