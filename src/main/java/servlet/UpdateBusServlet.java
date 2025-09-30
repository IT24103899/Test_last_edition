package servlet;

import dao.BusDAO;
import model.Bus;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.math.BigDecimal;

public class UpdateBusServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        try {
            String busIdParam = request.getParameter("busId");
            System.out.println("Received busId: " + busIdParam);
            
            if (busIdParam == null || busIdParam.trim().isEmpty()) {
                out.print("{\"success\":false,\"error\":\"Bus ID is required\"}");
                return;
            }
            
            int busId = Integer.parseInt(busIdParam);
            
            BusDAO busDAO = new BusDAO();
            Bus bus = busDAO.getBusById(busId);
            
            if (bus != null) {
                String busNumber = request.getParameter("busNumber");
                String model = request.getParameter("model");
                String capacityStr = request.getParameter("capacity");
                String status = request.getParameter("status");
                String route = request.getParameter("route");
                
                System.out.println("Updating bus - ID: " + busId + ", Number: " + busNumber + ", Model: " + model);
                
                if (busNumber != null) {
                    bus.setBusId(busNumber);
                    bus.setBusNumber(busNumber);
                }
                if (model != null) bus.setModel(model);
                if (capacityStr != null && !capacityStr.trim().isEmpty()) {
                    bus.setCapacity(Integer.parseInt(capacityStr));
                }
                if (status != null) bus.setStatus(status);
                if (route != null) bus.setRoute(route);
                
                busDAO.updateBus(bus);
                
                out.print("{\"success\":true,\"message\":\"Bus updated successfully\"}");
            } else {
                out.print("{\"success\":false,\"error\":\"Bus not found with ID: " + busId + "\"}");
            }
            
        } catch (NumberFormatException e) {
            e.printStackTrace();
            out.print("{\"success\":false,\"error\":\"Invalid number format: " + e.getMessage() + "\"}");
        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"success\":false,\"error\":\"Database error: " + e.getMessage() + "\"}");
        }
    }
}