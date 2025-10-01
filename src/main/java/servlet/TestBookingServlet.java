package servlet;

import dao.BookingDAO;
import model.Booking;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.sql.Date;
import java.sql.Timestamp;

public class TestBookingServlet extends HttpServlet {
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        out.println("<h2>Testing Booking Insert</h2>");
        
        try {
            BookingDAO bookingDAO = new BookingDAO();
            
            // Create test booking
            Booking testBooking = new Booking();
            testBooking.setUsername("passenger1"); // Must exist in users table
            testBooking.setBusId("SL-001"); // Must exist in buses table
            testBooking.setRoute("Test Route");
            testBooking.setTravelDate(Date.valueOf("2024-12-30"));
            testBooking.setPassengers(1);
            testBooking.setSeatNumbers("A1");
            testBooking.setContact("0771234567");
            testBooking.setTotalFare(1500.0);
            testBooking.setBaseFare(1200.0);
            testBooking.setTaxes(250.0);
            testBooking.setServiceFee(50.0);
            testBooking.setStatus("CONFIRMED");
            testBooking.setBookingDate(new Timestamp(System.currentTimeMillis()));
            
            out.println("<p>Attempting to insert test booking...</p>");
            
            boolean success = bookingDAO.createBooking(testBooking);
            
            if (success) {
                out.println("<p style='color: green;'>✅ SUCCESS: Test booking inserted!</p>");
            } else {
                out.println("<p style='color: red;'>❌ FAILED: Test booking not inserted!</p>");
            }
            
            // Check if booking exists
            out.println("<p>Checking bookings for passenger1:</p>");
            var bookings = bookingDAO.getBookingsByUsername("passenger1");
            out.println("<p>Found " + bookings.size() + " bookings</p>");
            
            for (Booking booking : bookings) {
                out.println("<p>Booking ID: " + booking.getBookingId() + 
                           ", Route: " + booking.getRoute() + 
                           ", Date: " + booking.getBookingDate() + "</p>");
            }
            
        } catch (Exception e) {
            out.println("<p style='color: red;'>ERROR: " + e.getMessage() + "</p>");
            e.printStackTrace(out);
        }
        
        out.close();
    }
}