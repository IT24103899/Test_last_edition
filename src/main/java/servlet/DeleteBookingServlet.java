package servlet;

import dao.BookingDAO;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.*;
import com.google.gson.Gson;
import java.util.HashMap;
import java.util.Map;

public class DeleteBookingServlet extends HttpServlet {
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
        
        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("loggedInUser");
        
        Map<String, Object> result = new HashMap<>();
        
        if (username == null) {
            result.put("success", false);
            result.put("message", "User not logged in");
            response.getWriter().write(gson.toJson(result));
            return;
        }
        
        try {
            String bookingIdStr = request.getParameter("bookingId");
            
            if (bookingIdStr == null) {
                result.put("success", false);
                result.put("message", "Booking ID is required");
                response.getWriter().write(gson.toJson(result));
                return;
            }
            
            int bookingId = Integer.parseInt(bookingIdStr);
            
            boolean success = bookingDAO.deleteBooking(bookingId, username);
            
            result.put("success", success);
            result.put("message", success ? "Booking cancelled successfully" : "Failed to cancel booking");
            
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "Error: " + e.getMessage());
        }
        
        response.getWriter().write(gson.toJson(result));
    }
}