package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import service.NotificationService;
import service.PricingService;
import dao.BookingDAO;
import model.Booking;
import com.google.gson.Gson;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;
import java.util.List;

public class BookingManagerServlet extends HttpServlet {
    private BookingDAO bookingDAO = new BookingDAO();
    private Gson gson = new Gson();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // Check if user is logged in and is admin
        Object userRole = request.getSession().getAttribute("userRole");
        if (userRole == null || !"admin".equals(userRole.toString())) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }
        
        // Forward to the booking manager page
        String action = request.getParameter("action");
        if (action == null) {
            request.getRequestDispatcher("/jsp/booking-manager.jsp").forward(request, response);
            return;
        }
        
        doPost(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        if (action == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/booking-manager.jsp");
            return;
        }
        
        response.setContentType("application/json");
        
        switch (action) {
            case "save-price":
                handleSavePrice(request, response);
                break;
            case "get-price":
                handleGetPrice(request, response);
                break;
            case "confirm-booking":
                handleConfirmBooking(request, response);
                break;
            case "send-reminder":
                handleSendReminder(request, response);
                break;
            case "get-bookings":
                handleGetBookings(request, response);
                break;
            default:
                response.getWriter().write("{\"success\":false,\"message\":\"Invalid action\"}");
        }
    }
    
    private void handleGetPrice(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        try {
            int routeId = Integer.parseInt(request.getParameter("routeId"));
            String travelDate = request.getParameter("travelDate");
            int seats = Integer.parseInt(request.getParameter("seats"));
            
            double price = PricingService.calculateDynamicPrice(routeId, travelDate, seats);
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("price", price);
            result.put("totalPrice", price * seats);
            
            response.getWriter().write(gson.toJson(result));
        } catch (Exception e) {
            response.getWriter().write("{\"success\":false,\"message\":\"" + e.getMessage() + "\"}");
        }
    }
    
    private void handleConfirmBooking(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        try {
            String username = request.getParameter("username");
            String email = request.getParameter("email");
            String phone = request.getParameter("phone");
            String bookingRef = request.getParameter("bookingRef");
            
            // Update booking status in database
            boolean updated = bookingDAO.updateBookingStatus(bookingRef, username, "CONFIRMED");
            
            if (updated) {
                NotificationService.sendBookingConfirmation(username, email, phone, bookingRef);
                response.getWriter().write("{\"success\":true,\"message\":\"Booking confirmed and status updated\"}");
            } else {
                response.getWriter().write("{\"success\":false,\"message\":\"Booking not found or already confirmed\"}");
            }
        } catch (Exception e) {
            response.getWriter().write("{\"success\":false,\"message\":\"" + e.getMessage() + "\"}");
        }
    }
    
    private void handleSendReminder(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        try {
            String username = request.getParameter("username");
            String email = request.getParameter("email");
            String phone = request.getParameter("phone");
            String bookingRef = request.getParameter("bookingRef");
            String travelDate = request.getParameter("travelDate");
            
            NotificationService.sendBookingReminder(username, email, phone, bookingRef, travelDate);
            
            response.getWriter().write("{\"success\":true,\"message\":\"Reminder sent\"}");
        } catch (Exception e) {
            response.getWriter().write("{\"success\":false,\"message\":\"" + e.getMessage() + "\"}");
        }
    }
    
    private void handleGetBookings(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        try {
            List<Booking> bookings = bookingDAO.getAllBookings();
            System.out.println("Found " + bookings.size() + " bookings in database");
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("bookings", bookings);
            result.put("count", bookings.size());
            
            String jsonResponse = gson.toJson(result);
            System.out.println("Sending JSON response: " + jsonResponse);
            response.getWriter().write(jsonResponse);
        } catch (Exception e) {
            System.err.println("Error getting bookings: " + e.getMessage());
            e.printStackTrace();
            response.getWriter().write("{\"success\":false,\"message\":\"" + e.getMessage() + "\"}");
        }
    }
    
    private void handleSavePrice(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        try {
            String busId = request.getParameter("busId");
            double totalPrice = Double.parseDouble(request.getParameter("totalPrice"));
            double baseFare = Double.parseDouble(request.getParameter("baseFare"));
            
            // Store the calculated prices in session for use in booking.jsp
            request.getSession().setAttribute("calculatedTotalPrice", totalPrice);
            request.getSession().setAttribute("calculatedBaseFare", baseFare);
            request.getSession().setAttribute("pricingBusId", busId);
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("message", "Price calculation saved");
            result.put("totalPrice", totalPrice);
            result.put("baseFare", baseFare);
            
            response.getWriter().write(gson.toJson(result));
        } catch (Exception e) {
            Map<String, Object> result = new HashMap<>();
            result.put("success", false);
            result.put("message", "Error saving price: " + e.getMessage());
            response.getWriter().write(gson.toJson(result));
        }
    }
}