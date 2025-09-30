package servlet;

import dao.BookingDAO;
import model.Booking;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.text.SimpleDateFormat;

public class GetUserBookingsServlet extends HttpServlet {
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("loggedInUser");
        
        if (username == null) {
            out.print("{\"error\":\"Not logged in\"}");
            return;
        }
        
        try {
            BookingDAO bookingDAO = new BookingDAO();
            List<Booking> bookings = bookingDAO.getBookingsByUsername(username);
            SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
            
            out.print("{\"bookings\":[");
            for (int i = 0; i < bookings.size(); i++) {
                Booking booking = bookings.get(i);
                out.print("{");
                out.print("\"bookingId\":" + booking.getBookingId() + ",");
                out.print("\"route\":\"" + booking.getRoute() + "\",");
                out.print("\"travelDate\":\"" + booking.getTravelDate() + "\",");
                out.print("\"passengers\":" + booking.getPassengers() + ",");
                out.print("\"seatNumbers\":\"" + (booking.getSeatNumbers() != null ? booking.getSeatNumbers() : "N/A") + "\",");
                out.print("\"totalFare\":" + booking.getTotalFare() + ",");
                out.print("\"status\":\"" + booking.getStatus() + "\",");
                out.print("\"bookingDate\":\"" + (booking.getBookingDate() != null ? dateFormat.format(booking.getBookingDate()) : "N/A") + "\"");
                out.print("}");
                if (i < bookings.size() - 1) out.print(",");
            }
            out.print("]}");
            
        } catch (Exception e) {
            out.print("{\"error\":\"Failed to load bookings\"}");
        }
    }
}