package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import dao.BookingDAO;
import model.Booking;
import java.io.IOException;
import java.sql.Date;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;

public class TestBookingDataServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        
        BookingDAO bookingDAO = new BookingDAO();
        
        // Create sample bookings
        String testUser = request.getParameter("user");
        if (testUser == null) testUser = "admin";
        
        Booking booking1 = new Booking();
        booking1.setUsername(testUser);
        booking1.setBusId("BUS001");
        booking1.setRoute("Colombo to Kandy");
        booking1.setTravelDate(Date.valueOf(LocalDate.now().plusDays(1)));
        booking1.setPassengers(2);
        booking1.setSeatNumbers("A1,A2");
        booking1.setContact("+94771234567");
        booking1.setTotalFare(2500.00);
        booking1.setBaseFare(2000.00);
        booking1.setTaxes(300.00);
        booking1.setServiceFee(200.00);
        booking1.setStatus("PENDING");
        booking1.setBookingDate(Timestamp.valueOf(LocalDateTime.now()));
        
        Booking booking2 = new Booking();
        booking2.setUsername(testUser);
        booking2.setBusId("BUS002");
        booking2.setRoute("Galle to Colombo");
        booking2.setTravelDate(Date.valueOf(LocalDate.now().plusDays(2)));
        booking2.setPassengers(1);
        booking2.setSeatNumbers("B5");
        booking2.setContact("+94777654321");
        booking2.setTotalFare(1800.00);
        booking2.setBaseFare(1500.00);
        booking2.setTaxes(200.00);
        booking2.setServiceFee(100.00);
        booking2.setStatus("CONFIRMED");
        booking2.setBookingDate(Timestamp.valueOf(LocalDateTime.now()));
        
        Booking booking3 = new Booking();
        booking3.setUsername("admin");
        booking3.setBusId("BUS003");
        booking3.setRoute("Negombo to Jaffna");
        booking3.setTravelDate(Date.valueOf(LocalDate.now().plusDays(3)));
        booking3.setPassengers(3);
        booking3.setSeatNumbers("C1,C2,C3");
        booking3.setContact("+94712345678");
        booking3.setTotalFare(4200.00);
        booking3.setBaseFare(3600.00);
        booking3.setTaxes(400.00);
        booking3.setServiceFee(200.00);
        booking3.setStatus("CONFIRMED");
        booking3.setBookingDate(Timestamp.valueOf(LocalDateTime.now()));
        
        // Insert bookings
        boolean success1 = bookingDAO.createBooking(booking1);
        boolean success2 = bookingDAO.createBooking(booking2);
        boolean success3 = bookingDAO.createBooking(booking3);
        
        response.getWriter().println("<html><body>");
        response.getWriter().println("<h2>Test Booking Data Creation</h2>");
        response.getWriter().println("<p>Booking 1 (" + testUser + "): " + (success1 ? "✅ SUCCESS" : "❌ FAILED") + "</p>");
        response.getWriter().println("<p>Booking 2 (" + testUser + "): " + (success2 ? "✅ SUCCESS" : "❌ FAILED") + "</p>");
        response.getWriter().println("<p>Booking 3 (admin): " + (success3 ? "✅ SUCCESS" : "❌ FAILED") + "</p>");
        
        // Test retrieval
        response.getWriter().println("<h3>Testing Data Retrieval:</h3>");
        var allBookings = bookingDAO.getAllBookings();
        response.getWriter().println("<p>Total bookings in database: " + allBookings.size() + "</p>");
        
        for (Booking booking : allBookings) {
            response.getWriter().println("<p>📋 " + booking.getUsername() + " - " + booking.getRoute() + " - LKR " + booking.getTotalFare() + " (" + booking.getStatus() + ")</p>");
        }
        
        response.getWriter().println("<br><a href='" + request.getContextPath() + "/jsp/booking-manager.jsp'>Go to Booking Manager</a>");
        response.getWriter().println("</body></html>");
    }
}