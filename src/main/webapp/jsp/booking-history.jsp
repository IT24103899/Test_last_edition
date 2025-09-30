<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String username = (String) session.getAttribute("loggedInUser");
    if (username == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Booking History - Bus Management</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/user-management.css">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
</head>
<body>
    <div class="container">
        <header class="header">
            <div class="header-content">
                <a href="${pageContext.request.contextPath}/jsp/passenger-dashboard.jsp" class="back-btn">
                    <i class="fas fa-arrow-left"></i> Back to Dashboard
                </a>
                <h1><i class="fas fa-history"></i> My Booking History</h1>
            </div>
        </header>

        <div class="booking-history-container">
            <div class="stats-summary">
                <div class="stat-item">
                    <i class="fas fa-ticket-alt"></i>
                    <span class="stat-number" id="totalBookings">0</span>
                    <span class="stat-label">Total Bookings</span>
                </div>
                <div class="stat-item">
                    <i class="fas fa-wallet"></i>
                    <span class="stat-number" id="totalAmount">LKR 0</span>
                    <span class="stat-label">Total Spent</span>
                </div>
            </div>

            <div class="bookings-table-container">
                <table class="bookings-table">
                    <thead>
                        <tr>
                            <th>Booking ID</th>
                            <th>Route</th>
                            <th>Travel Date</th>
                            <th>Passengers</th>
                            <th>Seats</th>
                            <th>Amount</th>
                            <th>Status</th>
                            <th>Booking Date</th>
                        </tr>
                    </thead>
                    <tbody id="bookingsTableBody">
                        <tr>
                            <td colspan="8" class="loading">Loading bookings...</td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            loadBookingHistory();
        });

        function loadBookingHistory() {
            console.log('Loading booking history...');
            
            fetch('${pageContext.request.contextPath}/get-user-bookings')
                .then(response => {
                    console.log('Response status:', response.status);
                    return response.json();
                })
                .then(data => {
                    console.log('Received data:', data);
                    
                    const tbody = document.getElementById('bookingsTableBody');
                    const totalBookingsEl = document.getElementById('totalBookings');
                    const totalAmountEl = document.getElementById('totalAmount');
                    
                    if (data.error) {
                        tbody.innerHTML = '<tr><td colspan="8" class="error">Error: ' + data.error + '</td></tr>';
                        return;
                    }
                    
                    if (data.bookings && data.bookings.length > 0) {
                        let totalAmount = 0;
                        
                        var rows = '';
                        for (var i = 0; i < data.bookings.length; i++) {
                            var booking = data.bookings[i];
                            totalAmount += parseFloat(booking.totalFare || 0);
                            rows += '<tr>' +
                                '<td>#' + booking.bookingId + '</td>' +
                                '<td>' + (booking.route || 'N/A') + '</td>' +
                                '<td>' + (booking.travelDate || 'N/A') + '</td>' +
                                '<td>' + (booking.passengers || 0) + '</td>' +
                                '<td>' + (booking.seatNumbers || 'N/A') + '</td>' +
                                '<td>LKR ' + parseFloat(booking.totalFare || 0).toLocaleString() + '</td>' +
                                '<td><span class="status status-' + (booking.status || 'unknown').toLowerCase() + '">' + (booking.status || 'Unknown') + '</span></td>' +
                                '<td>' + (booking.bookingDate || 'N/A') + '</td>' +
                                '</tr>';
                        }
                        tbody.innerHTML = rows;
                        
                        totalBookingsEl.textContent = data.bookings.length;
                        totalAmountEl.textContent = 'LKR ' + totalAmount.toLocaleString();
                    } else {
                        tbody.innerHTML = '<tr><td colspan="8" class="no-bookings">No bookings found. Make a booking to see it here!</td></tr>';
                        totalBookingsEl.textContent = '0';
                        totalAmountEl.textContent = 'LKR 0';
                    }
                })
                .catch(error => {
                    console.error('Error loading bookings:', error);
                    document.getElementById('bookingsTableBody').innerHTML = 
                        '<tr><td colspan="8" class="error">Failed to load bookings. Please try again.</td></tr>';
                });
        }
    </script>

    <style>
        .booking-history-container {
            max-width: 1200px;
            margin: 20px auto;
            padding: 0 20px;
        }

        .stats-summary {
            display: flex;
            gap: 30px;
            margin-bottom: 30px;
            justify-content: center;
        }

        .stat-item {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            border-radius: 15px;
            padding: 20px 30px;
            text-align: center;
            border: 1px solid rgba(255, 255, 255, 0.2);
        }

        .stat-item i {
            font-size: 24px;
            color: #4CAF50;
            margin-bottom: 10px;
        }

        .stat-number {
            display: block;
            font-size: 24px;
            font-weight: bold;
            color: white;
            margin-bottom: 5px;
        }

        .stat-label {
            color: rgba(255, 255, 255, 0.8);
            font-size: 14px;
        }

        .bookings-table-container {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            border-radius: 20px;
            padding: 30px;
            border: 1px solid rgba(255, 255, 255, 0.2);
            overflow-x: auto;
        }

        .bookings-table {
            width: 100%;
            border-collapse: collapse;
        }

        .bookings-table th,
        .bookings-table td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }

        .bookings-table th {
            background: rgba(255, 255, 255, 0.1);
            color: white;
            font-weight: 600;
        }

        .bookings-table td {
            color: rgba(255, 255, 255, 0.9);
        }

        .status {
            padding: 4px 12px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 500;
        }

        .status-confirmed {
            background: rgba(76, 175, 80, 0.2);
            color: #4CAF50;
        }

        .loading, .no-bookings, .error {
            text-align: center;
            color: rgba(255, 255, 255, 0.7);
            padding: 40px;
        }
    </style>
</body>
</html>