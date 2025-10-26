package service;

import dao.BookingDAO;

import java.sql.Date;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class PricingService {
    private static final double BASE_PRICE = 50.0;
    private static final double PEAK_MULTIPLIER = 1.5;
    private static final double HIGH_DEMAND_MULTIPLIER = 1.3;
    
    public static double calculateDynamicPrice(int routeId, String travelDate, int requestedSeats) {
        double price = BASE_PRICE;
        
        // Peak hours pricing (6-9 AM, 5-8 PM)
        if (isPeakHour(travelDate)) {
            price *= PEAK_MULTIPLIER;
        }
        
        // High demand pricing based on seat availability
        try {
            int availableSeats = getAvailableSeats(routeId, travelDate);
            if (availableSeats <= 10) {
                price *= HIGH_DEMAND_MULTIPLIER;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return Math.round(price * 100.0) / 100.0;
    }
    
    private static boolean isPeakHour(String travelDate) {
        try {
            LocalDateTime dateTime = LocalDateTime.parse(travelDate, DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm"));
            int hour = dateTime.getHour();
            return (hour >= 6 && hour <= 9) || (hour >= 17 && hour <= 20);
        } catch (Exception e) {
            return false;
        }
    }
    
    private static int getAvailableSeats(int routeId, String travelDate) throws SQLException {
        BookingDAO bookingDAO = new BookingDAO();
        String route = "Route " + routeId;
        return bookingDAO.getAvailableSeats(route, Date.valueOf(travelDate.split(" ")[0]));
    }
}