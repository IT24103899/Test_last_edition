package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import dao.BusDAO;
import dao.RoutePriceDAO;
import model.Bus;
import model.RoutePrice;
import java.io.IOException;
import java.util.List;

@WebServlet("/searchBuses")
public class BusSearchServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String fromCity = request.getParameter("fromCity");
        String toCity = request.getParameter("toCity");
        String travelDate = request.getParameter("travelDate");
        String passengers = request.getParameter("passengers");
        
        try {
            BusDAO busDAO = new BusDAO();
            RoutePriceDAO routePriceDAO = new RoutePriceDAO();
            
            // Get available buses and route price
            List<Bus> availableBuses = busDAO.searchBuses(fromCity, toCity);
            RoutePrice routePrice = routePriceDAO.getRoutePrice(fromCity, toCity);
            
            // Calculate total price
            double basePrice = routePrice != null ? routePrice.getBasePrice() : 1500.00; // Default price if not found
            int numPassengers = Integer.parseInt(passengers);
            double totalPrice = basePrice * numPassengers;

            // Store search parameters and results in session
            request.getSession().setAttribute("searchResults", availableBuses);
            request.getSession().setAttribute("fromCity", fromCity);
            request.getSession().setAttribute("toCity", toCity);
            request.getSession().setAttribute("travelDate", travelDate);
            request.getSession().setAttribute("passengers", passengers);
            request.getSession().setAttribute("basePrice", basePrice);
            request.getSession().setAttribute("totalPrice", totalPrice);

            String userRole = (String) request.getSession().getAttribute("userRole");
            System.out.println("[DEBUG] BusSearchServlet: userRole=" + userRole);
            
            // Set the error message in session if no buses found
            if (availableBuses.isEmpty()) {
                request.getSession().setAttribute("errorMessage", "No buses found for this route");
            } else {
                request.getSession().removeAttribute("errorMessage");
            }
            
            if ("admin".equals(userRole)) {
                System.out.println("[DEBUG] Redirecting to booking-manager.jsp for admin");
                response.sendRedirect(request.getContextPath() + "/jsp/booking-manager.jsp");
            } else {
                System.out.println("[DEBUG] Forwarding to search-bus.jsp for passenger");
                response.sendRedirect(request.getContextPath() + "/jsp/search-bus.jsp");
            }
        } catch (Exception e) {
            String errorMsg = "Error searching buses: " + e.getMessage();
            request.getSession().setAttribute("errorMessage", errorMsg);
            System.out.println("[DEBUG] Error in BusSearchServlet: " + errorMsg);
            response.sendRedirect(request.getContextPath() + "/jsp/search-bus.jsp");
        }
    }
}