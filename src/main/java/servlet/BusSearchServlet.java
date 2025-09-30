package servlet;

import dao.BusDAO;
import model.Bus;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

public class BusSearchServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        
        try {
            // Parse JSON request
            StringBuilder sb = new StringBuilder();
            String line;
            while ((line = request.getReader().readLine()) != null) {
                sb.append(line);
            }
            
            String jsonString = sb.toString();
            String fromCity = extractJsonValue(jsonString, "fromCity");
            String toCity = extractJsonValue(jsonString, "toCity");
            String travelDate = extractJsonValue(jsonString, "travelDate");
            
            System.out.println("🔍 Bus search request:");
            System.out.println("  From: " + fromCity);
            System.out.println("  To: " + toCity);
            System.out.println("  Date: " + travelDate);
            
            // Create route string for search
            String route = fromCity + " - " + toCity;
            
            // Search buses using DAO
            BusDAO busDAO = new BusDAO();
            List<Bus> allBuses = busDAO.getAllBuses();
            List<Bus> buses = new java.util.ArrayList<>();
            
            // Filter available buses by route
            for (Bus bus : allBuses) {
                if ("Available".equals(bus.getStatus()) && 
                    bus.getRoute() != null && 
                    bus.getRoute().toLowerCase().contains(fromCity.toLowerCase()) &&
                    bus.getRoute().toLowerCase().contains(toCity.toLowerCase())) {
                    buses.add(bus);
                }
            }
            
            // Build JSON response
            StringBuilder json = new StringBuilder();
            json.append("{\"buses\": [");
            
            boolean first = true;
            for (Bus bus : buses) {
                if (!first) json.append(",");
                first = false;
                
                json.append("{");
                json.append("\"id\": \"").append(bus.getId()).append("\",");
                json.append("\"busName\": \"").append(bus.getBusName()).append("\",");
                json.append("\"route\": \"").append(bus.getRoute()).append("\",");
                json.append("\"departureTime\": \"08:00\",");
                json.append("\"arrivalTime\": \"16:00\",");
                json.append("\"availableSeats\": ").append(bus.getCapacity()).append(",");
                json.append("\"price\": ").append(bus.getFarePerKm() != null ? bus.getFarePerKm() : "0");
                json.append("}");
            }
            
            json.append("]}");
            
            response.getWriter().write(json.toString());
            System.out.println("✅ Bus search completed: " + buses.size() + " buses found");
            
        } catch (Exception e) {
            System.err.println("❌ Search error: " + e.getMessage());
            response.getWriter().write("{\"error\": \"Search failed\", \"buses\": []}");
        }
    }
    
    private String extractJsonValue(String json, String key) {
        try {
            String searchKey = "\"" + key + "\"";
            int keyIndex = json.indexOf(searchKey);
            if (keyIndex == -1) return null;
            
            int colonIndex = json.indexOf(":", keyIndex);
            if (colonIndex == -1) return null;
            
            int startQuote = json.indexOf("\"", colonIndex);
            if (startQuote == -1) return null;
            
            int endQuote = json.indexOf("\"", startQuote + 1);
            if (endQuote == -1) return null;
            
            return json.substring(startQuote + 1, endQuote);
        } catch (Exception e) {
            return null;
        }
    }
}