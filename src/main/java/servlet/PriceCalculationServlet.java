package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

public class PriceCalculationServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        
        // Get all required parameters
        String busId = request.getParameter("busId");
        String route = request.getParameter("route");
        String date = request.getParameter("date");
        String busType = request.getParameter("busType");
        String fromCity = request.getParameter("fromCity");
        String toCity = request.getParameter("toCity");
        String passengers = request.getParameter("passengers");
        double farePerKm = Double.parseDouble(request.getParameter("farePerKm"));
        
        // Store these in session for booking-manager.jsp
        session.setAttribute("calculatingBusId", busId);
        session.setAttribute("calculatingRoute", route);
        session.setAttribute("calculatingDate", date);
        session.setAttribute("calculatingBusType", busType);
        session.setAttribute("calculatingFromCity", fromCity);
        session.setAttribute("calculatingToCity", toCity);
        session.setAttribute("calculatingPassengers", passengers);
        session.setAttribute("calculatingFarePerKm", farePerKm);
        
        // Calculate estimated distance (this would normally come from a route service)
        double estimatedDistanceKm = 100.0; // Example distance
        double baseFare = farePerKm * estimatedDistanceKm;
        
        // Store calculated price in session
        session.setAttribute("calculatedBaseFare", baseFare);
        session.setAttribute("calculatedDistanceKm", estimatedDistanceKm);
        
        // Redirect to booking manager for final price calculation
        response.sendRedirect(request.getContextPath() + "/jsp/booking-manager.jsp");
    }
}