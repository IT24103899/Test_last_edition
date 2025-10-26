package servlet;

import dao.BookingDAO;
import model.Booking;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.sql.Date;
import com.google.gson.Gson;
import java.util.HashMap;
import java.util.Map;

public class UpdateBookingServlet extends HttpServlet {
    private BookingDAO bookingDAO;
    private Gson gson;

    @Override
    public void init() throws ServletException {
        bookingDAO = new BookingDAO();
        gson = new Gson();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        Map<String, Object> result = new HashMap<>();
        
        try {
            String bookingIdStr = request.getParameter("bookingId");
            String status = request.getParameter("status");
            
            // Check if this is a simple status update (for admin actions)
            if (bookingIdStr != null && status != null && 
                request.getParameter("busId") == null) {
                
                System.out.println("Admin status update - Booking ID: " + bookingIdStr + ", Status: " + status);
                
                boolean success = bookingDAO.updateBookingStatusAdmin(bookingIdStr, status);
                
                result.put("success", success);
                result.put("message", success ? "Booking status updated successfully" : "Failed to update booking status");
                response.getWriter().write(gson.toJson(result));
                return;
            }
            
            // Original full booking update logic
            HttpSession session = request.getSession();
            String username = (String) session.getAttribute("loggedInUser");
            
            if (username == null) {
                result.put("success", false);
                result.put("message", "User not logged in");
                response.getWriter().write(gson.toJson(result));
                return;
            }
            
            String busId = request.getParameter("busId");
            String route = request.getParameter("route");
            String travelDateStr = request.getParameter("travelDate");
            String passengersStr = request.getParameter("passengers");
            String seatNumbers = request.getParameter("seatNumbers");
            String contact = request.getParameter("contact");
            String totalFareStr = request.getParameter("totalFare");
            
            if (bookingIdStr == null || busId == null || route == null || 
                travelDateStr == null || passengersStr == null || 
                seatNumbers == null || contact == null || totalFareStr == null) {
                result.put("success", false);
                result.put("message", "Missing required fields");
                response.getWriter().write(gson.toJson(result));
                return;
            }
            
            int bookingId = Integer.parseInt(bookingIdStr);
            int passengers = Integer.parseInt(passengersStr);
            double totalFare = Double.parseDouble(totalFareStr);
            
            Booking booking = new Booking();
            booking.setBookingId(bookingId);
            booking.setUsername(username);
            booking.setBusId(busId);
            booking.setRoute(route);
            booking.setTravelDate(Date.valueOf(travelDateStr));
            booking.setPassengers(passengers);
            booking.setSeatNumbers(seatNumbers);
            booking.setContact(contact);
            booking.setTotalFare(totalFare);
            booking.setStatus(status != null ? status : "CONFIRMED");
            
            boolean success = bookingDAO.updateBooking(booking);
            
            result.put("success", success);
            result.put("message", success ? "Booking updated successfully" : "Failed to update booking");
            
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "Error: " + e.getMessage());
        }
        
        response.getWriter().write(gson.toJson(result));
    }
}