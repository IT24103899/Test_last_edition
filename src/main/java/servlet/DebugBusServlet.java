package servlet;

import dao.BusDAO;
import model.Bus;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

public class DebugBusServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        out.println("<h1>Debug Bus Data</h1>");
        
        try {
            BusDAO busDAO = new BusDAO();
            List<Bus> buses = busDAO.getAllBuses();
            
            out.println("<p>Found " + buses.size() + " buses</p>");
            
            for (Bus bus : buses) {
                out.println("<div style='border:1px solid #ccc; margin:10px; padding:10px;'>");
                out.println("<p>ID: " + bus.getId() + "</p>");
                out.println("<p>Bus ID: " + bus.getBusId() + "</p>");
                out.println("<p>Model: " + bus.getModel() + "</p>");
                out.println("<p>Capacity: " + bus.getCapacity() + "</p>");
                out.println("<p>Status: " + bus.getStatus() + "</p>");
                out.println("<p>Route: " + bus.getRoute() + "</p>");
                out.println("</div>");
            }
            
        } catch (Exception e) {
            out.println("<p style='color:red'>Error: " + e.getMessage() + "</p>");
            e.printStackTrace(out);
        }
    }
}