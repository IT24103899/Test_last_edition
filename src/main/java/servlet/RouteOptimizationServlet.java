package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import optimization.RouteOptimizer;
import optimization.WeatherScheduleAdjuster;
import com.google.gson.Gson;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.Map;

public class RouteOptimizationServlet extends HttpServlet {
    
    private RouteOptimizer routeOptimizer;
    private WeatherScheduleAdjuster weatherAdjuster;
    private Gson gson;
    
    @Override
    public void init() throws ServletException {
        routeOptimizer = new RouteOptimizer();
        weatherAdjuster = new WeatherScheduleAdjuster();
        gson = new Gson();
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        String action = request.getParameter("action");
        
        try {
            if ("optimize".equals(action)) {
                handleRouteOptimization(request, response);
            } else if ("weather".equals(action)) {
                handleWeatherAdjustment(request, response);
            } else {
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                response.getWriter().write("{\"error\":\"Invalid action\"}");
            }
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"error\":\"" + e.getMessage() + "\"}");
        }
    }
    
    private void handleRouteOptimization(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        
        String start = request.getParameter("start");
        String destination = request.getParameter("destination");
        
        System.out.println("Route optimization request: " + start + " -> " + destination);
        
        if (start == null || destination == null) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"error\":\"Start and destination required\"}");
            return;
        }
        
        RouteOptimizer.OptimizedRoute optimizedRoute = routeOptimizer.findOptimalRoute(start, destination);
        
        Map<String, Object> result = new HashMap<>();
        result.put("success", true);
        result.put("path", optimizedRoute.getPath());
        result.put("distance", optimizedRoute.getTotalDistance());
        result.put("estimatedTime", optimizedRoute.getEstimatedTime());
        result.put("route", String.join(" → ", optimizedRoute.getPath()));
        
        response.getWriter().write(gson.toJson(result));
    }
    
    private void handleWeatherAdjustment(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        
        String route = request.getParameter("route");
        String timeStr = request.getParameter("scheduledTime");
        
        System.out.println("Weather adjustment request: " + route + " at " + timeStr);
        
        if (route == null || timeStr == null) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"error\":\"Route and scheduled time required\"}");
            return;
        }
        
        LocalDateTime scheduledTime = LocalDateTime.parse(timeStr);
        WeatherScheduleAdjuster.ScheduleAdjustment adjustment = weatherAdjuster.adjustSchedule(route, scheduledTime);
        
        Map<String, Object> result = new HashMap<>();
        result.put("success", true);
        result.put("originalTime", adjustment.getFormattedOriginalTime());
        result.put("adjustedTime", adjustment.getFormattedAdjustedTime());
        result.put("delayMinutes", adjustment.getDelayMinutes());
        result.put("reasons", adjustment.getReasons());
        result.put("recommendation", adjustment.getRecommendation());
        
        response.getWriter().write(gson.toJson(result));
    }
}