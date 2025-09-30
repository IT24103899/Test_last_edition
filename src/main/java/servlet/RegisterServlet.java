package servlet;

import dao.UserDAO;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import org.mindrot.jbcrypt.BCrypt;

public class RegisterServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        System.out.println("🚀 RegisterServlet doPost called!");
        
        String email = request.getParameter("email");
        String fullName = request.getParameter("fullName");
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String role = request.getParameter("role");
        
        System.out.println("📝 Form data - Email: " + email + ", Username: " + username + ", Role: " + role);
        
        // Basic validation
        if (email == null || email.trim().isEmpty() ||
            fullName == null || fullName.trim().isEmpty() ||
            username == null || username.trim().isEmpty() ||
            password == null || password.trim().isEmpty() ||
            role == null || role.trim().isEmpty()) {
            
            System.out.println("❌ Registration failed: Missing required fields");
            request.setAttribute("errorMessage", "All fields are required");
            request.getRequestDispatcher("/jsp/register-modern.jsp").forward(request, response);
            return;
        }
        
        // Password confirmation check
        if (!password.equals(confirmPassword)) {
            System.out.println("❌ Registration failed: Passwords do not match");
            request.setAttribute("errorMessage", "Passwords do not match");
            request.getRequestDispatcher("/jsp/register-modern.jsp").forward(request, response);
            return;
        }
        
        // Password strength check
        if (password.length() < 6) {
            System.out.println("❌ Registration failed: Password too weak");
            request.setAttribute("errorMessage", "Password must be at least 6 characters long");
            request.getRequestDispatcher("/jsp/register-modern.jsp").forward(request, response);
            return;
        }
        
        try {
            UserDAO userDAO = new UserDAO();
            
            // Check if username already exists
            User existingUser = userDAO.getUserByUsername(username.trim());
            if (existingUser != null) {
                System.out.println("❌ Registration failed: Username already exists - " + username);
                request.setAttribute("errorMessage", "Username already exists. Please choose a different username.");
                request.getRequestDispatcher("/jsp/register-modern.jsp").forward(request, response);
                return;
            }
            
            // Hash password using BCrypt
            String hashedPassword = BCrypt.hashpw(password.trim(), BCrypt.gensalt());
            
            // Create new user
            User newUser = new User();
            newUser.setUsername(username.trim());
            newUser.setPassword(hashedPassword);
            newUser.setFullName(fullName.trim());
            newUser.setEmail(email.trim());
            newUser.setRole(role.trim());
            
            // Save user to database
            userDAO.addUser(newUser);
            
            System.out.println("✅ Registration successful: " + username + " (Role: " + role + ")");
            
            // Redirect to login page with success message
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp?success=Registration successful! Please login with your credentials.");
            
        } catch (Exception e) {
            System.err.println("❌ Registration error: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("errorMessage", "An error occurred during registration. Please try again.");
            request.getRequestDispatcher("/jsp/register-modern.jsp").forward(request, response);
        }
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        System.out.println("🚀 RegisterServlet doGet called!");
        // Redirect GET requests to the registration form
        request.getRequestDispatcher("/jsp/register-modern.jsp").forward(request, response);
    }
}