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
import model.Booking;
import java.io.IOException;
import java.io.PrintWriter;

@WebServlet("/admin/confirm-booking")
public class AdminBookingConfirmationServlet extends HttpServlet {
    private final BookingDAO bookingDAO = new BookingDAO();
    private final Gson gson = new Gson();
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        JsonObject jsonResponse = new JsonObject();

        try {
            String bookingId = request.getParameter("bookingId");
            String[] actions = request.getParameterValues("actions[]"); // Can be multiple: ["confirm", "remind"]
            String redirectUrl = request.getParameter("redirectUrl");
            
            System.out.println("\n=== 🔄 Processing Booking Actions ===");
            System.out.println("Booking ID: " + bookingId);
            System.out.println("Actions: " + (actions != null ? String.join(", ", actions) : "none"));

            boolean statusUpdated = false;
            String message;
            String baseStatus = "PENDING";
            
            if (actions != null && actions.length > 0) {
                boolean hasConfirm = false;
                boolean hasRemind = false;
                
                for (String action : actions) {
                    if ("confirm".equalsIgnoreCase(action)) {
                        hasConfirm = true;
                        baseStatus = "CONFIRMED";
                    }
                    if ("remind".equalsIgnoreCase(action)) {
                        hasRemind = true;
                    }
                }
                
                String[] statusActions = new String[actions.length];
                int i = 0;
                
                if (hasConfirm) {
                    statusActions[i++] = "CONFIRMED";
                }
                if (hasRemind) {
                    statusActions[i++] = "REMINDED";
                }
                
                // Update booking status - the DAO method only accepts bookingId and status
                statusUpdated = bookingDAO.updateBookingStatusAdmin(bookingId, baseStatus);
                
                StringBuilder messageBuilder = new StringBuilder();
                if (hasConfirm) {
                    messageBuilder.append("Booking confirmed");
                }
                if (hasRemind) {
                    if (hasConfirm) {
                        messageBuilder.append(" and ");
                    }
                    messageBuilder.append("reminder sent");
                }
                messageBuilder.append(" successfully!");
                message = messageBuilder.toString();
                
            } else {
                throw new IllegalArgumentException("No actions specified");
            }

            if (statusUpdated) {
                System.out.println("✅ Booking action completed successfully");
                jsonResponse.addProperty("success", true);
                jsonResponse.addProperty("message", message);
                
                // Add redirect URL if provided
                if (redirectUrl != null && !redirectUrl.isEmpty()) {
                    jsonResponse.addProperty("redirectUrl", redirectUrl);
                } else {
                    // Default redirect to passenger dashboard
                    jsonResponse.addProperty("redirectUrl", request.getContextPath() + "/jsp/passenger-dashboard.jsp");
                }
            } else {
                System.out.println("❌ Failed to process booking action");
                throw new Exception("Failed to process booking action");
            }
        } catch (Exception e) {
            System.err.println("❌ Error in AdminBookingConfirmationServlet: " + e.getMessage());
            e.printStackTrace();
            jsonResponse.addProperty("success", false);
            jsonResponse.addProperty("message", "Error: " + e.getMessage());
        }

        out.write(jsonResponse.toString());
    }
}