package servlet;

import dao.BusDAO;
import model.Bus;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

public class BusInfoServlet extends HttpServlet {
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String userRole = (String) session.getAttribute("userRole");
        
        // Check if user is logged in and is admin
        if (session.getAttribute("loggedInUser") == null || !"admin".equals(userRole)) {
            response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
            return;
        }
        
        try {
            // Load buses from database
            BusDAO busDAO = new BusDAO();
            List<Bus> buses = busDAO.getAllBuses();
            
            // Set buses as request attribute
            request.setAttribute("buses", buses);
            
            // Forward to JSP
            request.getRequestDispatcher("/jsp/bus-info.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error loading bus information");
        }
    }
}