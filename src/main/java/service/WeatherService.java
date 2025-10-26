package service;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.HashMap;
import java.util.Map;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;

public class WeatherService {
    
    private static final String API_KEY = "demo_key"; // Replace with actual API key
    private static final String BASE_URL = "http://api.openweathermap.org/data/2.5/weather";
    
    public Map<String, Object> getWeatherForCity(String city) {
        Map<String, Object> weather = new HashMap<>();
        
        try {
            // Simulate API call for demo (replace with real API)
            weather = getSimulatedWeather(city);
            
        } catch (Exception e) {
            // Fallback to simulated data
            weather = getSimulatedWeather(city);
        }
        
        return weather;
    }
    
    private Map<String, Object> getSimulatedWeather(String city) {
        Map<String, Object> weather = new HashMap<>();
        
        switch (city.toLowerCase()) {
            case "colombo":
                weather.put("condition", "Rainy");
                weather.put("temperature", 28);
                weather.put("humidity", 85);
                weather.put("visibility", 15);
                weather.put("delay", 15);
                break;
            case "kandy":
                weather.put("condition", "Foggy");
                weather.put("temperature", 22);
                weather.put("humidity", 90);
                weather.put("visibility", 8);
                weather.put("delay", 20);
                break;
            case "galle":
                weather.put("condition", "Clear");
                weather.put("temperature", 30);
                weather.put("humidity", 70);
                weather.put("visibility", 25);
                weather.put("delay", 0);
                break;
            case "negombo":
                weather.put("condition", "Cloudy");
                weather.put("temperature", 29);
                weather.put("humidity", 75);
                weather.put("visibility", 20);
                weather.put("delay", 5);
                break;
            case "matara":
                weather.put("condition", "Windy");
                weather.put("temperature", 31);
                weather.put("humidity", 65);
                weather.put("visibility", 18);
                weather.put("delay", 8);
                break;
            default:
                weather.put("condition", "Clear");
                weather.put("temperature", 27);
                weather.put("humidity", 70);
                weather.put("visibility", 20);
                weather.put("delay", 0);
        }
        
        return weather;
    }
}