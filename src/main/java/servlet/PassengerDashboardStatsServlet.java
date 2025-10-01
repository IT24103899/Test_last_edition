package servlet;

import dao.BookingDAO;
import model.Booking;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import java.util.List;
import com.google.gson.Gson;
import java.util.HashMap;
import java.util.Map;

public class PassengerDashboardStatsServlet extends HttpServlet {
    private BookingDAO bookingDAO;
    private Gson gson;

    @Override
    public void init() throws ServletException {
        bookingDAO = new BookingDAO();
        gson = new Gson();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("loggedInUser");
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        if (username == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write("{\"error\": \"Not logged in\"}");
            return;
        }
        
        try {
            List<Booking> userBookings = bookingDAO.getBookingsByUsername(username);
            
            int totalBookings = userBookings.size();
            double totalSpent = 0;
            
            for (Booking booking : userBookings) {
                totalSpent += booking.getTotalFare();
            }
            
            Map<String, Object> stats = new HashMap<>();
            stats.put("totalBookings", totalBookings);
            stats.put("totalSpent", totalSpent);
            stats.put("totalSpentFormatted", String.format("%.0f", totalSpent));
            stats.put("availableRoutes", 12); // Placeholder
            stats.put("totalUsers", 150); // Placeholder
            
            response.getWriter().write(gson.toJson(stats));
            
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"error\": \"Failed to load stats\"}");
        }
    }
}