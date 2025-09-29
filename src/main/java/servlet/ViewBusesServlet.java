package servlet;

import dao.BusDAO;
import model.Bus;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

public class ViewBusesServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        try {
            BusDAO busDAO = new BusDAO();
            List<Bus> buses = busDAO.getAllBuses();
            int[] statusCounts = busDAO.getBusStatusCounts();
            
            request.setAttribute("buses", buses);
            request.setAttribute("totalBuses", statusCounts[0]);
            request.setAttribute("availableBuses", statusCounts[1]);
            request.setAttribute("maintenanceBuses", statusCounts[2]);
            request.setAttribute("inactiveBuses", statusCounts[3]);
            
            response.sendRedirect(request.getContextPath() + "/jsp/bus-info.jsp");
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/jsp/bus-info.jsp?error=Unable to load buses");
        }
    }
}