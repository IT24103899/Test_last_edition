package servlet;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import dao.BookingDAO;
import model.Booking;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.*;

@WebServlet(name = "MessageCenterServlet", urlPatterns = {"/message-center", "/get-messages"})
public class MessageCenterServlet extends HttpServlet {
    private BookingDAO bookingDAO = new BookingDAO();
    private Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("loggedInUser");
        String action = request.getParameter("action");
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        if (username == null) {
            JsonObject error = new JsonObject();
            error.addProperty("success", false);
            error.addProperty("message", "User not logged in");
            out.print(gson.toJson(error));
            return;
        }
        
        try {
            // Default to getMessages if no action specified
            if (action == null) {
                action = "getMessages";
            }
            
            switch (action) {
                case "getMessages":
                    getMessages(username, out);
                    break;
                case "markRead":
                    markMessageRead(request, out);
                    break;
                case "getStats":
                    getMessageStats(username, out);
                    break;
                default:
                    getMessages(username, out); // Default fallback
            }
        } catch (Exception e) {
            JsonObject error = new JsonObject();
            error.addProperty("success", false);
            error.addProperty("message", "Error processing request: " + e.getMessage());
            out.print(gson.toJson(error));
        }
    }
    
    private void getMessages(String username, PrintWriter out) {
        try {
            List<Booking> userBookings = bookingDAO.getBookingsByUsername(username);
            List<Map<String, Object>> messages = new ArrayList<>();
            
            // Convert bookings to messages
            for (Booking booking : userBookings) {
                Map<String, Object> message = new HashMap<>();
                message.put("id", "booking_" + booking.getBookingId());
                message.put("type", "booking");
                message.put("title", "Booking " + booking.getStatus());
                message.put("preview", booking.getRoute() + " - " + booking.getPassengers() + 
                           " passenger(s) - LKR " + String.format("%.2f", booking.getTotalFare()));
                message.put("time", booking.getTravelDate().toString());
                message.put("timestamp", booking.getTravelDate().getTime());
                message.put("unread", "CONFIRMED".equals(booking.getStatus()));
                message.put("data", booking);
                messages.add(message);
            }
            
            // Add sample system messages for realistic experience
            addSampleSystemMessages(messages);
            
            // Sort by timestamp (most recent first)
            messages.sort((a, b) -> {
                Long timeA = (Long) a.get("timestamp");
                Long timeB = (Long) b.get("timestamp");
                return timeB.compareTo(timeA);
            });
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("messages", gson.toJsonTree(messages));
            out.print(gson.toJson(response));
            
        } catch (Exception e) {
            JsonObject error = new JsonObject();
            error.addProperty("success", false);
            error.addProperty("message", "Error fetching messages: " + e.getMessage());
            out.print(gson.toJson(error));
        }
    }
    
    private void addSampleSystemMessages(List<Map<String, Object>> messages) {
        long now = System.currentTimeMillis();
        
        // Reminder message
        Map<String, Object> reminder = new HashMap<>();
        reminder.put("id", "reminder_1");
        reminder.put("type", "reminder");
        reminder.put("title", "Upcoming Journey Reminder");
        reminder.put("preview", "Your bus departs in 2 hours from Colombo to Kandy. Please arrive at the station 30 minutes early.");
        reminder.put("time", new Date(now - 2 * 60 * 60 * 1000).toString());
        reminder.put("timestamp", now - 2 * 60 * 60 * 1000);
        reminder.put("unread", true);
        messages.add(reminder);
        
        // Promotion message
        Map<String, Object> promotion = new HashMap<>();
        promotion.put("id", "promotion_1");
        promotion.put("type", "promotion");
        promotion.put("title", "Special Weekend Discount!");
        promotion.put("preview", "Get 20% off on all weekend bookings. Use code WEEKEND20. Valid until Sunday midnight.");
        promotion.put("time", new Date(now - 24 * 60 * 60 * 1000).toString());
        promotion.put("timestamp", now - 24 * 60 * 60 * 1000);
        promotion.put("unread", false);
        messages.add(promotion);
        
        // System message
        Map<String, Object> system = new HashMap<>();
        system.put("id", "system_1");
        system.put("type", "system");
        system.put("title", "System Maintenance Notice");
        system.put("preview", "Our booking system will undergo maintenance on Sunday 2:00 AM - 4:00 AM. Online bookings will be temporarily unavailable.");
        system.put("time", new Date(now - 3 * 24 * 60 * 60 * 1000).toString());
        system.put("timestamp", now - 3 * 24 * 60 * 60 * 1000);
        system.put("unread", false);
        messages.add(system);
        
        // Welcome message
        Map<String, Object> welcome = new HashMap<>();
        welcome.put("id", "booking_welcome");
        welcome.put("type", "booking");
        welcome.put("title", "Welcome to Bus Booking System!");
        welcome.put("preview", "Thank you for joining us! Your account has been successfully created. Start booking your journeys today.");
        welcome.put("time", new Date(now - 7 * 24 * 60 * 60 * 1000).toString());
        welcome.put("timestamp", now - 7 * 24 * 60 * 60 * 1000);
        welcome.put("unread", false);
        messages.add(welcome);
    }
    
    private void markMessageRead(HttpServletRequest request, PrintWriter out) {
        String messageId = request.getParameter("messageId");
        
        // In a real application, you would update the database
        // For now, we'll just return success
        JsonObject response = new JsonObject();
        response.addProperty("success", true);
        response.addProperty("message", "Message marked as read");
        out.print(gson.toJson(response));
    }
    
    private void getMessageStats(String username, PrintWriter out) {
        try {
            List<Booking> userBookings = bookingDAO.getBookingsByUsername(username);
            
            int totalMessages = userBookings.size() + 4; // Including sample messages
            int unreadMessages = 0;
            int weekMessages = 0;
            
            long weekAgo = System.currentTimeMillis() - (7 * 24 * 60 * 60 * 1000);
            
            for (Booking booking : userBookings) {
                if ("CONFIRMED".equals(booking.getStatus())) {
                    unreadMessages++;
                }
                if (booking.getTravelDate().getTime() >= weekAgo) {
                    weekMessages++;
                }
            }
            
            // Add sample message stats
            unreadMessages += 1; // One unread reminder
            weekMessages += 2; // Reminder and promotion from this week
            
            Map<String, Integer> stats = new HashMap<>();
            stats.put("total", totalMessages);
            stats.put("unread", unreadMessages);
            stats.put("thisWeek", weekMessages);
            
            JsonObject response = new JsonObject();
            response.addProperty("success", true);
            response.add("stats", gson.toJsonTree(stats));
            out.print(gson.toJson(response));
            
        } catch (Exception e) {
            JsonObject error = new JsonObject();
            error.addProperty("success", false);
            error.addProperty("message", "Error fetching stats: " + e.getMessage());
            out.print(gson.toJson(error));
        }
    }
}