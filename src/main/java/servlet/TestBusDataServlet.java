package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

public class TestBusDataServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        // Return dummy data for testing
        out.println("{");
        out.println("\"buses\": [");
        out.println("{");
        out.println("\"id\": 1,");
        out.println("\"busNumber\": \"SL-001\",");
        out.println("\"busName\": \"Express Colombo\",");
        out.println("\"model\": \"Volvo B9R\",");
        out.println("\"capacity\": 45,");
        out.println("\"busType\": \"AC\",");
        out.println("\"status\": \"Available\",");
        out.println("\"route\": \"Colombo - Kandy\",");
        out.println("\"driverName\": \"Kamal Silva\",");
        out.println("\"driverPhone\": \"0771234567\",");
        out.println("\"farePerKm\": 25.00,");
        out.println("\"registrationNumber\": \"CAB-1001\",");
        out.println("\"yearOfManufacture\": 2020");
        out.println("},");
        out.println("{");
        out.println("\"id\": 2,");
        out.println("\"busNumber\": \"SL-002\",");
        out.println("\"busName\": \"Highway Express\",");
        out.println("\"model\": \"Mercedes Benz\",");
        out.println("\"capacity\": 50,");
        out.println("\"busType\": \"AC Sleeper\",");
        out.println("\"status\": \"Available\",");
        out.println("\"route\": \"Colombo - Galle\",");
        out.println("\"driverName\": \"Nimal Perera\",");
        out.println("\"driverPhone\": \"0772345678\",");
        out.println("\"farePerKm\": 30.00,");
        out.println("\"registrationNumber\": \"CAB-1002\",");
        out.println("\"yearOfManufacture\": 2021");
        out.println("}");
        out.println("],");
        out.println("\"counts\": {");
        out.println("\"total\": 2,");
        out.println("\"available\": 2,");
        out.println("\"maintenance\": 0,");
        out.println("\"inactive\": 0");
        out.println("}}");
    }
}