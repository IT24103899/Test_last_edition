package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import notification.NotificationService;
import notification.Notification;
import com.google.gson.Gson;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class NotificationServlet extends HttpServlet {
    
    private NotificationService notificationService;
    private Gson gson;
    
    @Override
    public void init() throws ServletException {
        notificationService = new NotificationService();
        gson = new Gson();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        String action = request.getParameter("action");
        
        try {
            if ("getUserNotifications".equals(action)) {
                int userId = Integer.parseInt(request.getParameter("userId"));
                List<Notification> notifications = notificationService.getUserNotifications(userId);
                
                Map<String, Object> result = new HashMap<>();
                result.put("success", true);
                result.put("notifications", notifications);
                
                response.getWriter().write(gson.toJson(result));
                
            } else if ("processPending".equals(action)) {
                notificationService.processPendingNotifications();
                
                Map<String, Object> result = new HashMap<>();
                result.put("success", true);
                result.put("message", "Pending notifications processed");
                
                response.getWriter().write(gson.toJson(result));
            }
            
        } catch (Exception e) {
            response.getWriter().write("{\"error\":\"" + e.getMessage() + "\"}");
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        String action = request.getParameter("action");
        Map<String, Object> result = new HashMap<>();
        
        try {
            if ("sendReminder".equals(action)) {
                String bookingId = request.getParameter("bookingId");
                String username = request.getParameter("username");
                String route = request.getParameter("route");
                String travelDate = request.getParameter("travelDate");
                
                // Create reminder message
                String message = String.format("Dear %s, reminder for your upcoming trip on %s for route %s. Booking ID: #%s", 
                                              username, travelDate, route, bookingId);
                
                // For now, we'll just simulate sending the reminder
                // In a real application, you'd send an email or SMS here
                System.out.println("📨 REMINDER SENT: " + message);
                
                result.put("success", true);
                result.put("message", "Reminder sent successfully to " + username);
                
            } else if ("scheduleReminder".equals(action)) {
                int bookingIdInt = Integer.parseInt(request.getParameter("bookingId"));
                int userId = Integer.parseInt(request.getParameter("userId"));
                String message = request.getParameter("message");
                String reminderTimeStr = request.getParameter("reminderTime");
                
                LocalDateTime reminderTime = LocalDateTime.parse(reminderTimeStr);
                notificationService.scheduleBookingReminder(bookingIdInt, userId, message, reminderTime);
                
                result.put("success", true);
                result.put("message", "Booking reminder scheduled successfully!");
                
            } else if ("sendImmediate".equals(action)) {
                int userId = Integer.parseInt(request.getParameter("userId"));
                String message = request.getParameter("message");
                String type = request.getParameter("type");
                
                notificationService.sendImmediateNotification(userId, message, type);
                
                result.put("success", true);
                result.put("message", "Notification sent successfully!");
            } else {
                result.put("success", false);
                result.put("message", "Unknown action: " + action);
            }
            
            response.getWriter().write(gson.toJson(result));
            
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "Error: " + e.getMessage());
            response.getWriter().write(gson.toJson(result));
        }
    }
}