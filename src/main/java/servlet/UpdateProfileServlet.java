package servlet;

import dao.UserDAO;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

public class UpdateProfileServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("loggedInUser");
        
        if (username == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }
        
        try {
            String fullName = request.getParameter("fullName");
            String email = request.getParameter("email");
            String phone = request.getParameter("phone");
            String address = request.getParameter("address");
            String dateOfBirth = request.getParameter("dateOfBirth");
            String emergencyContact = request.getParameter("emergencyContact");
            String currentPassword = request.getParameter("currentPassword");
            String newPassword = request.getParameter("newPassword");
            
            UserDAO userDAO = new UserDAO();
            
            // Update basic profile info
            boolean profileSuccess = userDAO.updateUserProfile(username, fullName, email, phone, address, dateOfBirth, emergencyContact);
            boolean passwordSuccess = true;
            
            // Update password if provided
            if (newPassword != null && !newPassword.trim().isEmpty()) {
                if (currentPassword != null && !currentPassword.trim().isEmpty()) {
                    passwordSuccess = userDAO.updatePassword(username, currentPassword, newPassword);
                    if (!passwordSuccess) {
                        session.setAttribute("errorMessage", "Current password is incorrect!");
                        response.sendRedirect(request.getContextPath() + "/jsp/my_profile.jsp");
                        return;
                    }
                } else {
                    session.setAttribute("errorMessage", "Please enter current password to change password!");
                    response.sendRedirect(request.getContextPath() + "/jsp/my_profile.jsp");
                    return;
                }
            }
            
            if (profileSuccess && passwordSuccess) {
                session.setAttribute("successMessage", "Profile updated successfully!");
            } else {
                session.setAttribute("errorMessage", "Failed to update profile. Please try again.");
            }
            
            response.sendRedirect(request.getContextPath() + "/jsp/my_profile.jsp");
            
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("errorMessage", "An error occurred: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/jsp/my_profile.jsp");
        }
    }
}