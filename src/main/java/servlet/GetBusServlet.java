package servlet;

import dao.BusDAO;
import model.Bus;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

public class GetBusServlet extends HttpServlet {
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        try {
            String pathInfo = request.getPathInfo();
            if (pathInfo == null || pathInfo.length() <= 1) {
                out.print("{\"error\":\"Bus ID is required\"}");
                return;
            }
            
            int busId = Integer.parseInt(pathInfo.substring(1));
            
            BusDAO busDAO = new BusDAO();
            Bus bus = busDAO.getBusById(busId);
            
            if (bus != null) {
                out.print("{");
                out.print("\"id\":" + bus.getId() + ",");
                out.print("\"busNumber\":\"" + (bus.getBusNumber() != null ? bus.getBusNumber() : "") + "\",");
                out.print("\"busName\":\"" + (bus.getBusName() != null ? bus.getBusName() : "") + "\",");
                out.print("\"capacity\":" + bus.getCapacity() + ",");
                out.print("\"busType\":\"" + (bus.getBusType() != null ? bus.getBusType() : "") + "\",");
                out.print("\"status\":\"" + (bus.getStatus() != null ? bus.getStatus() : "") + "\",");
                out.print("\"route\":\"" + (bus.getRoute() != null ? bus.getRoute() : "") + "\",");
                out.print("\"driverName\":\"" + (bus.getDriverName() != null ? bus.getDriverName() : "") + "\",");
                out.print("\"driverPhone\":\"" + (bus.getDriverPhone() != null ? bus.getDriverPhone() : "") + "\",");
                out.print("\"farePerKm\":" + (bus.getFarePerKm() != null ? bus.getFarePerKm() : "0") + ",");
                out.print("\"model\":\"" + (bus.getModel() != null ? bus.getModel() : "") + "\",");
                out.print("\"registrationNumber\":\"" + (bus.getRegistrationNumber() != null ? bus.getRegistrationNumber() : "") + "\",");
                out.print("\"yearOfManufacture\":" + bus.getYearOfManufacture());
                out.print("}");
            } else {
                out.print("{\"error\":\"Bus not found\"}");
            }
            
        } catch (NumberFormatException e) {
            out.print("{\"error\":\"Invalid bus ID\"}");
        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"error\":\"Failed to retrieve bus details\"}");
        }
    }
}