package servlet;

import dao.BusLocationDAO;
import dao.MaintenanceDAO;
import model.BusLocation;
import model.MaintenanceSchedule;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

public class FleetTrackingServlet extends HttpServlet {
    private BusLocationDAO locationDAO = new BusLocationDAO();
    private MaintenanceDAO maintenanceDAO = new MaintenanceDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Get all bus locations
        List<BusLocation> busLocations = locationDAO.getAllBusLocations();
        
        // Get overdue maintenances for alerts
        List<MaintenanceSchedule> overdueMaintenances = maintenanceDAO.getOverdueMaintenances();
        
        request.setAttribute("busLocations", busLocations);
        request.setAttribute("overdueMaintenances", overdueMaintenances);
        
        request.getRequestDispatcher("/jsp/fleet-tracking.jsp").forward(request, response);
    }
}