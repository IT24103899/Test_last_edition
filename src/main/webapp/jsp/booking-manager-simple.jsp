<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.BookingDAO" %>
<%@ page import="model.Booking" %>
<%@ page import="model.Bus" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>

<%
    // Admin authentication check
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }

    // Initialize booking DAO
    BookingDAO bookingDAO = new BookingDAO();
    List<Booking> bookings = null;
    String error = null;

    try {
        bookings = bookingDAO.getAllBookings();
    } catch (Exception e) {
        error = "Error loading bookings: " + e.getMessage();
    }

    // Get current date in a simple way
    String currentDate = new SimpleDateFormat("yyyy-MM-dd").format(new Date());

    // Get search results if any
    List<Bus> searchResults = (List<Bus>) session.getAttribute("searchResults");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Booking Manager</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        table { width: 100%; border-collapse: collapse; margin-top: 20px; }
        th, td { padding: 10px; border: 1px solid #ddd; text-align: left; }
        th { background-color: #f5f5f5; }
        .error { color: red; padding: 10px; }
        .button { 
            padding: 5px 10px; 
            background-color: #4CAF50; 
            color: white; 
            border: none; 
            cursor: pointer;
            margin: 2px;
        }
    </style>
</head>
<body>
    <h1>Booking Manager</h1>
    <a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp" class="button">Back to Dashboard</a>

    <% if (error != null) { %>
        <div class="error"><%= error %></div>
    <% } %>

    <% if (searchResults != null && !searchResults.isEmpty()) { %>
        <h2>Search Results</h2>
        <table>
            <tr>
                <th>Bus ID</th>
                <th>Route</th>
                <th>Type</th>
                <th>Actions</th>
            </tr>
            <% for (Bus bus : searchResults) { %>
                <tr>
                    <td><%= bus.getBusId() %></td>
                    <td><%= bus.getRoute() %></td>
                    <td><%= bus.getBusType() %></td>
                    <td>
                        <button class="button" onclick="selectBus('<%= bus.getBusId() %>')">Select</button>
                    </td>
                </tr>
            <% } %>
        </table>
    <% } %>

    <h2>Recent Bookings</h2>
    <% if (bookings != null && !bookings.isEmpty()) { %>
        <table>
            <tr>
                <th>Booking ID</th>
                <th>User</th>
                <th>Route</th>
                <th>Travel Date</th>
                <th>Status</th>
                <th>Actions</th>
            </tr>
            <% for (Booking booking : bookings) { %>
                <tr>
                    <td><%= booking.getBookingId() %></td>
                    <td><%= booking.getUsername() %></td>
                    <td><%= booking.getRoute() %></td>
                    <td><%= booking.getTravelDate() %></td>
                    <td><%= booking.getStatus() %></td>
                    <td>
                        <button class="button" onclick="confirmBooking('<%= booking.getBookingId() %>')">Confirm</button>
                        <button class="button" onclick="sendReminder('<%= booking.getBookingId() %>')">Remind</button>
                    </td>
                </tr>
            <% } %>
        </table>
    <% } else { %>
        <p>No bookings found.</p>
    <% } %>

    <script>
        function selectBus(busId) {
            if (confirm('Select bus ' + busId + '?')) {
                window.location.href = '${pageContext.request.contextPath}/jsp/booking.jsp?busId=' + busId;
            }
        }

        function confirmBooking(bookingId) {
            if (confirm('Confirm booking ' + bookingId + '?')) {
                fetch('${pageContext.request.contextPath}/booking-manager?action=confirm&id=' + bookingId)
                    .then(response => response.json())
                    .then(data => {
                        if (data.success) {
                            alert('Booking confirmed successfully');
                            location.reload();
                        } else {
                            alert('Error confirming booking: ' + data.message);
                        }
                    })
                    .catch(error => alert('Error: ' + error));
            }
        }

        function sendReminder(bookingId) {
            if (confirm('Send reminder for booking ' + bookingId + '?')) {
                fetch('${pageContext.request.contextPath}/booking-manager?action=remind&id=' + bookingId)
                    .then(response => response.json())
                    .then(data => {
                        if (data.success) {
                            alert('Reminder sent successfully');
                        } else {
                            alert('Error sending reminder: ' + data.message);
                        }
                    })
                    .catch(error => alert('Error: ' + error));
            }
        }
    </script>
</body>
</html>