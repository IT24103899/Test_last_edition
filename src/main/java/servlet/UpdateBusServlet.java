package servlet;

import dao.BusDAO;
import model.Bus;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

public class UpdateBusServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        try {
            String busId = request.getParameter("busId"); // Keep as string
            System.out.println("🔧 Received busId: " + busId);
            
            if (busId == null || busId.trim().isEmpty()) {
                out.print("{\"success\":false,\"error\":\"Bus ID is required\"}");
                return;
            }
            
            BusDAO busDAO = new BusDAO();
            Bus bus = busDAO.getBusById(busId); // Use string bus_id
            
            if (bus != null) {
                String busNumber = request.getParameter("busNumber");
                String busName = request.getParameter("busName");
                String model = request.getParameter("model");
                String capacityStr = request.getParameter("capacity");
                String status = request.getParameter("status");
                String route = request.getParameter("route");
                
                System.out.println("🔄 Updating bus - ID: " + busId);
                System.out.println("   New busNumber: " + busNumber);
                System.out.println("   New model: " + model);
                
                // Update fields - DO NOT change busId
                if (busNumber != null && !busNumber.trim().isEmpty()) {
                    bus.setBusNumber(busNumber); // Only update bus_number
                }
                if (busName != null && !busName.trim().isEmpty()) {
                    bus.setBusName(busName);
                }
                if (model != null && !model.trim().isEmpty()) {
                    bus.setModel(model);
                }
                if (capacityStr != null && !capacityStr.trim().isEmpty()) {
                    bus.setCapacity(Integer.parseInt(capacityStr));
                }
                if (status != null && !status.trim().isEmpty()) {
                    bus.setStatus(status.toLowerCase());
                }
                if (route != null) {
                    bus.setRoute(route);
                }
                
                busDAO.updateBus(bus);
                System.out.println("✅ Bus updated successfully");
                
                out.print("{\"success\":true,\"message\":\"Bus updated successfully\"}");
            } else {
                System.out.println("❌ Bus not found with ID: " + busId);
                out.print("{\"success\":false,\"error\":\"Bus not found with ID: " + busId + "\"}");
            }
            
        } catch (Exception e) {
            System.err.println("❌ Error in UpdateBusServlet: " + e.getMessage());
            e.printStackTrace();
            out.print("{\"success\":false,\"error\":\"System error: " + e.getMessage() + "\"}");
        }
    }
}