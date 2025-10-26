package servlet;

import dao.BusLocationDAO;
import model.BusLocation;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

public class UpdateLocationServlet extends HttpServlet {
    private BusLocationDAO locationDAO = new BusLocationDAO();
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String busNumber = request.getParameter("busNumber");
        double latitude = Double.parseDouble(request.getParameter("latitude"));
        double longitude = Double.parseDouble(request.getParameter("longitude"));
        double speed = Double.parseDouble(request.getParameter("speed"));
        String direction = request.getParameter("direction");
        String status = request.getParameter("status");
        
        BusLocation location = new BusLocation();
        location.setBusNumber(busNumber);
        location.setLatitude(latitude);
        location.setLongitude(longitude);
        location.setSpeed(speed);
        location.setDirection(direction);
        location.setStatus(status);
        
        boolean success = locationDAO.updateBusLocation(location);
        
        response.setContentType("application/json");
        response.getWriter().write("{\"success\": " + success + "}");
    }
}