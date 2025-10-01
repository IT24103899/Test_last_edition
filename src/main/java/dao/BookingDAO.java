package dao;

import model.Booking;
import Util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BookingDAO {
    
    public boolean createBooking(Booking booking) {
        String sql = "INSERT INTO booked2 (username, bus_id, route, travel_date, passengers, seat_numbers, contact, total_fare, base_fare, taxes, service_fee, status, booking_date) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        System.out.println("\n=== BOOKING DAO CREATE DEBUG ===");
        System.out.println("SQL: " + sql);
        System.out.println("Values: " + booking.getUsername() + ", " + booking.getBusId() + ", " + booking.getRoute() + ", " + booking.getTravelDate() + ", " + booking.getPassengers() + ", " + booking.getSeatNumbers() + ", " + booking.getContact() + ", " + booking.getTotalFare() + ", " + booking.getBaseFare() + ", " + booking.getTaxes() + ", " + booking.getServiceFee() + ", " + booking.getStatus() + ", " + booking.getBookingDate());
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            System.out.println("✅ Database connection established");
            
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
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
                
                System.out.println("Executing SQL insert...");
                int result = stmt.executeUpdate();
                System.out.println("✅ Booking inserted successfully! Rows affected: " + result);
                return result > 0;
            }
            
        } catch (SQLException e) {
            System.err.println("❌ SQL ERROR: " + e.getMessage());
            System.err.println("❌ SQL State: " + e.getSQLState());
            System.err.println("❌ Error Code: " + e.getErrorCode());
            e.printStackTrace();
            return false;
        }
    }
    
    public List<Booking> getBookingsByUsername(String username) {
        List<Booking> bookings = new ArrayList<>();
        String sql = "SELECT * FROM booked2 WHERE username = ? ORDER BY booking_date DESC";
        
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
                booking.setBaseFare(rs.getDouble("base_fare"));
                booking.setTaxes(rs.getDouble("taxes"));
                booking.setServiceFee(rs.getDouble("service_fee"));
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
        String sql = "SELECT * FROM booked2 ORDER BY booking_date DESC";
        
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
                booking.setBaseFare(rs.getDouble("base_fare"));
                booking.setTaxes(rs.getDouble("taxes"));
                booking.setServiceFee(rs.getDouble("service_fee"));
                booking.setStatus(rs.getString("status"));
                booking.setBookingDate(rs.getTimestamp("booking_date"));
                bookings.add(booking);
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return bookings;
    }
    
    public boolean updateBooking(Booking booking) {
        String sql = "UPDATE booked2 SET bus_id = ?, route = ?, travel_date = ?, passengers = ?, seat_numbers = ?, contact = ?, total_fare = ?, status = ? WHERE booking_id = ? AND username = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, booking.getBusId());
            stmt.setString(2, booking.getRoute());
            stmt.setDate(3, booking.getTravelDate());
            stmt.setInt(4, booking.getPassengers());
            stmt.setString(5, booking.getSeatNumbers());
            stmt.setString(6, booking.getContact());
            stmt.setDouble(7, booking.getTotalFare());
            stmt.setString(8, booking.getStatus());
            stmt.setInt(9, booking.getBookingId());
            stmt.setString(10, booking.getUsername());
            
            int result = stmt.executeUpdate();
            System.out.println("✅ Booking updated successfully! Rows affected: " + result);
            return result > 0;
            
        } catch (SQLException e) {
            System.err.println("❌ SQL ERROR in updateBooking: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean deleteBooking(int bookingId, String username) {
        String sql = "DELETE FROM booked2 WHERE booking_id = ? AND username = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, bookingId);
            stmt.setString(2, username);
            
            int result = stmt.executeUpdate();
            System.out.println("✅ Booking deleted successfully! Rows affected: " + result);
            return result > 0;
            
        } catch (SQLException e) {
            System.err.println("❌ SQL ERROR in deleteBooking: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
    
    public Booking getBookingById(int bookingId, String username) {
        String sql = "SELECT * FROM booked2 WHERE booking_id = ? AND username = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, bookingId);
            stmt.setString(2, username);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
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
                booking.setBaseFare(rs.getDouble("base_fare"));
                booking.setTaxes(rs.getDouble("taxes"));
                booking.setServiceFee(rs.getDouble("service_fee"));
                booking.setStatus(rs.getString("status"));
                booking.setBookingDate(rs.getTimestamp("booking_date"));
                return booking;
            }
            
        } catch (SQLException e) {
            System.err.println("❌ SQL ERROR in getBookingById: " + e.getMessage());
            e.printStackTrace();
        }
        
        return null;
    }
}