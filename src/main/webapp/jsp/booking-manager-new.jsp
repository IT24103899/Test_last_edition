<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.BookingDAO" %>
<%@ page import="model.Booking" %>
<%@ page import="model.Bus" %>
<%@ page import="java.util.*" %>
<%@ page import="java.time.LocalDate" %>

<%
    // Admin authentication check
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }

    // Initialize DAOs and data
    BookingDAO bookingDAO = new BookingDAO();
    List<Booking> recentBookings = new ArrayList<>();
    String errorMessage = null;

    try {
        recentBookings = bookingDAO.getAllBookings();
    } catch (Exception e) {
        errorMessage = "Error loading bookings: " + e.getMessage();
    }

    // Get parameters
    String busId = request.getParameter("busId");
    String route = request.getParameter("route");
    String date = request.getParameter("date");
    if (date == null) date = LocalDate.now().toString();

    // Get search results if any
    List<Bus> searchResults = (List<Bus>) session.getAttribute("searchResults");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Booking Manager</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 0;
            padding: 20px;
            background-color: #f5f5f5;
        }
        .container {
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        .header {
            margin-bottom: 20px;
            padding-bottom: 20px;
            border-bottom: 1px solid #eee;
        }
        .header h1 {
            margin: 0;
            color: #333;
        }
        .search-results {
            margin-bottom: 30px;
        }
        .booking-list {
            width: 100%;
            border-collapse: collapse;
        }
        .booking-list th, .booking-list td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #eee;
        }
        .booking-list th {
            background-color: #f8f9fa;
            font-weight: bold;
        }
        .btn {
            padding: 8px 16px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            margin-right: 8px;
        }
        .btn-primary {
            background-color: #007bff;
            color: white;
        }
        .btn-success {
            background-color: #28a745;
            color: white;
        }
        .btn-warning {
            background-color: #ffc107;
            color: black;
        }
        .status-badge {
            padding: 4px 8px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: bold;
        }
        .status-confirmed { background-color: #d4edda; color: #155724; }
        .status-pending { background-color: #fff3cd; color: #856404; }
        .status-cancelled { background-color: #f8d7da; color: #721c24; }
        .error { color: #dc3545; padding: 10px; margin: 10px 0; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1><i class="fas fa-ticket-alt"></i> Booking Manager</h1>
            <a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp" class="btn btn-primary">
                <i class="fas fa-arrow-left"></i> Back to Dashboard
            </a>
        </div>

        <% if (errorMessage != null) { %>
            <div class="error">
                <i class="fas fa-exclamation-circle"></i> <%= errorMessage %>
            </div>
        <% } %>

        <% if (searchResults != null && !searchResults.isEmpty()) { %>
            <div class="search-results">
                <h2>Search Results</h2>
                <table class="booking-list">
                    <thead>
                        <tr>
                            <th>Bus ID</th>
                            <th>Route</th>
                            <th>Type</th>
                            <th>Capacity</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Bus bus : searchResults) { %>
                            <tr>
                                <td><%= bus.getBusId() %></td>
                                <td><%= bus.getRoute() %></td>
                                <td><%= bus.getBusType() %></td>
                                <td><%= bus.getCapacity() %></td>
                                <td>
                                    <button class="btn btn-primary" onclick="selectBus('<%= bus.getBusId() %>')">
                                        Select
                                    </button>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        <% } %>

        <h2>Recent Bookings</h2>
        <table class="booking-list">
            <thead>
                <tr>
                    <th>Booking ID</th>
                    <th>Username</th>
                    <th>Route</th>
                    <th>Travel Date</th>
                    <th>Status</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <% if (!recentBookings.isEmpty()) {
                    for (Booking booking : recentBookings) { %>
                        <tr>
                            <td><%= booking.getBookingId() %></td>
                            <td><%= booking.getUsername() %></td>
                            <td><%= booking.getRoute() %></td>
                            <td><%= booking.getTravelDate() %></td>
                            <td>
                                <span class="status-badge status-<%= booking.getStatus().toLowerCase() %>">
                                    <%= booking.getStatus() %>
                                </span>
                            </td>
                            <td>
                                <button class="btn btn-success" onclick="confirmBooking('<%= booking.getBookingId() %>')">
                                    Confirm
                                </button>
                                <button class="btn btn-warning" onclick="sendReminder('<%= booking.getBookingId() %>')">
                                    Remind
                                </button>
                            </td>
                        </tr>
                    <% }
                } else { %>
                    <tr>
                        <td colspan="6" style="text-align: center;">No bookings found</td>
                    </tr>
                <% } %>
            </tbody>
        </table>
    </div>

    <script>
        function selectBus(busId) {
            // Implement bus selection logic
            const url = '${pageContext.request.contextPath}/jsp/booking.jsp?busId=' + busId;
            window.location.href = url;
        }

        function confirmBooking(bookingId) {
            if (confirm('Confirm booking ' + bookingId + '?')) {
                fetch('${pageContext.request.contextPath}/booking-manager?action=confirm&bookingId=' + bookingId, {
                    method: 'POST'
                })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        alert('Booking confirmed successfully!');
                        location.reload();
                    } else {
                        alert('Error confirming booking: ' + data.message);
                    }
                })
                .catch(error => {
                    alert('Error confirming booking: ' + error);
                });
            }
        }

        function sendReminder(bookingId) {
            if (confirm('Send reminder for booking ' + bookingId + '?')) {
                fetch('${pageContext.request.contextPath}/booking-manager?action=remind&bookingId=' + bookingId, {
                    method: 'POST'
                })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        alert('Reminder sent successfully!');
                    } else {
                        alert('Error sending reminder: ' + data.message);
                    }
                })
                .catch(error => {
                    alert('Error sending reminder: ' + error);
                });
            }
        }
    </script>
</body>
</html>