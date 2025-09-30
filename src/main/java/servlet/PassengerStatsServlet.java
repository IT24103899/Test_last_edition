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

public class PassengerStatsServlet extends HttpServlet {
    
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
            
            int totalBookings = bookings.size();
            double totalSpent = 0;
            
            for (Booking booking : bookings) {
                totalSpent += booking.getTotalFare();
            }
            
            out.print("{");
            out.print("\"totalBookings\":" + totalBookings + ",");
            out.print("\"totalSpent\":" + totalSpent + ",");
            out.print("\"totalSpentFormatted\":\"LKR " + String.format("%.0f", totalSpent) + "\"");
            out.print("}");
            
        } catch (Exception e) {
            out.print("{\"error\":\"Failed to load stats\"}");
        }
    }
}