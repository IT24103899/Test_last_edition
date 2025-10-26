package servlet;

import dao.BusLocationDAO;
import model.BusLocation;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Timestamp;

public class BusLocationUpdateServlet extends HttpServlet {
    private BusLocationDAO locationDAO = new BusLocationDAO();
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String busNumber = request.getParameter("busNumber");
        String latStr = request.getParameter("latitude");
        String lngStr = request.getParameter("longitude");
        String speedStr = request.getParameter("speed");
        String direction = request.getParameter("direction");
        String status = request.getParameter("status");
        String route = request.getParameter("route");
        
        try {
            double latitude = Double.parseDouble(latStr);
            double longitude = Double.parseDouble(lngStr);
            double speed = speedStr != null ? Double.parseDouble(speedStr) : 0.0;
            
            BusLocation location = new BusLocation();
            location.setBusNumber(busNumber);
            location.setLatitude(latitude);
            location.setLongitude(longitude);
            location.setSpeed(speed);
            location.setDirection(direction != null ? direction : "Unknown");
            location.setStatus(status != null ? status : "Active");
            location.setCurrentRoute(route);
            location.setLastUpdate(new Timestamp(System.currentTimeMillis()));
            
            boolean success = locationDAO.updateBusLocation(location);
            
            response.setContentType("application/json");
            if (success) {
                response.getWriter().write("{\"success\": true, \"message\": \"Location updated\"}");
                System.out.println("📍 Bus location updated: " + busNumber + " at " + latitude + "," + longitude);
            } else {
                response.getWriter().write("{\"success\": false, \"message\": \"Failed to update location\"}");
            }
            
        } catch (NumberFormatException e) {
            response.setContentType("application/json");
            response.getWriter().write("{\"success\": false, \"message\": \"Invalid coordinates\"}");
        }
    }
}