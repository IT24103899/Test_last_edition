package dao;

import model.Booking;
import Util.DatabaseConnection;
import config.DatabaseConfig;
import service.EmailService;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BookingDAO {

    public boolean createBooking(Booking booking) {
        // First check if this booking already exists (duplicate prevention)
        String checkSQL = "SELECT COUNT(*) FROM booked WHERE username = ? AND bus_id = ? AND route = ? AND travel_date = ? AND passengers = ? AND contact = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement checkStmt = conn.prepareStatement(checkSQL)) {
            
            checkStmt.setString(1, booking.getUsername());
            checkStmt.setString(2, booking.getBusId());
            checkStmt.setString(3, booking.getRoute());
            checkStmt.setDate(4, booking.getTravelDate());
            checkStmt.setInt(5, booking.getPassengers());
            checkStmt.setString(6, booking.getContact());
            
            try (ResultSet rs = checkStmt.executeQuery()) {
                if (rs.next() && rs.getInt(1) > 0) {
                    System.err.println("❌ DUPLICATE BOOKING DETECTED IN DATABASE! Booking already exists.");
                    return false; // Booking already exists
                }
            }
        } catch (SQLException e) {
            System.err.println("❌ Error checking for duplicate booking: " + e.getMessage());
            return false;
        }
        
        String sql = "INSERT INTO booked (username, bus_id, route, travel_date, passengers, seat_numbers, contact, total_fare, base_fare, taxes, service_fee, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        System.out.println("\n=== BOOKING DAO CREATE DEBUG ===");
        System.out.println("SQL: " + sql);
        System.out.println("Values: " + booking.getUsername() + ", " + booking.getBusId() + ", " + booking.getRoute() + ", " + booking.getTravelDate() + ", " + booking.getPassengers() + ", " + booking.getSeatNumbers() + ", " + booking.getContact() + ", " + booking.getTotalFare() + ", " + booking.getBaseFare() + ", " + booking.getTaxes() + ", " + booking.getServiceFee() + ", " + booking.getStatus());

        try (Connection conn = DatabaseConnection.getConnection()) {
            System.out.println("✅ Database connection established");
            
            // Test the connection first
            if (conn == null) {
                System.err.println("❌ Database connection is NULL");
                return false;
            }
            
            if (conn.isClosed()) {
                System.err.println("❌ Database connection is CLOSED");
                return false;
            }
            
            System.out.println("✅ Connection is valid and open");

            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                // Set parameters with null checks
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

                System.out.println("✅ All parameters set successfully");
                System.out.println("Executing SQL insert...");
                
                int result = stmt.executeUpdate();
                System.out.println("✅ SQL executed! Rows affected: " + result);

                if (result > 0) {
                    System.out.println("✅ Booking created successfully for " + booking.getUsername());
                    
                    // Verify the booking was actually inserted
                    String verifySQL = "SELECT COUNT(*) FROM booked WHERE username = ? AND bus_id = ? AND route = ? AND travel_date = ?";
                    try (PreparedStatement verifyStmt = conn.prepareStatement(verifySQL)) {
                        verifyStmt.setString(1, booking.getUsername());
                        verifyStmt.setString(2, booking.getBusId());
                        verifyStmt.setString(3, booking.getRoute());
                        verifyStmt.setDate(4, booking.getTravelDate());
                        
                        try (ResultSet rs = verifyStmt.executeQuery()) {
                            if (rs.next()) {
                                int count = rs.getInt(1);
                                System.out.println("✅ Verification: Found " + count + " matching booking(s) in database");
                            }
                        }
                    }
                } else {
                    System.err.println("❌ No rows were affected by the insert");
                }

                return result > 0;
            }

        } catch (SQLException e) {
            System.err.println("❌ SQL ERROR: " + e.getMessage());
            System.err.println("❌ SQL State: " + e.getSQLState());
            System.err.println("❌ Error Code: " + e.getErrorCode());
            e.printStackTrace();
            e.printStackTrace();
            return false;
        }
    }

    public List<Booking> getBookingsByUsername(String username) {
        List<Booking> bookings = new ArrayList<>();
        String sql = "SELECT * FROM booked WHERE username = ? ORDER BY booking_date DESC";

        System.out.println("\n=== GET BOOKINGS BY USERNAME DEBUG ===");
        System.out.println("Username: " + username);
        System.out.println("SQL: " + sql);

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, username);
            ResultSet rs = stmt.executeQuery();

            int count = 0;
            while (rs.next()) {
                count++;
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
                
                System.out.println("Found booking #" + count + ": ID=" + booking.getBookingId() + 
                                 ", Route=" + booking.getRoute() + 
                                 ", Total Fare=" + booking.getTotalFare());
                                 
                bookings.add(booking);
            }
            
            System.out.println("Total bookings retrieved: " + count);

        } catch (SQLException e) {
            System.err.println("❌ SQL ERROR in getBookingsByUsername: " + e.getMessage());
            e.printStackTrace();
        }

        System.out.println("Returning " + bookings.size() + " bookings");
        return bookings;
    }

    public List<Booking> getAllBookings() {
        List<Booking> bookings = new ArrayList<>();
        String sql = "SELECT * FROM booked ORDER BY booking_date DESC";

        System.out.println("=== GETTING ALL BOOKINGS ===");

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            System.out.println("✅ Database connection established for getAllBookings");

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
                System.out.println("✅ Loaded booking: " + booking.getUsername() + " - " + booking.getRoute());
            }

            System.out.println("✅ Total bookings loaded: " + bookings.size());

        } catch (SQLException e) {
            System.err.println("❌ SQL ERROR in getAllBookings: " + e.getMessage());
            e.printStackTrace();
        }

        return bookings;
    }

    public boolean updateBooking(Booking booking) {
        String sql = "UPDATE booked SET bus_id = ?, route = ?, travel_date = ?, passengers = ?, seat_numbers = ?, contact = ?, total_fare = ?, status = ? WHERE booking_id = ? AND username = ?";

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
        String deleteManagerSql = "DELETE FROM book_manager_table WHERE original_booking_id = ?";
        String deleteBookingSql = "DELETE FROM booked WHERE booking_id = ? AND username = ?";

        try (Connection conn = DatabaseConnection.getConnection()) {
            // First, delete dependent rows in book_manager_table
            try (PreparedStatement managerStmt = conn.prepareStatement(deleteManagerSql)) {
                managerStmt.setInt(1, bookingId);
                int managerRows = managerStmt.executeUpdate();
                System.out.println("✅ Deleted " + managerRows + " dependent rows from book_manager_table.");
            }

            // Then, delete the booking itself
            try (PreparedStatement bookingStmt = conn.prepareStatement(deleteBookingSql)) {
                bookingStmt.setInt(1, bookingId);
                bookingStmt.setString(2, username);
                int result = bookingStmt.executeUpdate();
                System.out.println("✅ Booking deleted successfully! Rows affected: " + result);
                return result > 0;
            }

        } catch (SQLException e) {
            System.err.println("❌ SQL ERROR in deleteBooking: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    public Booking getBookingById(int bookingId, String username) {
        String sql = "SELECT * FROM booked WHERE booking_id = ? AND username = ?";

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

    public int getAvailableSeats(String route, Date travelDate) {
        String sql = "SELECT 40 - COALESCE(SUM(passengers), 0) AS available " +
                "FROM booked WHERE route = ? AND DATE(travel_date) = DATE(?)";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, route);
            stmt.setDate(2, travelDate);

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("available");
                }
            }
        } catch (SQLException e) {
            System.err.println("❌ SQL ERROR in getAvailableSeats: " + e.getMessage());
            e.printStackTrace();
        }
        return 40; // default if error or no data
    }
    
    public boolean updateBookingStatus(String bookingRef, String username, String status) {
        Connection conn = null;
        try {
            System.out.println("\n=== 🔄 Updating Booking Status ===");
            System.out.println("BookingRef: " + bookingRef);
            System.out.println("Username: " + username);
            System.out.println("New Status: " + status);
            
            conn = DatabaseConnection.getConnection();
            conn.setAutoCommit(false);
            
            // Get the current booking details first
            Booking currentBooking = getBookingById(Integer.parseInt(bookingRef.replaceAll("[^0-9]", "")), username);
            if (currentBooking == null) {
                System.err.println("❌ Booking not found");
                return false;
            }
            
            // Validate status transition
            if (!isValidStatusTransition(currentBooking.getStatus(), status)) {
                System.err.println("❌ Invalid status transition from " + currentBooking.getStatus() + " to " + status);
                return false;
            }
            
            // Update booking status and last modified timestamp
            String updateSql = "UPDATE booked SET status = ?, last_modified = CURRENT_TIMESTAMP WHERE booking_id = ? AND username = ?";
            int bookingId = Integer.parseInt(bookingRef.replaceAll("[^0-9]", ""));
            
            try (PreparedStatement stmt = conn.prepareStatement(updateSql)) {
                stmt.setString(1, status);
                stmt.setInt(2, bookingId);
                stmt.setString(3, username);

                int updateResult = stmt.executeUpdate();
                System.out.println("✅ Update result: " + updateResult + " rows affected");
                
                if (updateResult > 0) {
                    // Create notification with enhanced messages
                    NotificationDAO notificationDAO = new NotificationDAO();
                    String message;
                    String notificationType;
                    
                    if ("CONFIRMED".equals(status)) {
                        message = String.format(
                            "Your booking (ID: %s) for route %s on %s has been confirmed. " +
                            "Number of passengers: %d. Total fare: %.2f. " +
                            "Have a great journey!", 
                            bookingRef, currentBooking.getRoute(), 
                            currentBooking.getTravelDate(), 
                            currentBooking.getPassengers(),
                            currentBooking.getTotalFare()
                        );
                        notificationType = "CONFIRMATION";
                    } else if ("REMINDED".equals(status)) {
                        message = String.format(
                            "Reminder: Your upcoming journey (Booking ID: %s) " +
                            "for route %s is scheduled for %s. " +
                            "Please be prepared and arrive at least 30 minutes before departure. " +
                            "Contact support if you need any assistance.",
                            bookingRef, currentBooking.getRoute(), 
                            currentBooking.getTravelDate()
                        );
                        notificationType = "REMINDER";
                    } else {
                        message = String.format(
                            "Your booking (ID: %s) status has been updated to %s. " +
                            "Please check your booking details for more information.",
                            bookingRef, status
                        );
                        notificationType = "STATUS_UPDATE";
                    }
                    
                    // Save in-app notification
                    boolean notificationAdded = notificationDAO.saveNotification(username, message, notificationType);
                    
                    if (notificationAdded) {
                        // Try to send email notification
                        try {
                            EmailService.sendBookingNotification(username, message);
                        } catch (Exception e) {
                            System.err.println("⚠️ Email notification failed, but continuing with transaction");
                            e.printStackTrace();
                        }
                        
                        // Add to notification history
                        try {
                            saveNotificationHistory(bookingId, username, status, message);
                        } catch (Exception e) {
                            System.err.println("⚠️ Failed to save notification history, but continuing with transaction");
                            e.printStackTrace();
                        }
                        
                        conn.commit();
                        System.out.println("✅ Booking status updated and notifications sent: " + bookingRef + " -> " + status);
                        return true;
                    }
                }
                
                conn.rollback();
                return false;
            }
            
        } catch (SQLException e) {
            System.err.println("❌ SQL ERROR in updateBookingStatus: " + e.getMessage());
            e.printStackTrace();
            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            return false;
        } finally {
            try {
                if (conn != null) {
                    conn.setAutoCommit(true);
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    private boolean isValidStatusTransition(String currentStatus, String newStatus) {
        // Define valid status transitions
        if (currentStatus == null || newStatus == null) {
            return false;
        }
        
        switch (currentStatus.toUpperCase()) {
            case "PENDING":
                return "CONFIRMED".equals(newStatus) || "REMINDED".equals(newStatus) || "CANCELLED".equals(newStatus);
            case "REMINDED":
                return "CONFIRMED".equals(newStatus) || "CANCELLED".equals(newStatus);
            case "CONFIRMED":
                return false; // No further transitions allowed from CONFIRMED
            case "CANCELLED":
                return false; // No further transitions allowed from CANCELLED
            default:
                return false;
        }
    }

    private void saveNotificationHistory(int bookingId, String username, String status, String message) throws SQLException {
        String sql = "INSERT INTO notification_history (booking_id, username, status, message, created_at) VALUES (?, ?, ?, ?, CURRENT_TIMESTAMP)";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, bookingId);
            stmt.setString(2, username);
            stmt.setString(3, status);
            stmt.setString(4, message);
            stmt.executeUpdate();
        }
    }

    public boolean updateBookingStatusAdmin(String bookingId, String status) {
        System.out.println("\n=== 🔄 Updating Booking Status (Admin) ===");
        System.out.println("BookingID: " + bookingId);
        System.out.println("Status: " + status);
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            conn.setAutoCommit(false);
            
            // First, update the booking status in the booked table
            String updateSql = "UPDATE booked SET status = ? WHERE booking_id = ?";
            
            try (PreparedStatement stmt = conn.prepareStatement(updateSql)) {
                stmt.setString(1, status);
                stmt.setInt(2, Integer.parseInt(bookingId));

                int updateResult = stmt.executeUpdate();
                System.out.println("✅ Booking update result: " + updateResult + " rows affected");
                
                if (updateResult > 0) {
                    // Get booking details for notification
                    String getBookingSql = "SELECT username, route FROM booked WHERE booking_id = ?";
                    try (PreparedStatement getStmt = conn.prepareStatement(getBookingSql)) {
                        getStmt.setInt(1, Integer.parseInt(bookingId));
                        ResultSet rs = getStmt.executeQuery();
                        
                        if (rs.next()) {
                            String username = rs.getString("username");
                            String route = rs.getString("route");
                            
                            // Create notification in bnotification table
                            try {
                                NotificationDAO notificationDAO = new NotificationDAO();
                                String message = "CONFIRMED".equals(status)
                                    ? "Your booking (ID: " + bookingId + ") for route " + route + " has been confirmed. Have a great journey!"
                                    : "Reminder: Your booking (ID: " + bookingId + ") for route " + route + " is coming up soon. Please be prepared for your journey.";
                                
                                String notificationType = "CONFIRMED".equals(status) ? "CONFIRMATION" : "REMINDER";
                                
                                boolean notificationAdded = notificationDAO.saveNotification(username, message, notificationType);
                                System.out.println("✅ Notification saved: " + notificationAdded);
                                
                                // Commit even if notification fails - booking update is more important
                                conn.commit();
                                System.out.println("✅ Booking status updated successfully");
                                return true;
                                
                            } catch (Exception notifEx) {
                                System.err.println("⚠️ Notification failed but continuing: " + notifEx.getMessage());
                                // Still commit the booking status change
                                conn.commit();
                                return true;
                            }
                        } else {
                            System.err.println("❌ Booking not found after update");
                            conn.rollback();
                            return false;
                        }
                    }
                } else {
                    System.err.println("❌ No booking found with ID: " + bookingId);
                    conn.rollback();
                    return false;
                }
            }
            
        } catch (SQLException e) {
            System.err.println("❌ SQL ERROR in updateBookingStatusAdmin: " + e.getMessage());
            e.printStackTrace();
            return false;
        } catch (Exception e) {
            System.err.println("❌ General ERROR in updateBookingStatusAdmin: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
}