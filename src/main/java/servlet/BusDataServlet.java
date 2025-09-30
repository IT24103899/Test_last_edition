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

public class BusDataServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();

        try {
            System.out.println("ℹ️ BusDataServlet: Starting to fetch bus data...");
            BusDAO busDAO = new BusDAO();
            List<Bus> buses = busDAO.getAllBuses();
            System.out.println("ℹ️ Found " + buses.size() + " buses in database");
            int[] counts = busDAO.getBusStatusCounts();
            System.out.println("ℹ️ Bus counts: total=" + counts[0] + ", available=" + counts[1] + ", maintenance=" + counts[2] + ", inactive=" + counts[3]);

            out.println("{");
            out.println("\"buses\": [");
            for (int i = 0; i < buses.size(); i++) {
                Bus bus = buses.get(i);
                out.println("{");
                out.println("\"id\": " + bus.getId() + ",");

                // Handle bus ID/Number
                String busId = bus.getBusId();
                if (busId == null || busId.trim().isEmpty()) {
                    busId = "BUS-" + String.format("%03d", bus.getId());
                }
                out.println("\"busId\": \"" + busId + "\",");
                out.println("\"busNumber\": \"" + busId + "\",");

                // Handle model
                String model = bus.getModel();
                if (model == null || model.trim().isEmpty()) {
                    model = "Standard Bus";
                }
                out.println("\"model\": \"" + model + "\",");

                // Handle capacity
                int capacity = bus.getCapacity();
                if (capacity <= 0) {
                    capacity = 40; // Default capacity
                }
                out.println("\"capacity\": " + capacity + ",");

                out.println("\"busType\": \"Standard\",");

                // Handle status
                String status = bus.getStatus();
                if (status == null || status.trim().isEmpty()) {
                    status = "available";
                }
                out.println("\"status\": \"" + status + "\",");

                // Handle route
                String route = bus.getRoute();
                if (route == null || route.trim().isEmpty()) {
                    route = "Route not assigned";
                }
                out.println("\"route\": \"" + route + "\",");

                out.println("\"driverName\": \"Not assigned\",");
                out.println("\"driverPhone\": \"\",");
                out.println("\"farePerKm\": \"0\",");
                out.println("\"registrationNumber\": \"\",");
                out.println("\"yearOfManufacture\": 0");
                out.print("}");
                if (i < buses.size() - 1) out.println(",");
            }
            out.println("],");
            out.println("\"counts\": {");
            out.println("\"total\": " + counts[0] + ",");
            out.println("\"available\": " + counts[1] + ",");
            out.println("\"maintenance\": " + counts[2] + ",");
            out.println("\"inactive\": " + counts[3]);
            out.println("}}");

            System.out.println("✅ Bus data sent successfully");

        } catch (Exception e) {
            System.err.println("❌ Error in BusDataServlet: " + e.getMessage());
            e.printStackTrace();
            out.println("{\"error\": \"" + e.getMessage() + "\", \"buses\": [], \"counts\": {\"total\": 0, \"available\": 0, \"maintenance\": 0, \"inactive\": 0}}");
        }
    }
}