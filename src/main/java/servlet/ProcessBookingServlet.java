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
    private static final String LAST_BOOKING_KEY = "lastBookingHash";

    @Override
    public void init() throws ServletException {
        bookingDAO = new BookingDAO();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Enhanced duplicate request prevention
        String requestId = request.getParameter("requestId");
        HttpSession session = request.getSession();
        
        System.out.println("\n=== PROCESS BOOKING SERVLET DEBUG ===");
        System.out.println("🆔 Request ID: " + requestId);
        System.out.println("🕐 Timestamp: " + System.currentTimeMillis());

        // Check for very recent submissions (5 second window)
        Long lastBookingTime = (Long) session.getAttribute("lastBookingTime");
        long currentTime = System.currentTimeMillis();

        if (lastBookingTime != null && (currentTime - lastBookingTime) < 5000) {
            System.err.println("BLOCKED: Booking submitted too quickly after previous booking");
            response.setContentType("application/json");
            response.getWriter().write("{\"success\": false, \"message\": \"Please wait before making another booking\"}");
            return;
        }

        // Store current time to prevent rapid resubmissions
        session.setAttribute("lastBookingTime", currentTime);
        
    // HttpSession session already declared above
    String username = (String) session.getAttribute("loggedInUser");
        
        System.out.println("Session username: " + username);
        System.out.println("Session ID: " + session.getId());
        
        if (username == null) {
            System.err.println("ERROR: User not logged in, redirecting to login");
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }
        
        // Create a hash of the booking details to detect duplicates
        String busId = request.getParameter("busId");
        String route = request.getParameter("route");
        String dateStr = request.getParameter("date");
        String passengersStr = request.getParameter("passengers");
        String contact = request.getParameter("contact");
        
        String bookingHash = username + "|" + busId + "|" + route + "|" + dateStr + "|" + passengersStr + "|" + contact;
        String lastBookingHash = (String) session.getAttribute(LAST_BOOKING_KEY);
        
        System.out.println("🔐 Current booking hash: " + bookingHash);
        System.out.println("🔐 Last booking hash: " + lastBookingHash);
        
        // Check if this is a duplicate request
        if (bookingHash.equals(lastBookingHash)) {
            System.err.println("⚠️ DUPLICATE BOOKING DETECTED! Ignoring request.");
            response.setContentType("application/json");
            response.getWriter().write("{\"success\": false, \"message\": \"Duplicate booking request detected\"}");
            return;
        }
        
        // Store this booking hash to prevent future duplicates
        session.setAttribute(LAST_BOOKING_KEY, bookingHash);
        System.out.println("✅ Stored booking hash to prevent duplicates");
        
        try {
            // Debug: Print all request parameters
            System.out.println("\n--- REQUEST PARAMETERS ---");
            request.getParameterMap().forEach((key, values) -> {
                System.out.println(key + " = " + String.join(", ", values));
            });
            
            // Get remaining booking details
            String seatNumbers = request.getParameter("seatNumbers");
            
            System.out.println("\n--- EXTRACTED PARAMETERS ---");
            System.out.println("Bus ID: " + busId);
            System.out.println("Route: " + route);
            System.out.println("Date: " + dateStr);
            System.out.println("Passengers: " + passengersStr);
            System.out.println("Seat Numbers: " + seatNumbers);
            System.out.println("Contact: " + contact);
            
            // Validate required parameters
            if (busId == null || route == null || dateStr == null || 
                passengersStr == null || seatNumbers == null || contact == null) {
                System.err.println("ERROR: Missing required parameters!");
                request.setAttribute("error", "Missing required booking information. Please try again.");
                request.getRequestDispatcher("/jsp/booking.jsp").forward(request, response);
                return;
            }
            
            int passengers;
            try {
                passengers = Integer.parseInt(passengersStr);
            } catch (NumberFormatException e) {
                System.err.println("ERROR: Invalid passengers number: " + passengersStr);
                request.setAttribute("error", "Invalid number of passengers.");
                request.getRequestDispatcher("/jsp/booking.jsp").forward(request, response);
                return;
            }
            
            // Get fare breakdown from the form
            String baseFareStr = request.getParameter("baseFare");
            double baseFarePerSeat = baseFareStr != null ? Double.parseDouble(baseFareStr) : 1500.0;
            
            System.out.println("Base fare per seat: " + baseFarePerSeat);
            
            // Calculate breakdown
            double totalBaseFare = passengers * baseFarePerSeat;
            double taxesPerSeat = Math.round(baseFarePerSeat * 0.18); // 18% GST
            double totalTaxes = passengers * taxesPerSeat;
            double serviceFee = 50; // Fixed service fee
            double totalFare = totalBaseFare + totalTaxes + serviceFee;
            
            System.out.println("\n--- FARE CALCULATION ---");
            System.out.println("Total Base Fare: " + totalBaseFare);
            System.out.println("Total Taxes: " + totalTaxes);
            System.out.println("Service Fee: " + serviceFee);
            System.out.println("Grand Total: " + totalFare);
            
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
            
            System.out.println("\n--- BOOKING OBJECT CREATED ---");
            System.out.println("Booking object: " + booking.getUsername() + ", " + booking.getBusId() + ", " + booking.getRoute());
            
            // Save booking to database
            System.out.println("\n--- ATTEMPTING DATABASE INSERT ---");
            boolean success = bookingDAO.createBooking(booking);
            System.out.println("Database insert result: " + success);
            
            if (success) {
                System.out.println("SUCCESS: Booking saved successfully!");
                
                // Clear the booking hash since booking was successful
                session.removeAttribute(LAST_BOOKING_KEY);
                session.removeAttribute("lastBookingTime");
                System.out.println("✅ Cleared booking hash and timestamp from session");
                
                // Check if it's an AJAX request
                String contentType = request.getContentType();
                String acceptHeader = request.getHeader("Accept");
                
                if ((acceptHeader != null && acceptHeader.contains("application/json")) || 
                    "XMLHttpRequest".equals(request.getHeader("X-Requested-With"))) {
                    // Return JSON response for AJAX requests
                    response.setContentType("application/json");
                    response.getWriter().write("{\"success\": true, \"message\": \"Booking created successfully\"}");
                } else {
                    // Redirect for form submissions
                    session.setAttribute("successMessage", "Booking confirmed successfully!");
                    response.sendRedirect(request.getContextPath() + "/jsp/passenger-dashboard.jsp");
                }
            } else {
                System.err.println("ERROR: Database insert failed!");
                
                // Check if it's an AJAX request
                String acceptHeader = request.getHeader("Accept");
                if (acceptHeader != null && acceptHeader.contains("application/json")) {
                    response.setContentType("application/json");
                    response.getWriter().write("{\"success\": false, \"message\": \"Failed to create booking\"}");
                } else {
                    request.setAttribute("error", "Failed to create booking. Please try again.");
                    request.getRequestDispatcher("/jsp/booking.jsp").forward(request, response);
                }
            }
            
        } catch (Exception e) {
            System.err.println("EXCEPTION in ProcessBookingServlet: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("error", "An error occurred while processing your booking: " + e.getMessage());
            request.getRequestDispatcher("/jsp/booking.jsp").forward(request, response);
        }
        
        System.out.println("=== END PROCESS BOOKING SERVLET DEBUG ===\n");
    }
}