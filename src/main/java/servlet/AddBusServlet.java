package servlet;

import dao.BusDAO;
import model.Bus;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.annotation.WebServlet;
import java.sql.SQLException;

@WebServlet("/add-bus")
public class AddBusServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        try {
            String busId = request.getParameter("busId");
            String busName = request.getParameter("busName");
            String busNumber = request.getParameter("busNumber");
            String model = request.getParameter("model");
            String capacityStr = request.getParameter("capacity");
            String status = request.getParameter("status");
            String route = request.getParameter("route");
            
            System.out.println("🔍 DEBUG - Received parameters:");
            System.out.println("  busId: " + busId);
            System.out.println("  busName: " + busName);
            System.out.println("  busNumber: " + busNumber);
            System.out.println("  model: " + model);
            System.out.println("  capacity: " + capacityStr);
            System.out.println("  status: " + status);
            System.out.println("  route: " + route);
            
            // Validation with all required fields
            if (busId == null || busId.trim().isEmpty() || 
                busName == null || busName.trim().isEmpty() ||
                busNumber == null || busNumber.trim().isEmpty() ||
                model == null || model.trim().isEmpty() || 
                capacityStr == null || capacityStr.trim().isEmpty() || 
                status == null || status.trim().isEmpty()) {
                System.out.println("❌ Validation failed - missing required fields");
                out.println("{\"success\": false, \"message\": \"Missing required fields: busId, busName, busNumber, model, capacity, status\"}");
                return;
            }
            
            int capacity = Integer.parseInt(capacityStr);
            
            Bus bus = new Bus();
            bus.setBusId(busId);
            bus.setBusName(busName);
            bus.setBusNumber(busNumber);
            bus.setModel(model);
            bus.setCapacity(capacity);
            bus.setStatus(status);
            bus.setRoute(route);
            
            System.out.println("🚌 DEBUG - Bus object created:");
            System.out.println("  getBusId(): " + bus.getBusId());
            System.out.println("  getBusName(): " + bus.getBusName());
            System.out.println("  getBusNumber(): " + bus.getBusNumber());
            System.out.println("  getModel(): " + bus.getModel());
            System.out.println("  getCapacity(): " + bus.getCapacity());
            System.out.println("  getStatus(): " + bus.getStatus());
            System.out.println("  getRoute(): " + bus.getRoute());
            
            BusDAO busDAO = new BusDAO();
            System.out.println("📝 Calling BusDAO.addBus()...");
            boolean success = busDAO.addBus(bus);
            System.out.println("✅ BusDAO.addBus() returned: " + success);
            
            if (success) {
                System.out.println("🎉 Bus added successfully to database!");
                out.println("{\"success\": true, \"message\": \"Bus added successfully\"}");
            } else {
                System.out.println("❌ BusDAO.addBus() returned false - no rows affected");
                out.println("{\"success\": false, \"message\": \"Failed to add bus - no rows affected\"}");
            }
            
        } catch (NumberFormatException e) {
            System.err.println("❌ Number format error: " + e.getMessage());
            out.println("{\"success\": false, \"message\": \"Invalid capacity format\"}");
        } catch (SQLException e) {
            System.err.println("❌ SQL Error: " + e.getMessage());
            e.printStackTrace();
            out.println("{\"success\": false, \"message\": \"Database error: " + e.getMessage() + "\"}");
        } catch (Exception e) {
            System.err.println("❌ Unexpected error: " + e.getMessage());
            e.printStackTrace();
            out.println("{\"success\": false, \"message\": \"Unexpected error: " + e.getMessage() + "\"}");
        }
    }
}