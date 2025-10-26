package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import com.google.gson.JsonObject;

@WebServlet("/store-booking-details")
public class StoreBookingDetailsServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        response.setContentType("application/json");
        JsonObject jsonResponse = new JsonObject();
        
        try {
            // Create BookingDetails object
            model.BookingDetails details = new model.BookingDetails();
            details.setBusId(request.getParameter("busId"));
            details.setRoute(request.getParameter("route"));
            details.setPassengers(Integer.parseInt(request.getParameter("passengers")));
            details.setDate(request.getParameter("travelDate"));
            details.setTotalPrice(Double.parseDouble(request.getParameter("totalFare")));
            
            // Get the cities directly from parameters if available
            String fromCity = request.getParameter("fromCity");
            String toCity = request.getParameter("toCity");
            
            if (fromCity != null && toCity != null) {
                details.setFromCity(fromCity);
                details.setToCity(toCity);
            } else {
                // Fallback to parsing from route if direct parameters not available
                String route = request.getParameter("route");
                if (route != null && route.contains(" - ")) {
                    String[] cities = route.split(" - ");
                    details.setFromCity(cities[0].trim());
                    details.setToCity(cities[1].trim());
                }
            }
            
            // Store BookingDetails object in session
            session.setAttribute("calculatedBookingDetails", details);
            
            jsonResponse.addProperty("success", true);
            jsonResponse.addProperty("message", "Booking details stored successfully");
            
        } catch (Exception e) {
            jsonResponse.addProperty("success", false);
            jsonResponse.addProperty("message", "Error storing booking details: " + e.getMessage());
        }
        
        response.getWriter().write(jsonResponse.toString());
    }
}