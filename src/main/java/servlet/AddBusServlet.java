package servlet;

import dao.BusDAO;
import model.Bus;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

public class AddBusServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        try {
            String busId = request.getParameter("busId");
            String model = request.getParameter("model");
            String capacityStr = request.getParameter("capacity");
            String status = request.getParameter("status");
            String route = request.getParameter("route");
            
            System.out.println("Received parameters:");
            System.out.println("busId: " + busId);
            System.out.println("model: " + model);
            System.out.println("capacity: " + capacityStr);
            System.out.println("status: " + status);
            System.out.println("route: " + route);
            
            if (busId == null || busId.trim().isEmpty() || 
                model == null || model.trim().isEmpty() || 
                capacityStr == null || capacityStr.trim().isEmpty() || 
                status == null || status.trim().isEmpty()) {
                out.println("{\"success\": false, \"message\": \"Missing required fields: busId, model, capacity, status\"}");
                return;
            }
            
            int capacity = Integer.parseInt(capacityStr);
            
            Bus bus = new Bus();
            bus.setBusId(busId);
            bus.setModel(model);
            bus.setCapacity(capacity);
            bus.setStatus(status);
            bus.setRoute(route);
            
            BusDAO busDAO = new BusDAO();
            boolean success = busDAO.addBus(bus);
            
            if (success) {
                out.println("{\"success\": true, \"message\": \"Bus added successfully\"}");
            } else {
                out.println("{\"success\": false, \"message\": \"Failed to add bus\"}");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            out.println("{\"success\": false, \"message\": \"Error: " + e.getMessage() + "\"}");
        }
    }
}