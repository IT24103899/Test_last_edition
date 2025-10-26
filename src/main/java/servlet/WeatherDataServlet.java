package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import service.WeatherService;
import com.google.gson.Gson;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

public class WeatherDataServlet extends HttpServlet {
    
    private WeatherService weatherService;
    private Gson gson;
    
    @Override
    public void init() throws ServletException {
        weatherService = new WeatherService();
        gson = new Gson();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        String route = request.getParameter("route");
        
        if (route == null || route.isEmpty()) {
            response.getWriter().write("{\"error\":\"Route parameter required\"}");
            return;
        }
        
        try {
            String[] cities = route.split("-");
            Map<String, Object> result = new HashMap<>();
            Map<String, Object> weatherData = new HashMap<>();
            int totalDelay = 0;
            
            for (String city : cities) {
                Map<String, Object> cityWeather = weatherService.getWeatherForCity(city.trim());
                weatherData.put(city.trim(), cityWeather);
                totalDelay += (Integer) cityWeather.get("delay");
            }
            
            result.put("success", true);
            result.put("weather", weatherData);
            result.put("totalDelay", totalDelay);
            result.put("recommendation", getRecommendation(totalDelay));
            
            response.getWriter().write(gson.toJson(result));
            
        } catch (Exception e) {
            response.getWriter().write("{\"error\":\"" + e.getMessage() + "\"}");
        }
    }
    
    private String getRecommendation(int totalDelay) {
        if (totalDelay == 0) {
            return "Perfect weather conditions! No delays expected.";
        } else if (totalDelay <= 10) {
            return "Minor weather impact. Slight delays possible.";
        } else if (totalDelay <= 20) {
            return "Moderate weather conditions. Plan for delays.";
        } else {
            return "Severe weather conditions. Consider postponing travel.";
        }
    }
}