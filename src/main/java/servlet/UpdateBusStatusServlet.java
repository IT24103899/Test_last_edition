package servlet;

import dao.BusDAO;
import model.Bus;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

public class UpdateBusStatusServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        try {
            String busId = request.getParameter("busId");
            String newStatus = request.getParameter("status");
            
            if (busId == null || busId.trim().isEmpty()) {
                throw new IllegalArgumentException("Bus ID is required");
            }
            
            BusDAO busDAO = new BusDAO();
            Bus bus = busDAO.getBusById(busId);
            
            if (bus != null) {
                bus.setStatus(newStatus);
                busDAO.updateBus(bus);
                
                out.print("{\"success\":true,\"message\":\"Bus status updated successfully\"}");
            } else {
                out.print("{\"success\":false,\"error\":\"Bus not found\"}");
            }
            
        } catch (IllegalArgumentException e) {
            out.print("{\"success\":false,\"error\":\"" + e.getMessage() + "\"}");
        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"success\":false,\"error\":\"Failed to update bus status\"}");
        }
    }
}