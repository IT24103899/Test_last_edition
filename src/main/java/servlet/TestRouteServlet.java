package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import optimization.RouteOptimizer;
import java.io.IOException;
import java.io.PrintWriter;

public class TestRouteServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        out.println("<h2>Route Optimization Test</h2>");
        
        try {
            RouteOptimizer optimizer = new RouteOptimizer();
            
            String[][] routes = {
                {"Colombo", "Kandy"},
                {"Colombo", "Galle"},
                {"Colombo", "Negombo"},
                {"Colombo", "Matara"},
                {"Kandy", "Galle"},
                {"Galle", "Matara"}
            };
            
            for (String[] routePair : routes) {
                RouteOptimizer.OptimizedRoute route = optimizer.findOptimalRoute(routePair[0], routePair[1]);
                
                out.println("<div style='border:1px solid #ccc; padding:10px; margin:10px 0;'>");
                out.println("<h4>" + routePair[0] + " → " + routePair[1] + "</h4>");
                out.println("<p><strong>Route:</strong> " + String.join(" → ", route.getPath()) + "</p>");
                out.println("<p><strong>Distance:</strong> " + route.getTotalDistance() + " km</p>");
                out.println("<p><strong>Time:</strong> " + route.getEstimatedTime() + " minutes</p>");
                out.println("</div>");
            }
            
        } catch (Exception e) {
            out.println("<p style='color:red'>Error: " + e.getMessage() + "</p>");
            e.printStackTrace();
        }
    }
}