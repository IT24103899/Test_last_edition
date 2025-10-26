package optimization;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;

public class WeatherScheduleAdjuster {
    
    private Map<String, WeatherCondition> currentWeather;
    
    public WeatherScheduleAdjuster() {
        initializeWeatherData();
    }
    
    private void initializeWeatherData() {
        currentWeather = new HashMap<>();
        // Simulate current weather conditions for Sri Lankan cities
        currentWeather.put("Colombo", new WeatherCondition("Rainy", 28, 85, 15));
        currentWeather.put("Kandy", new WeatherCondition("Foggy", 22, 90, 8));
        currentWeather.put("Galle", new WeatherCondition("Clear", 30, 70, 25));
        currentWeather.put("Negombo", new WeatherCondition("Cloudy", 29, 75, 20));
        currentWeather.put("Matara", new WeatherCondition("Windy", 31, 65, 18));
    }
    
    public ScheduleAdjustment adjustSchedule(String route, LocalDateTime originalTime) {
        String[] cities = route.split("-");
        int totalDelay = 0;
        List<String> adjustmentReasons = new ArrayList<>();
        
        for (String city : cities) {
            WeatherCondition weather = currentWeather.get(city.trim());
            if (weather != null) {
                int delay = calculateWeatherDelay(weather);
                totalDelay += delay;
                
                if (delay > 0) {
                    adjustmentReasons.add(city + ": " + weather.getCondition() + " (+" + delay + " min)");
                }
            }
        }
        
        LocalDateTime adjustedTime = originalTime.plusMinutes(totalDelay);
        String recommendation = generateRecommendation(totalDelay, adjustmentReasons);
        
        return new ScheduleAdjustment(originalTime, adjustedTime, totalDelay, adjustmentReasons, recommendation);
    }
    
    private int calculateWeatherDelay(WeatherCondition weather) {
        switch (weather.getCondition().toLowerCase()) {
            case "rainy":
                return weather.getHumidity() > 80 ? 15 : 10;
            case "foggy":
                return weather.getVisibility() < 10 ? 20 : 10;
            case "windy":
                return weather.getVisibility() < 20 ? 8 : 0;
            case "stormy":
                return 30;
            case "clear":
            case "sunny":
                return 0;
            default:
                return 5; // Default for cloudy/overcast
        }
    }
    
    private String generateRecommendation(int totalDelay, List<String> reasons) {
        if (totalDelay == 0) {
            return "No schedule adjustment needed. Weather conditions are favorable.";
        } else if (totalDelay <= 10) {
            return "Minor delay expected. Inform passengers of slight schedule change.";
        } else if (totalDelay <= 20) {
            return "Moderate delay. Consider alternative routes or extra safety measures.";
        } else {
            return "Significant delay expected. Consider postponing or using alternative transportation.";
        }
    }
    
    public WeatherCondition getWeatherForCity(String city) {
        return currentWeather.get(city);
    }
    
    public void updateWeather(String city, String condition, int temperature, int humidity, int visibility) {
        currentWeather.put(city, new WeatherCondition(condition, temperature, humidity, visibility));
    }
    
    public static class WeatherCondition {
        private String condition;
        private int temperature;
        private int humidity;
        private int visibility;
        
        public WeatherCondition(String condition, int temperature, int humidity, int visibility) {
            this.condition = condition;
            this.temperature = temperature;
            this.humidity = humidity;
            this.visibility = visibility;
        }
        
        public String getCondition() { return condition; }
        public int getTemperature() { return temperature; }
        public int getHumidity() { return humidity; }
        public int getVisibility() { return visibility; }
    }
    
    public static class ScheduleAdjustment {
        private LocalDateTime originalTime;
        private LocalDateTime adjustedTime;
        private int delayMinutes;
        private List<String> reasons;
        private String recommendation;
        
        public ScheduleAdjustment(LocalDateTime originalTime, LocalDateTime adjustedTime, 
                                int delayMinutes, List<String> reasons, String recommendation) {
            this.originalTime = originalTime;
            this.adjustedTime = adjustedTime;
            this.delayMinutes = delayMinutes;
            this.reasons = reasons;
            this.recommendation = recommendation;
        }
        
        public LocalDateTime getOriginalTime() { return originalTime; }
        public LocalDateTime getAdjustedTime() { return adjustedTime; }
        public int getDelayMinutes() { return delayMinutes; }
        public List<String> getReasons() { return reasons; }
        public String getRecommendation() { return recommendation; }
        
        public String getFormattedOriginalTime() {
            return originalTime.format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm"));
        }
        
        public String getFormattedAdjustedTime() {
            return adjustedTime.format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm"));
        }
    }
}