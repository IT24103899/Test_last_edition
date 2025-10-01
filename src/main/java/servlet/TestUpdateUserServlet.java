package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import dao.UserDAO;
import model.User;
import java.io.IOException;
import java.io.PrintWriter;

@WebServlet("/test-update-user")
public class TestUpdateUserServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        out.println("<html><body>");
        out.println("<h2>Testing User Update Functionality</h2>");
        
        try {
            UserDAO userDAO = new UserDAO();
            
            // Get first user for testing
            User testUser = userDAO.getUserById(1);
            if (testUser != null) {
                out.println("<p>Original user: " + testUser.getUsername() + " - " + testUser.getFullName() + "</p>");
                
                // Update the user
                testUser.setFullName("Updated Test Name");
                testUser.setEmail("updated@test.com");
                
                boolean success = userDAO.updateUser(testUser);
                out.println("<p>Update result: " + success + "</p>");
                
                if (success) {
                    // Verify the update
                    User updatedUser = userDAO.getUserById(1);
                    out.println("<p>Updated user: " + updatedUser.getUsername() + " - " + updatedUser.getFullName() + "</p>");
                }
            } else {
                out.println("<p>No user found with ID 1</p>");
            }
            
        } catch (Exception e) {
            out.println("<p>Error: " + e.getMessage() + "</p>");
            e.printStackTrace();
        }
        
        out.println("</body></html>");
    }
}