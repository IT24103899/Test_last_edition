package servlet;

import dao.UserDAO;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

public class DatabaseTestServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        try {
            UserDAO userDAO = new UserDAO();
            
            // Add sample users if none exist
            if (userDAO.getAllUsers().isEmpty()) {
                User admin = new User();
                admin.setUsername("admin");
                admin.setPassword("admin123");
                admin.setFullName("System Administrator");
                admin.setEmail("admin@test.com");
                admin.setRole("admin");
                userDAO.addUser(admin);
                
                User staff = new User();
                staff.setUsername("staff1");
                staff.setPassword("staff123");
                staff.setFullName("John Staff");
                staff.setEmail("staff@test.com");
                staff.setRole("staff");
                userDAO.addUser(staff);
                
                User passenger = new User();
                passenger.setUsername("user1");
                passenger.setPassword("user123");
                passenger.setFullName("Jane Passenger");
                passenger.setEmail("user@test.com");
                passenger.setRole("passenger");
                userDAO.addUser(passenger);
                
                out.println("<h2>Sample users added successfully!</h2>");
            } else {
                out.println("<h2>Users already exist in database</h2>");
            }
            
            out.println("<p><a href='/Test/User'>Go to User Management</a></p>");
            
        } catch (Exception e) {
            out.println("<h2>Error: " + e.getMessage() + "</h2>");
            e.printStackTrace();
        }
    }
}