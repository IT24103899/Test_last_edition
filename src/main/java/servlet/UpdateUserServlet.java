package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import dao.UserDAO;
import model.User;
import com.google.gson.Gson;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.Map;


public class UpdateUserServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.setContentType("text/html");
        response.getWriter().println("<h2>UpdateUserServlet is accessible</h2><p>Use POST method to update users.</p>");
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        // Check if user is admin
        HttpSession session = request.getSession();
        String userRole = (String) session.getAttribute("userRole");
        
        Map<String, Object> result = new HashMap<>();
        
        if (!"admin".equals(userRole)) {
            result.put("success", false);
            result.put("message", "Unauthorized access. Admin privileges required.");
            out.print(new Gson().toJson(result));
            return;
        }
        
        try {
            // Get parameters
            String userIdStr = request.getParameter("userId");
            String username = request.getParameter("username");
            String fullName = request.getParameter("fullName");
            String email = request.getParameter("email");
            String role = request.getParameter("role");
            
            // Debug logging
            System.out.println("🔍 UpdateUserServlet - Received parameters:");
            System.out.println("   userId: " + userIdStr);
            System.out.println("   username: " + username);
            System.out.println("   fullName: " + fullName);
            System.out.println("   email: " + email);
            System.out.println("   role: " + role);
            
            // Validate parameters
            if (userIdStr == null || username == null || fullName == null || 
                email == null || role == null) {
                System.out.println("❌ Missing required parameters");
                result.put("success", false);
                result.put("message", "Missing required parameters");
                out.print(new Gson().toJson(result));
                return;
            }
            
            int userId = Integer.parseInt(userIdStr);
            
            // Validate role
            if (!role.equals("admin") && !role.equals("passenger") && !role.equals("staff")) {
                result.put("success", false);
                result.put("message", "Invalid role specified");
                out.print(new Gson().toJson(result));
                return;
            }
            
            // Create user object
            User user = new User();
            user.setId(userId);
            user.setUsername(username.trim());
            user.setFullName(fullName.trim());
            user.setEmail(email.trim());
            user.setRole(role);
            
            // Update user in database
            System.out.println("📝 Attempting to update user with ID: " + userId);
            UserDAO userDAO = new UserDAO();
            boolean success = userDAO.updateUser(user);
            
            System.out.println("📊 Update result: " + success);
            
            if (success) {
                result.put("success", true);
                result.put("message", "User updated successfully");
                System.out.println("✅ User update successful");
            } else {
                result.put("success", false);
                result.put("message", "Failed to update user. Please try again.");
                System.out.println("❌ User update failed");
            }
            
        } catch (NumberFormatException e) {
            System.err.println("❌ NumberFormatException: " + e.getMessage());
            result.put("success", false);
            result.put("message", "Invalid user ID format");
        } catch (Exception e) {
            System.err.println("❌ Exception in UpdateUserServlet: " + e.getMessage());
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "System error: " + e.getMessage());
        }
        
        out.print(new Gson().toJson(result));
        out.flush();
    }
}