package dao;

import model.Booking;
import Util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BookManagerDAO {
    
    public List<Booking> getAllBookings() {
        List<Booking> bookings = new ArrayList<>();
        String sql = "SELECT * FROM book_manager_table ORDER BY booking_date DESC";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            System.out.println("✅ Database connection established for getAllBookings from book_manager_table");

            while (rs.next()) {
                Booking booking = new Booking();
                booking.setBookingId(rs.getInt("booking_id"));
                booking.setUsername(rs.getString("username"));
                booking.setBusId(rs.getString("bus_id"));
                booking.setSeatNumbers(rs.getString("seat_numbers"));
                booking.setBookingDate(rs.getTimestamp("booking_date"));
                booking.setTravelDate(rs.getDate("travel_date"));
                booking.setStatus(rs.getString("status"));
                bookings.add(booking);
                System.out.println("✅ Loaded booking from manager table: " + booking.getBookingId());
            }

            System.out.println("✅ Total manager bookings loaded: " + bookings.size());

        } catch (SQLException e) {
            System.err.println("❌ SQL ERROR in getAllBookings: " + e.getMessage());
            e.printStackTrace();
        }

        return bookings;
    }

    public boolean updateBookingStatus(int bookingId, String status) {
        String sql = "UPDATE book_manager_table SET status = ?, last_modified = CURRENT_TIMESTAMP WHERE booking_id = ?";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, status);
            stmt.setInt(2, bookingId);

            int result = stmt.executeUpdate();
            System.out.println("✅ Manager booking status updated successfully! Rows affected: " + result);
            return result > 0;

        } catch (SQLException e) {
            System.err.println("❌ SQL ERROR in updateBookingStatus: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    public Booking getBookingById(int bookingId) {
        String sql = "SELECT * FROM book_manager_table WHERE booking_id = ?";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, bookingId);
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                Booking booking = new Booking();
                booking.setBookingId(rs.getInt("booking_id"));
                booking.setUsername(rs.getString("username"));
                booking.setBusId(rs.getString("bus_id"));
                booking.setSeatNumbers(rs.getString("seat_numbers"));
                booking.setBookingDate(rs.getTimestamp("booking_date"));
                booking.setTravelDate(rs.getDate("travel_date"));
                booking.setStatus(rs.getString("status"));
                return booking;
            }

        } catch (SQLException e) {
            System.err.println("❌ SQL ERROR in getBookingById: " + e.getMessage());
            e.printStackTrace();
        }

        return null;
    }
}