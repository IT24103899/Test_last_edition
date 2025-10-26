package servlet;

import dao.BookingDAO;
import model.Booking;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.util.HashMap;
import java.util.Map;
import com.google.gson.Gson;

public class BookingConfirmServlet extends HttpServlet {
    private BookingDAO bookingDAO;
    private Gson gson;

    @Override
    public void init() throws ServletException {
        bookingDAO = new BookingDAO();
        gson = new Gson();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        Map<String, Object> result = new HashMap<>();
        
        try {
            // Check if user is admin
            HttpSession session = request.getSession();
            String userRole = (String) session.getAttribute("userRole");
            
            if (!"admin".equals(userRole)) {
                result.put("success", false);
                result.put("message", "Unauthorized access");
                response.getWriter().write(gson.toJson(result));
                return;
            }
            
            String bookingId = request.getParameter("bookingId");
            String action = request.getParameter("action");
            
            if (bookingId == null || action == null) {
                result.put("success", false);
                result.put("message", "Missing required parameters");
                response.getWriter().write(gson.toJson(result));
                return;
            }
            
            if ("confirm".equals(action)) {
                System.out.println("Admin confirming booking: " + bookingId);
                
                boolean success = bookingDAO.updateBookingStatusAdmin(bookingId, "CONFIRMED");
                
                if (success) {
                    result.put("success", true);
                    result.put("message", "Booking confirmed successfully");
                    
                    // Log the confirmation
                    System.out.println("✅ Booking " + bookingId + " confirmed by admin");
                } else {
                    result.put("success", false);
                    result.put("message", "Failed to confirm booking");
                    
                    System.err.println("❌ Failed to confirm booking " + bookingId);
                }
            } else {
                result.put("success", false);
                result.put("message", "Unknown action: " + action);
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "Server error: " + e.getMessage());
        }
        
        response.getWriter().write(gson.toJson(result));
    }
}