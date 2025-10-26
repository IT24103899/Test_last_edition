package servlet;

import dao.UserDAO;
import model.User;
import Util.ActivityLogger;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import org.mindrot.jbcrypt.BCrypt;

public class LoginServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        
        System.out.println("Login attempt - Username: " + username);
        
        // Basic validation
        if (username == null || username.trim().isEmpty() || 
            password == null || password.trim().isEmpty()) {
            
            System.out.println("❌ Login failed: Missing credentials");
            request.setAttribute("errorMessage", "Username and password are required");
            request.getRequestDispatcher("/jsp/login.jsp").forward(request, response);
            return;
        }
        
        try {
            UserDAO userDAO = new UserDAO();
            User user = userDAO.getUserByUsername(username.trim());
            
            if (user == null) {
                System.out.println("❌ Login failed: User not found - " + username);
                ActivityLogger.logLogin(request, username, false);
                request.setAttribute("errorMessage", "Invalid username or password");
                request.getRequestDispatcher("/jsp/login.jsp").forward(request, response);
                return;
            }
            
            // Verify password using BCrypt or plain text fallback
            boolean passwordValid = false;
            try {
                // Try BCrypt first (for hashed passwords)
                passwordValid = BCrypt.checkpw(password.trim(), user.getPassword());
            } catch (IllegalArgumentException e) {
                // Fallback to plain text comparison (for non-hashed passwords)
                passwordValid = password.trim().equals(user.getPassword());
                System.out.println("⚠️ Using plain text password comparison for user: " + username);
            }
            
            if (!passwordValid) {
                System.out.println("❌ Login failed: Incorrect password for user - " + username);
                ActivityLogger.logLogin(request, username, false);
                request.setAttribute("errorMessage", "Invalid username or password");
                request.getRequestDispatcher("/jsp/login.jsp").forward(request, response);
                return;
            }
            
            // Login successful - create session
            HttpSession session = request.getSession();
            session.setAttribute("loggedInUser", user.getUsername());
            session.setAttribute("userId", user.getId());
            session.setAttribute("userRole", user.getRole());
            session.setAttribute("userFullName", user.getFullName());
            session.setAttribute("user", user);
            
            System.out.println("✅ Login successful: " + username + " (Role: " + user.getRole() + ")");
            ActivityLogger.logLogin(request, username, true);
            
            // Redirect based on role
            String redirectUrl;
            if ("admin".equals(user.getRole())) {
                redirectUrl = request.getContextPath() + "/jsp/admin-dashboard.jsp";
            } else if ("staff".equals(user.getRole())) {
                redirectUrl = request.getContextPath() + "/jsp/staff-dashboard.jsp";
            } else {
                redirectUrl = request.getContextPath() + "/jsp/passenger-dashboard.jsp";
            }
            
            System.out.println("Redirecting to: " + redirectUrl);
            response.sendRedirect(redirectUrl);
            
        } catch (Exception e) {
            System.err.println("❌ Login error: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("errorMessage", "An error occurred during login. Please try again.");
            request.getRequestDispatcher("/jsp/login.jsp").forward(request, response);
        }
    }
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // If user is already logged in, redirect to appropriate dashboard
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("loggedInUser") != null) {
            String userRole = (String) session.getAttribute("userRole");
            String redirectUrl;
            
            if ("admin".equals(userRole)) {
                redirectUrl = request.getContextPath() + "/jsp/admin-dashboard.jsp";
            } else if ("staff".equals(userRole)) {
                redirectUrl = request.getContextPath() + "/jsp/staff-dashboard.jsp";
            } else {
                redirectUrl = request.getContextPath() + "/jsp/passenger-dashboard.jsp";
            }
            
            response.sendRedirect(redirectUrl);
        } else {
            // Show login page
            request.getRequestDispatcher("/jsp/login.jsp").forward(request, response);
        }
    }
}