package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import optimization.WeatherScheduleAdjuster;
import java.io.IOException;
import java.io.PrintWriter;
import java.time.LocalDateTime;

public class TestWeatherServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        out.println("<h2>Weather Schedule Adjustment Test</h2>");
        
        try {
            WeatherScheduleAdjuster adjuster = new WeatherScheduleAdjuster();
            LocalDateTime scheduledTime = LocalDateTime.now().plusHours(2);
            
            String[] routes = {"Colombo-Kandy", "Colombo-Galle", "Kandy-Galle", "Galle-Matara"};
            
            for (String route : routes) {
                WeatherScheduleAdjuster.ScheduleAdjustment adjustment = 
                    adjuster.adjustSchedule(route, scheduledTime);
                
                out.println("<div style='border:1px solid #ccc; padding:10px; margin:10px 0;'>");
                out.println("<h4>Route: " + route + "</h4>");
                out.println("<p><strong>Original Time:</strong> " + adjustment.getFormattedOriginalTime() + "</p>");
                out.println("<p><strong>Adjusted Time:</strong> " + adjustment.getFormattedAdjustedTime() + "</p>");
                out.println("<p><strong>Delay:</strong> " + adjustment.getDelayMinutes() + " minutes</p>");
                out.println("<p><strong>Reasons:</strong> " + String.join(", ", adjustment.getReasons()) + "</p>");
                out.println("<p><strong>Recommendation:</strong> " + adjustment.getRecommendation() + "</p>");
                out.println("</div>");
            }
            
            out.println("<hr><h3>Current Weather Conditions:</h3>");
            String[] cities = {"Colombo", "Kandy", "Galle", "Negombo", "Matara"};
            for (String city : cities) {
                WeatherScheduleAdjuster.WeatherCondition weather = adjuster.getWeatherForCity(city);
                if (weather != null) {
                    out.println("<p><strong>" + city + ":</strong> " + weather.getCondition() + 
                               " (" + weather.getTemperature() + "°C, Humidity: " + weather.getHumidity() + 
                               "%, Visibility: " + weather.getVisibility() + "km)</p>");
                }
            }
            
        } catch (Exception e) {
            out.println("<p style='color:red'>Error: " + e.getMessage() + "</p>");
            e.printStackTrace();
        }
    }
}