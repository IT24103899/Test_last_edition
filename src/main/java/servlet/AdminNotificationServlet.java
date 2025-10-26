package servlet;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import dao.BookingDAO;
import dao.NotificationDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Notification;
import java.io.IOException;
import java.io.PrintWriter;
import java.time.LocalDateTime;

@WebServlet("/admin/notify")
public class AdminNotificationServlet extends HttpServlet {
    
    private final Gson gson = new Gson();
    private final NotificationDAO notificationDAO = new NotificationDAO();
    private final BookingDAO bookingDAO = new BookingDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        JsonObject jsonResponse = new JsonObject();

        try {
            // Parse the request body
            JsonObject requestBody = gson.fromJson(request.getReader(), JsonObject.class);
            
            String username = requestBody.get("username").getAsString();
            String bookingId = requestBody.get("bookingId").getAsString();
            String route = requestBody.get("route").getAsString();
            String type = requestBody.get("type").getAsString();

            System.out.println("\n=== 📮 Processing Notification Request ===");
            System.out.println("Username: " + username);
            System.out.println("Booking ID: " + bookingId);
            System.out.println("Route: " + route);
            System.out.println("Type: " + type);

            // Save notification with booking details
            boolean notificationSaved = notificationDAO.saveBookingNotification(username, bookingId, type, route);

            if (notificationSaved) {
                System.out.println("✅ Notification saved successfully");
                
                // Update booking status
                String newStatus = type.equals("CONFIRMATION") ? "CONFIRMED" : "REMINDED";
                System.out.println("🔄 Updating booking status to: " + newStatus);
                
                boolean statusUpdated = bookingDAO.updateBookingStatus(bookingId, 
                    username,
                    newStatus);

                if (statusUpdated) {
                    System.out.println("✅ Booking status updated successfully");
                    jsonResponse.addProperty("success", true);
                    jsonResponse.addProperty("message", "Notification sent and booking updated successfully");
                } else {
                    System.out.println("❌ Failed to update booking status");
                    throw new Exception("Failed to update booking status");
                }
            } else {
                System.out.println("❌ Failed to save notification");
                throw new Exception("Failed to save notification");
            }

        } catch (Exception e) {
            jsonResponse.addProperty("success", false);
            jsonResponse.addProperty("message", e.getMessage());
        }

        out.print(jsonResponse.toString());
        out.flush();
    }
}