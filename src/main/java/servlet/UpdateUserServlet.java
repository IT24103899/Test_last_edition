package servlet;

import dao.UserDAO;
import model.User;
import Util.SecurityUtils;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.mindrot.jbcrypt.BCrypt;
import java.io.IOException;

public class UpdateUserServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        System.out.println("📬 UpdateUserServlet received POST request");
        
        response.setContentType("application/json");
        
        // Validate CSRF token FIRST
        String submittedToken = null;
        String contentType = request.getContentType();
        
        if (contentType != null && contentType.contains("application/json")) {
            StringBuilder sb = new StringBuilder();
            String line;
            while ((line = request.getReader().readLine()) != null) {
                sb.append(line);
            }
            
            String jsonString = sb.toString();
            submittedToken = extractJsonValue(jsonString, "csrfToken");
        } else {
            submittedToken = request.getParameter("csrfToken");
        }
        
        String sessionToken = (String) request.getSession().getAttribute("CSRF_TOKEN");
        
        if (!SecurityUtils.validateCSRFToken(submittedToken, sessionToken)) {
            System.err.println("❌ CSRF validation failed");
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            response.getWriter().write("{\"success\": false, \"error\": \"Invalid CSRF token\"}");
            return;
        }
        
        // Regenerate token for next request
        String newToken = SecurityUtils.generateCSRFToken();
        request.getSession().setAttribute("CSRF_TOKEN", newToken);
        
        try {
            String fullName, email, username, password, role, userId;
            String jsonString = null;
            
            if (contentType != null && contentType.contains("application/json")) {
                // Re-read JSON since we already consumed it for CSRF validation
                StringBuilder sb = new StringBuilder();
                String line;
                while ((line = request.getReader().readLine()) != null) {
                    sb.append(line);
                }
                
                jsonString = sb.toString();
                System.out.println("📝 Raw JSON: " + jsonString);
                
                userId = extractJsonValue(jsonString, "id");
                System.out.println("🏷️ Received ID parameter: " + userId);
                
                fullName = extractJsonValue(jsonString, "fullName");
                email = extractJsonValue(jsonString, "email");
                username = extractJsonValue(jsonString, "username");
                password = extractJsonValue(jsonString, "password");
                role = extractJsonValue(jsonString, "role");
                
            } else {
                userId = request.getParameter("id");
                System.out.println("🏷️ Received ID parameter: " + userId);
                
                fullName = request.getParameter("fullName");
                email = request.getParameter("email");
                username = request.getParameter("username");
                password = request.getParameter("password");
                role = request.getParameter("role");
            }
            
            // Critical validation - must have ID for updates
            if (userId == null || userId.trim().isEmpty()) {
                System.err.println("❌ Update failed: User ID is required for updates");
                response.getWriter().write("{\"success\": false, \"error\": \"User ID is required for updates\"}");
                return;
            }
            
            int userIdInt;
            try {
                userIdInt = Integer.parseInt(userId);
            } catch (NumberFormatException e) {
                System.err.println("❌ Update failed: Invalid user ID format: " + userId);
                response.getWriter().write("{\"success\": false, \"error\": \"Invalid user ID format\"}");
                return;
            }
            
            if (username == null || username.trim().isEmpty()) {
                System.err.println("❌ Update failed: Username is required");
                response.getWriter().write("{\"success\": false, \"error\": \"Username is required\"}");
                return;
            }
            
            // Get existing user
            UserDAO userDAO = new UserDAO();
            User user = userDAO.getUserById(userIdInt);
            if (user == null) {
                System.err.println("❌ Update failed: User not found with ID " + userId);
                response.getWriter().write("{\"success\": false, \"error\": \"User not found\"}");
                return;
            }
            
            // Get current session user
            HttpSession session = request.getSession(false);
            User sessionUser = (User) session.getAttribute("user");
            
            if (sessionUser == null) {
                System.err.println("❌ Update failed: No user logged in");
                response.getWriter().write("{\"success\": false, \"error\": \"Not authenticated\"}");
                return;
            }
            
            // Role-based access control
            if (!"admin".equals(sessionUser.getRole()) && sessionUser.getId() != userIdInt) {
                System.err.println("❌ Update failed: Permission denied - user " + 
                                  sessionUser.getId() + " cannot edit user " + userIdInt);
                response.getWriter().write("{\"success\": false, \"error\": \"Permission denied\"}");
                return;
            }
            
            // Only admins can change roles
            if (!"admin".equals(sessionUser.getRole()) && 
                !user.getRole().equals(role) && 
                role != null && !role.trim().isEmpty()) {
                System.err.println("❌ Update failed: Non-admin cannot change user role");
                response.getWriter().write("{\"success\": false, \"error\": \"Only admins can change roles\"}");
                return;
            }
            
            // Password validation for self-updates
            if (sessionUser.getId() == userIdInt) {
                String currentPassword = jsonString != null ? extractJsonValue(jsonString, "currentPassword") : request.getParameter("currentPassword");
                
                if (currentPassword == null || currentPassword.isEmpty()) {
                    System.err.println("❌ Update failed: Current password required for self-updates");
                    response.getWriter().write("{\"success\": false, \"error\": \"Current password is required\"}");
                    return;
                }
                
                // Verify current password
                if (!BCrypt.checkpw(currentPassword, user.getPassword())) {
                    System.err.println("❌ Update failed: Incorrect current password");
                    response.getWriter().write("{\"success\": false, \"error\": \"Incorrect current password\"}");
                    return;
                }
            }
            
            // Update fields
            user.setFullName(fullName != null && !fullName.trim().isEmpty() ? fullName.trim() : null);
            user.setEmail(email != null && !email.trim().isEmpty() ? email.trim() : null);
            user.setUsername(username.trim());
            
            // Only allow password change if provided
            if (password != null && !password.trim().isEmpty()) {
                String hashedPassword = BCrypt.hashpw(password.trim(), BCrypt.gensalt());
                user.setPassword(hashedPassword);
            }
            
            // Only admins can change roles
            if ("admin".equals(sessionUser.getRole()) && 
                role != null && !role.trim().isEmpty()) {
                user.setRole(role.trim());
            }
            
            // Save to database
            userDAO.updateUser(user);
            
            System.out.println("✅ User updated successfully: ID=" + userId + ", Username=" + username);
            response.getWriter().write("{\"success\": true}");
            
        } catch (Exception e) {
            System.err.println("❌ Update Error: " + e.getMessage());
            e.printStackTrace();
            response.getWriter().write("{\"success\": false, \"error\": \"" + e.getMessage() + "\"}");
        }
    }
    
    private String extractJsonValue(String json, String key) {
        try {
            String searchKey = "\"" + key + "\"";
            int keyIndex = json.indexOf(searchKey);
            if (keyIndex == -1) return null;
            
            int colonIndex = json.indexOf(":", keyIndex);
            if (colonIndex == -1) return null;
            
            // Skip whitespace after colon
            int valueStart = colonIndex + 1;
            while (valueStart < json.length() && 
                   (json.charAt(valueStart) == ' ' || json.charAt(valueStart) == '\t')) {
                valueStart++;
            }
            
            // Handle different value types
            char firstChar = json.charAt(valueStart);
            
            // String value (in quotes)
            if (firstChar == '"') {
                int startQuote = valueStart;
                int endQuote = json.indexOf('"', startQuote + 1);
                if (endQuote == -1) return null;
                return json.substring(startQuote + 1, endQuote);
            }
            // Numeric value
            else if (Character.isDigit(firstChar) || firstChar == '-') {
                int valueEnd = valueStart;
                while (valueEnd < json.length() && 
                      (Character.isDigit(json.charAt(valueEnd)) || 
                       json.charAt(valueEnd) == '.')) {
                    valueEnd++;
                }
                return json.substring(valueStart, valueEnd);
            }
            // Boolean value
            else if (firstChar == 't' || firstChar == 'f') {
                if (json.startsWith("true", valueStart)) {
                    return "true";
                } else if (json.startsWith("false", valueStart)) {
                    return "false";
                }
            }
            
            return null;
        } catch (Exception e) {
            System.err.println("❌ Error extracting JSON value for " + key + ": " + e.getMessage());
            return null;
        }
    }
    
    private int getCurrentUserId(HttpServletRequest request) {
        return 1; // Placeholder - implement your actual logic
    }
    
    private boolean isAdminUser(HttpServletRequest request) {
        return false; // Placeholder - implement your actual logic
    }
}