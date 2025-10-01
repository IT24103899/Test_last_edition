<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.BookingDAO, model.Booking, java.util.List, java.text.SimpleDateFormat" %>
<%
    String userRole = (String) session.getAttribute("userRole");
    if (session.getAttribute("loggedInUser") == null || !"passenger".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
    
    String currentUser = (String) session.getAttribute("loggedInUser");
    BookingDAO bookingDAO = new BookingDAO();
    List<Booking> userBookings = bookingDAO.getBookingsByUsername(currentUser);
%>
<!DOCTYPE html>
<html>
<head>
    <title>My Booking History</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 50%, #f093fb 100%);
            min-height: 100vh;
            padding: 2rem;
        }
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        .header {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            padding: 2rem;
            border-radius: 20px;
            border: 1px solid rgba(255, 255, 255, 0.18);
            margin-bottom: 2rem;
            text-align: center;
        }
        
        .header h1 {
            color: white;
            font-size: 2.5rem;
            font-weight: 800;
            margin-bottom: 0.5rem;
        }
        
        .back-btn {
            display: inline-block;
            padding: 0.75rem 1.5rem;
            background: rgba(255, 255, 255, 0.1);
            color: white;
            text-decoration: none;
            border-radius: 25px;
            font-weight: 600;
            border: 1px solid rgba(255, 255, 255, 0.3);
            transition: all 0.3s ease;
            margin-bottom: 2rem;
        }
        
        .back-btn:hover {
            background: rgba(255, 255, 255, 0.2);
            transform: translateY(-2px);
        }
        
        .bookings-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(400px, 1fr));
            gap: 1.5rem;
        }
        
        .booking-card {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            border: 1px solid rgba(255, 255, 255, 0.18);
            border-radius: 20px;
            padding: 1.5rem;
            transition: all 0.3s ease;
        }
        
        .booking-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.2);
        }
        
        .booking-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1rem;
        }
        
        .booking-id {
            background: linear-gradient(135deg, #00d4ff 0%, #090979 100%);
            color: white;
            padding: 0.5rem 1rem;
            border-radius: 10px;
            font-weight: 700;
        }
        
        .booking-status {
            padding: 0.4rem 0.8rem;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            text-transform: uppercase;
        }
        
        .status-confirmed {
            background: rgba(0, 255, 136, 0.2);
            color: #00ff88;
            border: 1px solid rgba(0, 255, 136, 0.3);
        }
        
        .status-pending {
            background: rgba(253, 203, 110, 0.2);
            color: #fdcb6e;
            border: 1px solid rgba(253, 203, 110, 0.3);
        }
        
        .booking-info {
            color: white;
        }
        
        .info-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 0.8rem;
            padding: 0.5rem 0;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }
        
        .info-label {
            color: rgba(255, 255, 255, 0.7);
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .info-value {
            font-weight: 600;
            color: white;
        }
        
        .route-info {
            background: rgba(255, 255, 255, 0.05);
            padding: 1rem;
            border-radius: 10px;
            margin: 1rem 0;
            text-align: center;
        }
        
        .route-text {
            font-size: 1.1rem;
            font-weight: 700;
            color: white;
        }
        
        .fare-highlight {
            background: linear-gradient(135deg, #00ff88 0%, #00b4db 100%);
            color: white;
            padding: 0.5rem 1rem;
            border-radius: 10px;
            font-weight: 700;
        }
        
        .no-bookings {
            text-align: center;
            padding: 4rem 2rem;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            border: 1px solid rgba(255, 255, 255, 0.18);
            border-radius: 20px;
            color: white;
        }
        
        .no-bookings i {
            font-size: 4rem;
            margin-bottom: 1rem;
            opacity: 0.5;
        }
    </style>
</head>
<body>
    <div class="container">
        <a href="${pageContext.request.contextPath}/jsp/passenger-dashboard.jsp" class="back-btn">
            <i class="fas fa-arrow-left"></i> Back to Dashboard
        </a>
        
        <div class="header">
            <h1><i class="fas fa-history"></i> My Booking History</h1>
            <p style="color: rgba(255, 255, 255, 0.8);">View all your past and upcoming bookings</p>
        </div>
        
        <% if (userBookings.isEmpty()) { %>
            <div class="no-bookings">
                <i class="fas fa-ticket-alt"></i>
                <h2>No Bookings Found</h2>
                <p>You haven't made any bookings yet. Start by searching for available buses!</p>
                <a href="${pageContext.request.contextPath}/jsp/search-bus.jsp" style="display: inline-block; margin-top: 1rem; padding: 0.75rem 1.5rem; background: linear-gradient(135deg, #00d4ff 0%, #090979 100%); color: white; text-decoration: none; border-radius: 25px; font-weight: 600;">
                    <i class="fas fa-search"></i> Search Buses
                </a>
            </div>
        <% } else { %>
            <div class="bookings-grid">
                <% 
                SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
                SimpleDateFormat timeFormat = new SimpleDateFormat("hh:mm a");
                
                for (Booking booking : userBookings) { 
                %>
                    <div class="booking-card">
                        <div class="booking-header">
                            <div class="booking-id">
                                <i class="fas fa-hashtag"></i> <%= booking.getBookingId() %>
                            </div>
                            <div class="booking-status status-<%= booking.getStatus().toLowerCase() %>">
                                <%= booking.getStatus() %>
                            </div>
                        </div>
                        
                        <div class="booking-info">
                            <div class="route-info">
                                <div class="route-text">
                                    <i class="fas fa-route"></i> <%= booking.getRoute() %>
                                </div>
                            </div>
                            
                            <div class="info-row">
                                <span class="info-label">
                                    <i class="fas fa-bus"></i> Bus ID
                                </span>
                                <span class="info-value"><%= booking.getBusId() %></span>
                            </div>
                            
                            <div class="info-row">
                                <span class="info-label">
                                    <i class="fas fa-calendar"></i> Travel Date
                                </span>
                                <span class="info-value"><%= dateFormat.format(booking.getTravelDate()) %></span>
                            </div>
                            
                            <div class="info-row">
                                <span class="info-label">
                                    <i class="fas fa-users"></i> Passengers
                                </span>
                                <span class="info-value"><%= booking.getPassengers() %></span>
                            </div>
                            
                            <div class="info-row">
                                <span class="info-label">
                                    <i class="fas fa-chair"></i> Seats
                                </span>
                                <span class="info-value"><%= booking.getSeatNumbers() %></span>
                            </div>
                            
                            <div class="info-row">
                                <span class="info-label">
                                    <i class="fas fa-phone"></i> Contact
                                </span>
                                <span class="info-value"><%= booking.getContact() %></span>
                            </div>
                            
                            <div class="info-row">
                                <span class="info-label">
                                    <i class="fas fa-clock"></i> Booked On
                                </span>
                                <span class="info-value">
                                    <%= dateFormat.format(booking.getBookingDate()) %> 
                                    at <%= timeFormat.format(booking.getBookingDate()) %>
                                </span>
                            </div>
                            
                            <div class="info-row">
                                <span class="info-label">
                                    <i class="fas fa-money-bill-wave"></i> Total Fare
                                </span>
                                <span class="info-value fare-highlight">
                                    LKR <%= String.format("%.2f", booking.getTotalFare()) %>
                                </span>
                            </div>
                        </div>
                    </div>
                <% } %>
            </div>
        <% } %>
    </div>
</body>
</html>