package servlet;

import com.google.gson.JsonObject;
import dao.BookingDAO;
import dao.BusDAO;
import model.Bus;
import model.Booking;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.BufferedReader;
import com.google.gson.Gson;
import java.sql.Date;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;

@WebServlet("/create-booking")
public class CreateBookingServlet extends HttpServlet {
    private final BookingDAO bookingDAO = new BookingDAO();
    private final BusDAO busDAO = new BusDAO();
    private final Gson gson = new Gson();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        JsonObject jsonResponse = new JsonObject();

        try {
            // Check if user is logged in
            HttpSession session = request.getSession();
            String loggedInUser = (String) session.getAttribute("loggedInUser");
            if (loggedInUser == null) {
                throw new Exception("User not logged in");
            }

            // Read JSON data from request body
            BufferedReader reader = request.getReader();
            JsonObject requestData = gson.fromJson(reader, JsonObject.class);

            // Validate required fields
            if (!requestData.has("busId") || !requestData.has("passengers") || 
                !requestData.has("travelDate") || !requestData.has("totalFare")) {
                throw new Exception("Missing required fields");
            }

            String busId = requestData.get("busId").getAsString();
            int passengers = requestData.get("passengers").getAsInt();
            String travelDate = requestData.get("travelDate").getAsString();
            double totalFare = requestData.get("totalFare").getAsDouble();

            // Validate input
            if (busId.isEmpty() || passengers <= 0 || passengers > 10 || totalFare <= 0) {
                throw new Exception("Invalid input parameters");
            }

            // Validate travel date
            try {
                LocalDate date = LocalDate.parse(travelDate);
                LocalDate today = LocalDate.now();
                if (date.isBefore(today)) {
                    throw new Exception("Travel date cannot be in the past");
                }
            } catch (DateTimeParseException e) {
                throw new Exception("Invalid date format");
            }

            // Get bus details
            Bus bus = busDAO.getBusById(busId);
            if (bus == null) {
                throw new Exception("Bus not found");
            }

            // Check bus capacity
            if (bus.getCapacity() < passengers) {
                throw new Exception("Not enough seats available");
            }

            // Create booking object
            Booking booking = new Booking();
            booking.setBusId(busId);
            booking.setRoute(bus.getRoute());
            booking.setUsername(loggedInUser);
            booking.setPassengers(passengers);
            booking.setTravelDate(Date.valueOf(travelDate));
            booking.setTotalFare(totalFare);
            booking.setStatus("PENDING");

            // Set contact number if provided
            if (requestData.has("contact")) {
                String contact = requestData.get("contact").getAsString();
                if (contact != null && !contact.trim().isEmpty()) {
                    booking.setContact(contact);
                }
            }

            // Set seat numbers if provided
            if (requestData.has("seatNumbers")) {
                String seatNumbers = requestData.get("seatNumbers").getAsString();
                if (seatNumbers != null && !seatNumbers.trim().isEmpty()) {
                    booking.setSeatNumbers(seatNumbers);
                }
            }

            // Save booking
            boolean bookingCreated = bookingDAO.createBooking(booking);

            if (!bookingCreated) {
                throw new Exception("Failed to create booking");
            }

            // Prepare success response
            jsonResponse.addProperty("success", true);
            jsonResponse.addProperty("username", booking.getUsername());
            jsonResponse.addProperty("route", booking.getRoute());
            jsonResponse.addProperty("status", booking.getStatus());
            jsonResponse.addProperty("totalFare", booking.getTotalFare());
            jsonResponse.addProperty("message", "Booking created successfully");

        } catch (Exception e) {
            jsonResponse.addProperty("success", false);
            jsonResponse.addProperty("message", "Error creating booking: " + e.getMessage());
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        }

        response.getWriter().write(jsonResponse.toString());
    }
}