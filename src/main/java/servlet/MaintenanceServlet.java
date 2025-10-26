package servlet;

import dao.MaintenanceDAO;
import model.MaintenanceSchedule;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Date;

public class MaintenanceServlet extends HttpServlet {
    private MaintenanceDAO maintenanceDAO = new MaintenanceDAO();
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        
        if ("schedule".equals(action)) {
            String busNumber = request.getParameter("busNumber");
            String maintenanceType = request.getParameter("maintenanceType");
            Date scheduledDate = Date.valueOf(request.getParameter("scheduledDate"));
            String technician = request.getParameter("technician");
            String notes = request.getParameter("notes");
            
            MaintenanceSchedule schedule = new MaintenanceSchedule();
            schedule.setBusNumber(busNumber);
            schedule.setMaintenanceType(maintenanceType);
            schedule.setScheduledDate(scheduledDate);
            schedule.setAssignedTechnician(technician);
            schedule.setNotes(notes);
            
            boolean success = maintenanceDAO.scheduleMaintenance(schedule);
            
            response.setContentType("application/json");
            response.getWriter().write("{\"success\": " + success + "}");
            
        } else if ("update".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            String status = request.getParameter("status");
            
            boolean success = maintenanceDAO.updateMaintenanceStatus(id, status);
            
            response.setContentType("application/json");
            response.getWriter().write("{\"success\": " + success + "}");
        }
    }
}