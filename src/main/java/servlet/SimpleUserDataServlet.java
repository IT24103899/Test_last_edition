package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

public class SimpleUserDataServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        // Simple hardcoded JSON response
        String json = "{"
            + "\"users\": ["
            + "{"
            + "\"id\": 1,"
            + "\"fullName\": \"Bharana Mihijaya\","
            + "\"username\": \"bharana\","
            + "\"email\": \"bharana@test.com\","
            + "\"role\": \"admin\","
            + "\"createdAt\": \"2024-01-01\""
            + "},"
            + "{"
            + "\"id\": 2,"
            + "\"fullName\": \"John Doe\","
            + "\"username\": \"john\","
            + "\"email\": \"john@test.com\","
            + "\"role\": \"passenger\","
            + "\"createdAt\": \"2024-01-02\""
            + "}"
            + "]"
            + "}";
        
        out.print(json);
    }
}