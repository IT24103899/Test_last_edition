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
            int busId = Integer.parseInt(request.getParameter("busId"));
            String newStatus = request.getParameter("status");
            
            BusDAO busDAO = new BusDAO();
            Bus bus = busDAO.getBusById(busId);
            
            if (bus != null) {
                bus.setStatus(newStatus);
                busDAO.updateBus(bus);
                
                out.print("{\"success\":true,\"message\":\"Bus status updated successfully\"}");
            } else {
                out.print("{\"success\":false,\"error\":\"Bus not found\"}");
            }
            
        } catch (NumberFormatException e) {
            out.print("{\"success\":false,\"error\":\"Invalid bus ID\"}");
        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"success\":false,\"error\":\"Failed to update bus status\"}");
        }
    }
}