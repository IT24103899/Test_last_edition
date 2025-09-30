package servlet;

import dao.UserDAO;
import model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

public class UserDataServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        try {
            UserDAO userDAO = new UserDAO();
            List<User> users = userDAO.getAllUsers();
            int[] counts = userDAO.getUserRoleCounts();
            
            StringBuilder json = new StringBuilder();
            json.append("{");
            json.append("\"users\": [");
            
            for (int i = 0; i < users.size(); i++) {
                User user = users.get(i);
                String fullName = (user.getFullName() != null && !user.getFullName().trim().isEmpty()) ? user.getFullName() : "N/A";
                String email = (user.getEmail() != null && !user.getEmail().trim().isEmpty()) ? user.getEmail() : "N/A";
                String role = (user.getRole() != null && !user.getRole().trim().isEmpty()) ? user.getRole() : "passenger";
                String username = (user.getUsername() != null && !user.getUsername().trim().isEmpty()) ? user.getUsername() : "N/A";
                
                String createdAt = (user.getCreatedAt() != null) ? user.getCreatedAt().toString() : "N/A";
                
                json.append("{");
                json.append("\"id\": ").append(user.getId()).append(",");
                json.append("\"fullName\": \"").append(fullName).append("\",");
                json.append("\"email\": \"").append(email).append("\",");
                json.append("\"role\": \"").append(role).append("\",");
                json.append("\"username\": \"").append(username).append("\",");
                json.append("\"createdAt\": \"").append(createdAt).append("\"");
                json.append("}");
                if (i < users.size() - 1) json.append(",");
            }
            
            json.append("],");
            json.append("\"counts\": {");
            json.append("\"total\": ").append(counts[0]).append(",");
            json.append("\"admin\": ").append(counts[1]).append(",");
            json.append("\"staff\": ").append(counts[2]).append(",");
            json.append("\"passenger\": ").append(counts[3]);
            json.append("}}");
            
            System.out.println("✅ SUCCESS: Fetched " + users.size() + " users");
            out.print(json.toString());
            
        } catch (Exception e) {
            System.err.println("❌ ERROR in UserDataServlet: " + e.getMessage());
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.print("{\"error\": \"Failed to load users\", \"users\": [], \"counts\": {\"total\": 0, \"admin\": 0, \"staff\": 0, \"passenger\": 0}}");
        }
    }
}