package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import dao.UserDAO;
import model.User;
import org.mindrot.jbcrypt.BCrypt;
import com.google.gson.Gson;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.Map;

public class AddUserServlet extends HttpServlet {
    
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
            String username = request.getParameter("username");
            String fullName = request.getParameter("fullName");
            String email = request.getParameter("email");
            String password = request.getParameter("password");
            String role = request.getParameter("role");
            
            // Validate parameters
            if (username == null || fullName == null || email == null || 
                password == null || role == null) {
                result.put("success", false);
                result.put("message", "All fields are required");
                out.print(new Gson().toJson(result));
                return;
            }
            
            // Validate role
            if (!role.equals("admin") && !role.equals("passenger") && !role.equals("staff")) {
                result.put("success", false);
                result.put("message", "Invalid role specified");
                out.print(new Gson().toJson(result));
                return;
            }
            
            UserDAO userDAO = new UserDAO();
            
            // Check if username already exists
            if (userDAO.usernameExists(username.trim())) {
                result.put("success", false);
                result.put("message", "Username already exists. Please choose a different username.");
                out.print(new Gson().toJson(result));
                return;
            }
            
            // Create user object
            User user = new User();
            user.setUsername(username.trim());
            user.setFullName(fullName.trim());
            user.setEmail(email.trim());
            user.setPassword(BCrypt.hashpw(password, BCrypt.gensalt()));
            user.setRole(role);
            
            // Add user to database
            userDAO.addUser(user);
            
            result.put("success", true);
            result.put("message", "User deployed successfully");
            
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "System error: " + e.getMessage());
        }
        
        out.print(new Gson().toJson(result));
        out.flush();
    }
}