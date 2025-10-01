package servlet;

import dao.BookingDAO;
import model.Booking;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.sql.Date;
import java.sql.Timestamp;

public class ProcessBookingServlet extends HttpServlet {
    private BookingDAO bookingDAO;

    @Override
    public void init() throws ServletException {
        bookingDAO = new BookingDAO();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("loggedInUser");
        
        if (username == null) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }
        
        try {
            // Get booking details
            String busId = request.getParameter("busId");
            String route = request.getParameter("route");
            String dateStr = request.getParameter("date");
            int passengers = Integer.parseInt(request.getParameter("passengers"));
            String seatNumbers = request.getParameter("seatNumbers");
            String contact = request.getParameter("contact");
            
            // Get fare breakdown from the form
            String baseFareStr = request.getParameter("baseFare");
            double baseFarePerSeat = baseFareStr != null ? Double.parseDouble(baseFareStr) : 1500.0;
            
            // Calculate breakdown
            double totalBaseFare = passengers * baseFarePerSeat;
            double taxesPerSeat = Math.round(baseFarePerSeat * 0.18); // 18% GST
            double totalTaxes = passengers * taxesPerSeat;
            double serviceFee = 50; // Fixed service fee
            double totalFare = totalBaseFare + totalTaxes + serviceFee;
            
            // Create booking object
            Booking booking = new Booking();
            booking.setUsername(username);
            booking.setBusId(busId);
            booking.setRoute(route);
            booking.setTravelDate(Date.valueOf(dateStr));
            booking.setPassengers(passengers);
            booking.setSeatNumbers(seatNumbers);
            booking.setContact(contact);
            booking.setTotalFare(totalFare);
            booking.setBaseFare(totalBaseFare);
            booking.setTaxes(totalTaxes);
            booking.setServiceFee(serviceFee);
            booking.setStatus("CONFIRMED");
            booking.setBookingDate(new Timestamp(System.currentTimeMillis()));
            
            // Save booking to database
            boolean success = bookingDAO.createBooking(booking);
            
            if (success) {
                // Set success message and redirect to dashboard
                session.setAttribute("successMessage", "Booking confirmed successfully!");
                response.sendRedirect(request.getContextPath() + "/jsp/passenger-dashboard.jsp");
            } else {
                request.setAttribute("error", "Failed to create booking. Please try again.");
                request.getRequestDispatcher("/jsp/booking.jsp").forward(request, response);
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "An error occurred while processing your booking: " + e.getMessage());
            request.getRequestDispatcher("/jsp/booking.jsp").forward(request, response);
        }
    }
}