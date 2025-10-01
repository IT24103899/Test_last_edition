package dao;

import model.Booking;
import Util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BookingDAO {
    
    public boolean createBooking(Booking booking) {
        String sql = "INSERT INTO booked (username, bus_id, route, travel_date, passengers, seat_numbers, contact, total_fare, base_fare, taxes, service_fee, status, booking_date) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, booking.getUsername());
            stmt.setString(2, booking.getBusId());
            stmt.setString(3, booking.getRoute());
            stmt.setDate(4, booking.getTravelDate());
            stmt.setInt(5, booking.getPassengers());
            stmt.setString(6, booking.getSeatNumbers());
            stmt.setString(7, booking.getContact());
            stmt.setDouble(8, booking.getTotalFare());
            stmt.setDouble(9, booking.getBaseFare());
            stmt.setDouble(10, booking.getTaxes());
            stmt.setDouble(11, booking.getServiceFee());
            stmt.setString(12, booking.getStatus());
            stmt.setTimestamp(13, booking.getBookingDate());
            
            int result = stmt.executeUpdate();
            return result > 0;
            
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public List<Booking> getBookingsByUsername(String username) {
        List<Booking> bookings = new ArrayList<>();
        String sql = "SELECT * FROM booked WHERE username = ? ORDER BY booking_date DESC";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, username);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Booking booking = new Booking();
                booking.setBookingId(rs.getInt("booking_id"));
                booking.setUsername(rs.getString("username"));
                booking.setBusId(rs.getString("bus_id"));
                booking.setRoute(rs.getString("route"));
                booking.setTravelDate(rs.getDate("travel_date"));
                booking.setPassengers(rs.getInt("passengers"));
                booking.setSeatNumbers(rs.getString("seat_numbers"));
                booking.setContact(rs.getString("contact"));
                booking.setTotalFare(rs.getDouble("total_fare"));
                booking.setStatus(rs.getString("status"));
                booking.setBookingDate(rs.getTimestamp("booking_date"));
                bookings.add(booking);
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return bookings;
    }
    
    public List<Booking> getAllBookings() {
        List<Booking> bookings = new ArrayList<>();
        String sql = "SELECT * FROM booked ORDER BY booking_date DESC";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                Booking booking = new Booking();
                booking.setBookingId(rs.getInt("booking_id"));
                booking.setUsername(rs.getString("username"));
                booking.setBusId(rs.getString("bus_id"));
                booking.setRoute(rs.getString("route"));
                booking.setTravelDate(rs.getDate("travel_date"));
                booking.setPassengers(rs.getInt("passengers"));
                booking.setSeatNumbers(rs.getString("seat_numbers"));
                booking.setContact(rs.getString("contact"));
                booking.setTotalFare(rs.getDouble("total_fare"));
                booking.setStatus(rs.getString("status"));
                booking.setBookingDate(rs.getTimestamp("booking_date"));
                bookings.add(booking);
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return bookings;
    }
}