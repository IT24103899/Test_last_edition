package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import com.google.gson.Gson;
import dao.ChatDAO;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

public class ChatServlet extends HttpServlet {
    
    private ChatDAO chatDAO = new ChatDAO();
    private Gson gson = new Gson();
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        String username = (String) request.getSession().getAttribute("loggedInUser");
        String role = (String) request.getSession().getAttribute("userRole");
        
        response.setContentType("application/json");
        
        if ("send".equals(action)) {
            String message = request.getParameter("message");
            String recipient = request.getParameter("recipient");
            
            System.out.println("\n=== CHAT SERVLET DEBUG ===");
            System.out.println("Action: " + action);
            System.out.println("Username: " + username);
            System.out.println("Role: " + role);
            System.out.println("Message: " + message);
            System.out.println("Recipient: " + recipient);
            
            boolean success = chatDAO.saveMessage(username, recipient, message, role);
            System.out.println("Save result: " + success);
            
            if (success) {
                response.getWriter().write("{\"success\": true, \"message\": \"Message sent\"}");
            } else {
                response.getWriter().write("{\"success\": false, \"message\": \"Failed to send message\"}");
            }
            
        } else if ("get".equals(action)) {
            String otherUser = request.getParameter("otherUser");
            
            List<ChatDAO.ChatMessage> messages = chatDAO.getConversation(username, otherUser);
            response.getWriter().write(gson.toJson(messages));
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String username = (String) request.getSession().getAttribute("loggedInUser");
        String role = (String) request.getSession().getAttribute("userRole");
        
        response.setContentType("application/json");
        
        if ("admin".equals(role) || "staff".equals(role)) {
            // Return all customers who have sent messages
            List<String> customers = chatDAO.getAllCustomers();
            response.getWriter().write(gson.toJson(customers));
        } else {
            // Return user's chat with admin
            List<ChatDAO.ChatMessage> messages = chatDAO.getConversation(username, "admin");
            response.getWriter().write(gson.toJson(messages));
        }
    }
    

}