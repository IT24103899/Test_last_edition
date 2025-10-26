package servlet;

import dao.BusDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

public class DeleteBusServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        try {
            String busId = request.getParameter("busId");
            if (busId == null || busId.trim().isEmpty()) {
                throw new IllegalArgumentException("Bus ID is required");
            }
            
            BusDAO busDAO = new BusDAO();
            busDAO.deleteBus(busId);
            
            out.print("{\"success\":true,\"message\":\"Bus deleted successfully\"}");
            
        } catch (NumberFormatException e) {
            out.print("{\"success\":false,\"error\":\"Invalid bus ID\"}");
        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"success\":false,\"error\":\"Failed to delete bus\"}");
        }
    }
}