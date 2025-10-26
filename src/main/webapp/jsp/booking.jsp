
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.BookingDAO, dao.RoutePriceDAO, model.Booking, model.BookingDetails, model.RoutePrice, java.util.List, java.util.Date, java.text.SimpleDateFormat" %>
<%
    // Initialize variables
    String busId = "";
    String route = "";
    String date = new SimpleDateFormat("yyyy-MM-dd").format(new Date());
    String passengers = "1";
    String totalPriceParam = "0";
    String fromCity = "";
    String toCity = "";
    String busModel = "Express Bus";
    int baseFare = 1500; // Default LKR per seat
    int totalPrice = 0;
    RoutePrice routePrice = null;
    List<Booking> userBookings = null;

    try {
        // Get request parameters with null checks
        busId = request.getParameter("busId") != null ? request.getParameter("busId") : "";
        route = request.getParameter("route") != null ? request.getParameter("route") : "";
        date = request.getParameter("date") != null ? request.getParameter("date") : date;
        passengers = request.getParameter("passengers") != null ? request.getParameter("passengers") : "1";
        totalPriceParam = request.getParameter("totalPrice") != null ? request.getParameter("totalPrice") : "0";
        fromCity = request.getParameter("fromCity") != null ? request.getParameter("fromCity") : "";
        toCity = request.getParameter("toCity") != null ? request.getParameter("toCity") : "";

        // Load user's existing bookings
        String currentUser = (String) session.getAttribute("loggedInUser");
        if (currentUser != null) {
            BookingDAO bookingDAO = new BookingDAO();
            userBookings = bookingDAO.getBookingsByUsername(currentUser);
        }

        // Get calculated booking details from session if they exist
        BookingDetails storedDetails = (BookingDetails) session.getAttribute("calculatedBookingDetails");
        if (storedDetails != null) {
            if (busId.isEmpty()) busId = storedDetails.getBusId();
            if (route.isEmpty() && storedDetails.getFromCity() != null && storedDetails.getToCity() != null) {
                route = storedDetails.getFromCity() + " - " + storedDetails.getToCity();
            }
            if (date.isEmpty()) date = storedDetails.getDate();
            if (passengers.equals("1")) passengers = String.valueOf(storedDetails.getPassengers());
            if (fromCity.isEmpty()) fromCity = storedDetails.getFromCity();
            if (toCity.isEmpty()) toCity = storedDetails.getToCity();
            if (totalPriceParam.equals("0")) totalPriceParam = String.valueOf(storedDetails.getTotalPrice());
        }

        // Get route price from database
        if (!fromCity.isEmpty() && !toCity.isEmpty()) {
            RoutePriceDAO routePriceDAO = new RoutePriceDAO();
            routePrice = routePriceDAO.getRoutePrice(fromCity, toCity);
            if (routePrice != null) {
                baseFare = (int) routePrice.getBasePrice();
            }
        }

        // Calculate total price
        if (!totalPriceParam.equals("0")) {
            totalPrice = Integer.parseInt(totalPriceParam);
        } else {
            totalPrice = baseFare * Integer.parseInt(passengers);
        }
    } catch (Exception e) {
        // If there's any error, use default values
        totalPrice = baseFare * Integer.parseInt(passengers);
        e.printStackTrace();
    }

    // No duplicated declarations needed since they are already declared above
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Book Your Bus</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(rgba(0,0,0,0.5), rgba(0,0,0,0.7)),
            url('https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?ixlib=rb-4.0.3&auto=format&fit=crop&w=2070&q=80') center/cover fixed;
            min-height: 100vh;
            position: relative;
        }

        body::before {
            content: '';
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(45deg, rgba(30, 64, 175, 0.1) 0%, rgba(5, 150, 105, 0.1) 100%);
            pointer-events: none;
            z-index: 1;
        }

        .booking-wrapper {
            padding: 2rem;
            max-width: 1200px;
            margin: 0 auto;
        }

        .back-btn {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            color: white;
            text-decoration: none;
            background: #3498db;
            padding: 0.75rem 1.5rem;
            border-radius: 10px;
            font-weight: 600;
            transition: all 0.3s ease;
            margin-bottom: 2rem;
        }

        .back-btn:hover {
            background: #2980b9;
            transform: translateY(-2px);
        }

        .booking-container {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 2rem;
            margin-bottom: 2rem;
        }

        .bus-info-card {
            background: white;
            border-radius: 15px;
            padding: 2rem;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
            border: 1px solid #e9ecef;
        }

        .bus-image {
            text-align: center;
            margin-bottom: 1rem;
        }

        .bus-image i {
            font-size: 3rem;
            color: #3498db;
        }

        .bus-name {
            font-size: 1.5rem;
            font-weight: 600;
            color: #2c3e50;
            margin-bottom: 1rem;
            text-align: center;
        }

        .route-info {
            margin: 1rem 0;
        }

        .route-item {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            margin-bottom: 0.5rem;
        }

        .route-arrow {
            text-align: center;
            margin: 0.5rem 0;
        }

        .travel-date {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            margin: 1rem 0;
            color: #7f8c8d;
        }

        .bus-features {
            display: flex;
            gap: 0.5rem;
            flex-wrap: wrap;
        }

        .feature {
            background: #e8f5e8;
            color: #27ae60;
            padding: 0.3rem 0.8rem;
            border-radius: 10px;
            font-size: 0.8rem;
            font-weight: 500;
        }

        .booking-form {
            background: white;
            border-radius: 15px;
            padding: 2rem;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
            border: 1px solid #e9ecef;
        }

        .form-section {
            margin-bottom: 2rem;
        }

        .form-section h3 {
            color: #2c3e50;
            font-size: 1.2rem;
            font-weight: 600;
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .passenger-selector {
            display: flex;
            align-items: center;
            gap: 1rem;
            background: #f8f9fa;
            padding: 1rem;
            border-radius: 10px;
        }

        .qty-btn {
            width: 40px;
            height: 40px;
            border: none;
            border-radius: 50%;
            background: #3498db;
            color: white;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s ease;
        }

        .qty-btn:hover {
            background: #2980b9;
        }

        .passenger-label {
            font-weight: 500;
            color: #2c3e50;
        }

        .seat-selector {
            background: #f8f9fa;
            padding: 1.5rem;
            border-radius: 10px;
        }

        .seat-legend {
            display: flex;
            gap: 1rem;
            margin-bottom: 1rem;
            justify-content: center;
        }

        .legend-item {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-size: 0.9rem;
        }

        .seat {
            width: 20px;
            height: 20px;
            border-radius: 4px;
        }

        .seat.available {
            background: #27ae60;
        }

        .seat.selected {
            background: #3498db;
        }

        .seat.taken {
            background: #e74c3c;
        }

        .seats-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 0.5rem;
            max-width: 300px;
            margin: 0 auto;
        }

        .seat-item {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 0.25rem;
            cursor: pointer;
            padding: 0.5rem;
            border-radius: 8px;
            transition: all 0.3s ease;
        }

        .seat-item:hover {
            background: rgba(52, 152, 219, 0.1);
        }

        .seat-item span {
            font-size: 0.8rem;
            font-weight: 500;
            color: #2c3e50;
        }

        .contact-input input {
            width: 100%;
            padding: 0.875rem 1rem;
            border: 2px solid #e9ecef;
            border-radius: 10px;
            background: #f8f9fa;
            font-size: 1rem;
            transition: all 0.3s ease;
        }

        .contact-input input:focus {
            outline: none;
            border-color: #3498db;
            background: white;
        }

        .booking-summary {
            background: #f8f9fa;
            padding: 1.5rem;
            border-radius: 10px;
            margin-bottom: 2rem;
        }

        .booking-summary h3 {
            color: #2c3e50;
            font-size: 1.2rem;
            font-weight: 600;
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .summary-content {
            display: flex;
            flex-direction: column;
            gap: 0.75rem;
        }

        .summary-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 0.5rem 0;
            border-bottom: 1px solid #e9ecef;
        }

        .summary-row:last-child {
            border-bottom: none;
        }

        .summary-row.total {
            font-weight: 600;
            font-size: 1.1rem;
            color: #2c3e50;
            border-top: 2px solid #3498db;
            padding-top: 1rem;
            margin-top: 0.5rem;
        }

        .proceed-btn {
            width: 100%;
            padding: 1rem 2rem;
            background: #27ae60;
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 1.1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .proceed-btn:hover:not(:disabled) {
            background: #219a52;
            transform: translateY(-2px);
        }

        .proceed-btn:disabled {
            background: #bdc3c7;
            cursor: not-allowed;
        }

        /* Footer positioning */
        .booking-wrapper {
            position: relative;
            z-index: 2;
        }

        @media (max-width: 768px) {
            .booking-container {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
<%@ include file="includes/passenger-navbar.jsp" %>

<div class="booking-wrapper">
    <a href="${pageContext.request.contextPath}/jsp/passenger-dashboard.jsp" class="back-btn">
        <i class="fas fa-arrow-left"></i>
        <span>Back to Dashboard</span>
    </a>

    <div class="booking-container">
        <!-- Bus Information Card -->
        <div class="bus-info-card">
            <div class="bus-image">
                <i class="fas fa-bus"></i>
            </div>
            <div class="bus-details">
                <h2 class="bus-name"><%= busId.isEmpty() ? "Select Bus" : (busModel + " " + busId) %></h2>
                <div class="bus-type-badge" style="display: inline-block; background: #3498db; color: white; padding: 4px 12px; border-radius: 10px; font-size: 12px; font-weight: 600; margin-bottom: 10px;">
                    EXPRESS - LKR <%= baseFare %>/seat
                </div>
                <div class="route-info">
                    <div class="route-item">
                        <i class="fas fa-map-marker-alt departure"></i>
                        <span class="route-text"><%= fromCity.isEmpty() ? "Select Origin" : fromCity %></span>
                        <span class="time">08:00 AM</span>
                    </div>
                    <div class="route-info">
                        <div class="route-item">
                            <i class="fas fa-map-marker-alt" style="color: #00ff88;"></i>
                            <span><%= fromCity.isEmpty() ? "Select Origin" : fromCity %></span>
                        </div>
                        <div class="route-arrow">
                            <i class="fas fa-arrow-right"></i>
                        </div>
                        <div class="route-item">
                            <i class="fas fa-map-marker-alt" style="color: #ff0844;"></i>
                            <span><%= toCity.isEmpty() ? "Select Destination" : toCity %></span>
                        </div>
                        <div class="travel-date">
                            <i class="fas fa-calendar-alt"></i>
                            <span><%= date %></span>
                        </div>
                        <% if (fromCity.isEmpty() || toCity.isEmpty() || busId.isEmpty()) { %>
                        <div class="route-warning" style="color: #ffc107; margin-top: 10px; font-size: 0.9em;">
                            <i class="fas fa-exclamation-triangle"></i>
                            Please go back to booking manager to select a bus and route
                        </div>
                        <% } %>
                    </div>
                    <div class="bus-features">
                        <span class="feature"><i class="fas fa-wifi"></i> WiFi</span>
                        <span class="feature"><i class="fas fa-snowflake"></i> AC</span>
                        <span class="feature"><i class="fas fa-chair"></i> Recliner</span>
                    </div>
                </div>
            </div>

            <!-- Booking Form -->
            <form id="bookingForm" class="booking-form" action="${pageContext.request.contextPath}/process-booking" method="post">
                <input type="hidden" name="busId" value="<%= busId %>">
                <input type="hidden" name="route" value="<%= fromCity %> - <%= toCity %>">
                <input type="hidden" name="date" value="<%= date %>">
                <input type="hidden" name="baseFare" value="<%= baseFare %>">
                <input type="hidden" name="totalPrice" value="<%= totalPrice %>">
                <!-- Add fromCity and toCity as hidden fields -->
                <input type="hidden" name="fromCity" value="<%= fromCity %>">
                <input type="hidden" name="toCity" value="<%= toCity %>">

                <!-- Passenger Selection -->
                <div class="form-section">
                    <h3><i class="fas fa-users"></i> Passengers</h3>
                    <div class="passenger-selector">
                        <button type="button" class="qty-btn" id="decreaseBtn">
                            <i class="fas fa-minus"></i>
                        </button>
                        <input type="number" id="passengers" name="passengers" value="<%= passengers %>" min="1" max="6" readonly>
                        <button type="button" class="qty-btn" id="increaseBtn">
                            <i class="fas fa-plus"></i>
                        </button>
                        <span class="passenger-label">Passenger(s)</span>
                    </div>
                </div>

                <!-- Seat Selection -->
                <div class="form-section">
                    <h3><i class="fas fa-chair"></i> Select Seats</h3>
                    <div class="seat-selector">
                        <div class="seat-map">
                            <div class="seat-legend">
                                <div class="legend-item">
                                    <div class="seat available"></div>
                                    <span>Available</span>
                                </div>
                                <div class="legend-item">
                                    <div class="seat selected"></div>
                                    <span>Selected</span>
                                </div>
                                <div class="legend-item">
                                    <div class="seat taken"></div>
                                    <span>Taken</span>
                                </div>
                            </div>
                            <div class="seats-grid" id="seatsGrid">
                                <!-- Seats will be generated by JavaScript -->
                            </div>
                        </div>
                        <input type="hidden" id="seatNumbers" name="seatNumbers" required>
                    </div>
                </div>

                <!-- Contact Information -->
                <div class="form-section">
                    <h3><i class="fas fa-phone"></i> Contact Information</h3>
                    <div class="contact-input">
                        <input type="tel" id="contact" name="contact" placeholder="Enter your mobile number" required>
                        <div class="input-feedback" id="contactFeedback"></div>
                    </div>
                </div>

                <!-- Booking Summary -->
                <div class="booking-summary">
                    <h3><i class="fas fa-receipt"></i> Booking Summary</h3>
                    <div class="summary-content">
                        <div class="summary-row">
                            <span>Bus:</span>
                            <span id="summaryBus"><%= busModel %> <%= busId %></span>
                        </div>
                        <div class="summary-row">
                            <span>Route:</span>
                            <span id="summaryRoute"><%= route %></span>
                        </div>
                        <div class="summary-row">
                            <span>Date:</span>
                            <span id="summaryDate"><%= date %></span>
                        </div>
                        <div class="summary-row">
                            <span>Passengers:</span>
                            <span id="summaryPassengers">1</span>
                        </div>
                        <div class="summary-row">
                            <span>Seats:</span>
                            <span id="summarySeats">Not selected</span>
                        </div>
                        <div class="summary-row total">
                            <span>Total Fare:</span>
                            <span id="totalFare">LKR 0</span>
                        </div>
                    </div>
                </div>

                <!-- Submit Button -->
                <button type="submit" class="proceed-btn" id="proceedBtn" disabled>
                    <span class="btn-text" id="btnText">
                        <i class="fas fa-check-circle"></i>
                        Confirm Booking
                    </span>
                </button>
            </form>
        </div>
    </div>

    <!-- My Bookings Section -->
        <% if (userBookings != null && !userBookings.isEmpty()) { %>
    <div class="my-bookings-section">
        <h2><i class="fas fa-history"></i> My Previous Bookings</h2>
        <div class="bookings-grid">
            <%
                SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
                for (Booking booking : userBookings) {
            %>
            <div class="booking-card" data-booking-id="<%= booking.getBookingId() %>">
                <div class="booking-header">
                    <div class="booking-id">#<%= booking.getBookingId() %></div>
                    <div class="booking-status status-<%= booking.getStatus().toLowerCase() %>" data-status="<%= booking.getStatus() %>"><%= booking.getStatus() %></div>
                </div>

                <div class="booking-details">
                    <div class="route-display" data-route="<%= booking.getRoute() %>">
                        <i class="fas fa-route"></i>
                        <%
                            String[] routeParts = booking.getRoute().split(" - ");
                            String displayFromCity = routeParts[0].trim();
                            String displayToCity = routeParts.length > 1 ? routeParts[1].trim() : "";
                        %>
                        <span class="route-from"><%= displayFromCity %></span>
                        <i class="fas fa-arrow-right"></i>
                        <span class="route-to"><%= displayToCity %></span>
                    </div>
                    <div class="booking-info">
                        <div class="info-item">
                            <span class="label"><i class="fas fa-bus"></i> Bus:</span>
                            <span class="value" data-bus-id="<%= booking.getBusId() %>"><%= booking.getBusId() %></span>
                        </div>
                        <div class="info-item">
                            <span class="label"><i class="fas fa-calendar"></i> Date:</span>
                            <span class="value" data-travel-date="<%= new SimpleDateFormat("yyyy-MM-dd").format(booking.getTravelDate()) %>"><%= dateFormat.format(booking.getTravelDate()) %></span>
                        </div>
                        <div class="info-item">
                            <span class="label"><i class="fas fa-users"></i> Passengers:</span>
                            <span class="value" data-passengers="<%= booking.getPassengers() %>"><%= booking.getPassengers() %></span>
                        </div>
                        <div class="info-item">
                            <span class="label"><i class="fas fa-chair"></i> Seats:</span>
                            <span class="value" data-seat-numbers="<%= booking.getSeatNumbers() %>"><%= booking.getSeatNumbers() %></span>
                        </div>
                        <div class="info-item">
                            <span class="label"><i class="fas fa-phone"></i> Contact:</span>
                            <span class="value" data-contact="<%= booking.getContact() %>"><%= booking.getContact() %></span>
                        </div>
                        <div class="info-item">
                            <span class="label"><i class="fas fa-money-bill"></i> Fare:</span>
                            <span class="value fare" data-total-fare="<%= booking.getTotalFare() %>">LKR <%= String.format("%.2f", booking.getTotalFare()) %></span>
                        </div>
                    </div>

                    <div class="booking-actions">
                        <button class="edit-btn" onclick="editBooking(this)">
                            <i class="fas fa-edit"></i> Edit
                        </button>
                        <button class="delete-btn" onclick="deleteBooking('<%=booking.getBookingId()%>')">
                            <i class="fas fa-trash"></i> Cancel
                        </button>
                    </div>
                </div>
            </div>
            <% } %>
        </div>
    </div>
        <% } %>

    <!-- Edit Booking Modal -->
    <div id="editModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3><i class="fas fa-edit"></i> Edit Booking</h3>
                <span class="close" onclick="closeEditModal()">&times;</span>
            </div>

            <form id="editBookingForm">
                <input type="hidden" id="editBookingId" name="bookingId">

                <div class="form-row">
                    <div class="form-group">
                        <label>Bus ID</label>
                        <input type="text" id="editBusId" name="busId" required>
                    </div>
                    <div class="form-group">
                        <label>Route</label>
                        <input type="text" id="editRoute" name="route" required>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>Travel Date</label>
                        <input type="date" id="editTravelDate" name="travelDate" required>
                    </div>
                    <div class="form-group">
                        <label>Passengers</label>
                        <input type="number" id="editPassengers" name="passengers" min="1" max="10" required>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>Seat Numbers</label>
                        <input type="text" id="editSeatNumbers" name="seatNumbers" placeholder="e.g., A1,A2" required>
                    </div>
                    <div class="form-group">
                        <label>Contact</label>
                        <input type="tel" id="editContact" name="contact" required>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>Total Fare (LKR)</label>
                        <input type="number" id="editTotalFare" name="totalFare" step="0.01" required>
                    </div>
                    <div class="form-group">
                        <label>Status</label>
                        <select id="editStatus" name="status" required>
                            <option value="CONFIRMED">Confirmed</option>
                            <option value="PENDING">Pending</option>
                            <option value="CANCELLED">Cancelled</option>
                        </select>
                    </div>
                </div>

                <div class="modal-actions">
                    <button type="button" class="cancel-btn" onclick="closeEditModal()">Cancel</button>
                    <button type="submit" class="save-btn">Update Booking</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Add fare and bus type elements for JavaScript to read -->
    <div id="busFare" style="display: none;"><%= baseFare %></div>
    <div id="totalPrice" style="display: none;"><%= totalPriceParam != null ? totalPriceParam : totalPrice %></div>
    <div id="busModel" style="display: none;"><%= busModel %></div>

    <!-- Add route information for JavaScript -->
    <div id="routeInfo" style="display: none;">
        <div id="fromCity"><%= fromCity %></div>
        <div id="toCity"><%= toCity %></div>
    </div>

    <!-- Additional Styles for My Bookings Section -->
    <style>
        .my-bookings-section {
            margin-top: 3rem;
            padding: 2rem;
            background: rgba(255, 255, 255, 0.05);
            border-radius: 20px;
            backdrop-filter: blur(15px);
            border: 1px solid rgba(255, 255, 255, 0.1);
        }

        .my-bookings-section h2 {
            color: white;
            font-size: 1.8rem;
            font-weight: 700;
            margin-bottom: 2rem;
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }

        .bookings-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
            gap: 1.5rem;
        }

        .booking-card {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(20px);
            border-radius: 15px;
            padding: 1.5rem;
            border: 1px solid rgba(255, 255, 255, 0.2);
            transition: all 0.3s ease;
        }

        .booking-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 35px rgba(0, 0, 0, 0.2);
        }

        .booking-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1rem;
        }

        .booking-id {
            background: linear-gradient(135deg, #4f46e5, #7c3aed);
            color: white;
            padding: 0.4rem 0.8rem;
            border-radius: 8px;
            font-weight: 600;
            font-size: 0.9rem;
        }

        .booking-status {
            padding: 0.3rem 0.7rem;
            border-radius: 15px;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
        }

        .status-confirmed {
            background: rgba(34, 197, 94, 0.2);
            color: #22c55e;
            border: 1px solid rgba(34, 197, 94, 0.3);
        }

        .status-pending {
            background: rgba(251, 191, 36, 0.2);
            color: #fbbf24;
            border: 1px solid rgba(251, 191, 36, 0.3);
        }

        .status-cancelled {
            background: rgba(239, 68, 68, 0.2);
            color: #ef4444;
            border: 1px solid rgba(239, 68, 68, 0.3);
        }

        .route-display {
            background: rgba(255, 255, 255, 0.05);
            padding: 0.8rem;
            border-radius: 10px;
            margin-bottom: 1rem;
            text-align: center;
            color: white;
            font-weight: 600;
            font-size: 1.1rem;
        }

        .booking-info {
            margin-bottom: 1rem;
        }

        .info-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 0.5rem 0;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }

        .info-item:last-child {
            border-bottom: none;
        }

        .label {
            color: rgba(255, 255, 255, 0.8);
            font-size: 0.9rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .value {
            color: white;
            font-weight: 600;
        }

        .value.fare {
            background: linear-gradient(135deg, #10b981, #059669);
            padding: 0.3rem 0.6rem;
            border-radius: 6px;
            font-size: 0.9rem;
        }

        .booking-actions {
            display: flex;
            gap: 0.5rem;
        }

        .edit-btn, .delete-btn {
            flex: 1;
            padding: 0.7rem;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
            font-size: 0.9rem;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
        }

        .edit-btn {
            background: linear-gradient(135deg, #3b82f6, #1d4ed8);
            color: white;
        }

        .delete-btn {
            background: linear-gradient(135deg, #ef4444, #dc2626);
            color: white;
        }

        .edit-btn:hover, .delete-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.3);
        }

        /* Modal Styles */
        .modal {
            display: none;
            position: fixed;
            z-index: 2000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.8);
            backdrop-filter: blur(10px);
        }

        .modal-content {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(30px);
            margin: 3% auto;
            padding: 0;
            border: 1px solid rgba(255, 255, 255, 0.2);
            border-radius: 20px;
            width: 90%;
            max-width: 600px;
            color: white;
            overflow: hidden;
        }

        .modal-header {
            background: rgba(255, 255, 255, 0.1);
            padding: 1.5rem 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }

        .modal-header h3 {
            margin: 0;
            font-size: 1.3rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .close {
            font-size: 1.5rem;
            cursor: pointer;
            padding: 0.5rem;
            border-radius: 50%;
            transition: all 0.3s ease;
        }

        .close:hover {
            background: rgba(255, 255, 255, 0.1);
        }

        #editBookingForm {
            padding: 2rem;
        }

        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 1rem;
            margin-bottom: 1rem;
        }

        .form-group {
            display: flex;
            flex-direction: column;
        }

        .form-group label {
            margin-bottom: 0.5rem;
            font-weight: 600;
            color: rgba(255, 255, 255, 0.9);
        }

        .form-group input,
        .form-group select {
            padding: 0.8rem;
            border: 2px solid rgba(255, 255, 255, 0.2);
            border-radius: 10px;
            background: rgba(255, 255, 255, 0.1);
            color: white;
            font-size: 1rem;
            transition: all 0.3s ease;
        }

        .form-group input:focus,
        .form-group select:focus {
            outline: none;
            border-color: #3b82f6;
            background: rgba(255, 255, 255, 0.15);
        }

        .form-group input::placeholder {
            color: rgba(255, 255, 255, 0.6);
        }

        .form-group select option {
            background: #1f2937;
            color: white;
        }

        .modal-actions {
            display: flex;
            gap: 1rem;
            justify-content: flex-end;
            margin-top: 2rem;
        }

        .cancel-btn, .save-btn {
            padding: 0.8rem 1.5rem;
            border: none;
            border-radius: 10px;
            cursor: pointer;
            font-weight: 600;
            transition: all 0.3s ease;
        }

        .cancel-btn {
            background: rgba(255, 255, 255, 0.1);
            color: white;
            border: 1px solid rgba(255, 255, 255, 0.2);
        }

        .save-btn {
            background: linear-gradient(135deg, #10b981, #059669);
            color: white;
        }

        .cancel-btn:hover, .save-btn:hover {
            transform: translateY(-2px);
        }

        @media (max-width: 768px) {
            .form-row {
                grid-template-columns: 1fr;
            }

            .bookings-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>

    <!-- Enhanced JavaScript -->
    <script>
        // Fixed form submission handling
        let isSubmitting = false;
        let lastSubmissionTime = 0;
        const SUBMISSION_COOLDOWN = 5000; // 5 seconds cooldown
        
        // Form submission handler - FIXED VERSION
        function handleFormSubmit(e) {
            e.preventDefault();
            
            console.log('Form submit handler called');
            console.log('isSubmitting flag:', isSubmitting);
            
            const currentTime = Date.now();
            const timeSinceLastSubmission = currentTime - lastSubmissionTime;
            
            // Multiple prevention checks
            if (isSubmitting) {
                console.log('BLOCKED: Already submitting, ignoring duplicate submission');
                return;
            }
            
            if (timeSinceLastSubmission < SUBMISSION_COOLDOWN) {
                console.log('BLOCKED: Submission too soon after last attempt');
                alert('Please wait a moment before submitting again.');
                return;
            }

            console.log('Proceeding with form submission...');
            
            // Set submission flags IMMEDIATELY
            isSubmitting = true;
            lastSubmissionTime = currentTime;

            // Validate required fields
            const contact = document.getElementById('contact').value;
            const seatNumbers = document.getElementById('seatNumbers').value;
            const passengers = document.getElementById('passengers').value;

            if (!contact || !seatNumbers) {
                alert('Please fill in all required fields');
                isSubmitting = false; // Reset flag
                return;
            }

            // Validate that selected seats match passenger count
            const selectedSeats = seatNumbers.split(',').filter(seat => seat.trim() !== '');
            if (selectedSeats.length !== parseInt(passengers)) {
                alert('Please select ' + passengers + ' seat(s) to match the number of passengers');
                isSubmitting = false; // Reset flag
                return;
            }

            // Disable submit button
            const submitBtn = document.getElementById('proceedBtn');
            const originalBtnText = submitBtn.innerHTML;
            submitBtn.disabled = true;
            submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Processing...';

            // Add a unique request ID to track duplicates
            const requestId = 'req_' + Date.now() + '_' + Math.random().toString(36).substr(2, 9);
            console.log('Request ID:', requestId);

            // Submit the form
            const formData = new FormData(this);
            formData.append('requestId', requestId);
            
            // Convert FormData to URLSearchParams
            const params = new URLSearchParams();
            for (let [key, value] of formData.entries()) {
                params.append(key, value);
            }

            fetch('${pageContext.request.contextPath}/process-booking', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: params.toString()
            })
            .then(response => {
                console.log('Received response, status:', response.status);
                if (!response.ok) {
                    throw new Error('Network response was not ok: ' + response.status);
                }
                return response.json();
            })
            .then(data => {
                console.log('Response data:', data);
                if (data.success) {
                    console.log('Success! Redirecting to dashboard...');
                    
                    // Clear session storage to prevent resubmission
                    sessionStorage.removeItem('bookingDetails');
                    sessionStorage.setItem('lastBookingTime', Date.now().toString());
                    
                    alert('Booking confirmed successfully!');
                    window.location.href = '${pageContext.request.contextPath}/jsp/passenger-dashboard.jsp';
                } else {
                    throw new Error(data.message || 'Failed to create booking');
                }
            })
            .catch(error => {
                console.error('Network/Parse error:', error);
                alert('Error creating booking: ' + error.message);
                
                // Re-enable button
                submitBtn.disabled = false;
                submitBtn.innerHTML = originalBtnText;
                isSubmitting = false; // Reset flag
            })
            .finally(() => {
                // This runs regardless of success/failure
                console.log('Request completed, cleaning up...');
            });
        }

        // Load booking details from session storage and attach event listener
        document.addEventListener('DOMContentLoaded', function() {
            const storedDetails = sessionStorage.getItem('bookingDetails');
            if (storedDetails) {
                const details = JSON.parse(storedDetails);

                // Update hidden form fields
                document.querySelector('input[name="fromCity"]').value = details.fromCity;
                document.querySelector('input[name="toCity"]').value = details.toCity;
                document.querySelector('input[name="route"]').value = details.route;
                document.querySelector('input[name="date"]').value = details.travelDate;
                document.querySelector('input[name="busId"]').value = details.busId;
                document.querySelector('input[name="totalPrice"]').value = details.totalPrice;
                document.querySelector('input[name="baseFare"]').value = details.baseFare;

                // Update display elements
                document.getElementById('summaryRoute').textContent = details.route;
                document.getElementById('summaryBus').textContent = details.busId;
                document.getElementById('summaryDate').textContent = details.travelDate;
                document.getElementById('summaryPassengers').textContent = details.passengers;
                document.getElementById('totalFare').textContent = 'LKR ' + details.totalPrice.toLocaleString();

                // Set passengers
                document.getElementById('passengers').value = details.passengers;

                // Clear session storage to prevent old data showing up on refresh
                sessionStorage.removeItem('bookingDetails');
            }
            
            // Auto-fill calculated price on page load
            const totalPrice = document.getElementById('totalPrice').textContent;
            const passengers = document.getElementById('passengers').value;

            // Generate seat grid
            generateSeats();

            if (totalPrice && totalPrice !== '0') {
                // Update summary with calculated price
                document.getElementById('totalFare').textContent = 'LKR ' + parseInt(totalPrice).toLocaleString();
                document.getElementById('summaryPassengers').textContent = passengers;

                // Enable proceed button with calculated price
                const proceedBtn = document.getElementById('proceedBtn');
                if (proceedBtn) {
                    proceedBtn.disabled = false;
                }
            }
            
            // Attach form event listener properly (remove duplicates)
            const form = document.getElementById('bookingForm');
            
            // Remove any existing event listeners by cloning the form
            const newForm = form.cloneNode(true);
            form.parentNode.replaceChild(newForm, form);
            
            // Add the event listener to the new form
            document.getElementById('bookingForm').addEventListener('submit', handleFormSubmit);
            
            console.log('Form event listener attached (single instance)');
            
            // Add click prevention
            let clickCount = 0;
            const maxClicks = 1;

            document.getElementById('proceedBtn').addEventListener('click', function(e) {
                clickCount++;
                console.log('Button click count:', clickCount);
                
                if (clickCount > maxClicks) {
                    e.preventDefault();
                    e.stopPropagation();
                    e.stopImmediatePropagation();
                    console.log('BLOCKED: Multiple clicks detected');
                    return false;
                }
            });

            // Reset click count when form is submitted
            document.getElementById('bookingForm').addEventListener('submit', function() {
                setTimeout(() => {
                    clickCount = 0;
                }, 3000);
            });
        });

        // Generate seat grid
        function generateSeats() {
            const seatsGrid = document.getElementById('seatsGrid');
            const totalSeats = 32; // Standard bus capacity
            const takenSeats = [5, 12, 18, 25]; // Mock taken seats

            seatsGrid.innerHTML = '';

            for (let i = 1; i <= totalSeats; i++) {
                const seat = document.createElement('div');
                seat.className = 'seat-item';
                seat.innerHTML = '<div class="seat ' + (takenSeats.includes(i) ? 'taken' : 'available') + '" data-seat="' + i + '"></div><span>' + i + '</span>';

                if (!takenSeats.includes(i)) {
                    seat.addEventListener('click', function() {
                        selectSeat(i, seat);
                    });
                }

                seatsGrid.appendChild(seat);
            }
        }

        let selectedSeats = [];

        function selectSeat(seatNumber, seatElement) {
            const maxPassengers = parseInt(document.getElementById('passengers').value);
            const seatDiv = seatElement.querySelector('.seat');

            if (seatDiv.classList.contains('selected')) {
                // Deselect seat
                seatDiv.classList.remove('selected');
                seatDiv.classList.add('available');
                selectedSeats = selectedSeats.filter(s => s !== seatNumber);
            } else if (selectedSeats.length < maxPassengers) {
                // Select seat
                seatDiv.classList.remove('available');
                seatDiv.classList.add('selected');
                selectedSeats.push(seatNumber);
            } else {
                alert('You can only select ' + maxPassengers + ' seat(s)');
                return;
            }

            // Update seat numbers input
            document.getElementById('seatNumbers').value = selectedSeats.sort((a, b) => a - b).join(',');

            // Update summary
            document.getElementById('summarySeats').textContent = selectedSeats.length > 0 ? selectedSeats.sort((a, b) => a - b).join(', ') : 'Not selected';

            // Enable/disable proceed button
            const proceedBtn = document.getElementById('proceedBtn');
            if (selectedSeats.length === maxPassengers) {
                proceedBtn.disabled = false;
            } else {
                proceedBtn.disabled = true;
            }
        }

        // Edit booking function
        function editBooking(buttonElement) {
            const bookingCard = buttonElement.closest('.booking-card');
            if (!bookingCard) {
                console.error('Could not find parent booking card.');
                alert('Error: Booking card not found.');
                return;
            }

            const bookingId = bookingCard.dataset.bookingId;
            console.log('Attempting to edit booking ID:', bookingId);

            try {
                // Extract data using data attributes
                const route = bookingCard.querySelector('.route-display').dataset.route;
                const busId = bookingCard.querySelector('.value[data-bus-id]').dataset.busId;
                const travelDate = bookingCard.querySelector('.value[data-travel-date]').dataset.travelDate;
                const passengers = bookingCard.querySelector('.value[data-passengers]').dataset.passengers;
                const seatNumbers = bookingCard.querySelector('.value[data-seat-numbers]').dataset.seatNumbers;
                const contact = bookingCard.querySelector('.value[data-contact]').dataset.contact;
                const totalFare = bookingCard.querySelector('.value[data-total-fare]').dataset.totalFare;
                const status = bookingCard.querySelector('.booking-status').dataset.status;

                console.log('Extracted data:', { route, busId, travelDate, passengers, seatNumbers, contact, totalFare, status });

                // Populate the modal form
                document.getElementById('editBookingId').value = bookingId;
                document.getElementById('editBusId').value = busId;
                document.getElementById('editRoute').value = route;
                document.getElementById('editTravelDate').value = travelDate;
                document.getElementById('editPassengers').value = passengers;
                document.getElementById('editSeatNumbers').value = seatNumbers;
                document.getElementById('editContact').value = contact;
                document.getElementById('editTotalFare').value = totalFare;
                document.getElementById('editStatus').value = status;

                // Show the modal
                document.getElementById('editModal').style.display = 'block';
                console.log('Edit modal displayed.');

            } catch (error) {
                console.error('Error extracting data or populating form:', error);
                alert('An error occurred while trying to edit the booking. Please check the console.');
            }
        }

        // Delete booking function
        function deleteBooking(bookingId) {
            if (confirm('Are you sure you want to cancel this booking?')) {
                fetch('${pageContext.request.contextPath}/delete-booking', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded'
                    },
                    body: 'bookingId=' + bookingId
                })
                    .then(response => response.json())
                    .then(data => {
                        if (data.success) {
                            alert('Booking cancelled successfully!');
                            location.reload();
                        } else {
                            alert('Error: ' + (data.message || 'Failed to cancel booking'));
                        }
                    })
                    .catch(error => {
                        console.error('Error:', error);
                        alert('Error cancelling booking');
                    });
            }
        }

        // Close modal function
        function closeEditModal() {
            document.getElementById('editModal').style.display = 'none';
        }

        // Handle edit form submission
        document.getElementById('editBookingForm').addEventListener('submit', function(e) {
            e.preventDefault();

            const formData = new FormData(this);
            const params = new URLSearchParams();

            for (let [key, value] of formData.entries()) {
                params.append(key, value);
            }

            fetch('${pageContext.request.contextPath}/update-booking', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: params.toString()
            })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        alert('Booking updated successfully!');
                        closeEditModal();
                        location.reload();
                    } else {
                        alert('Error: ' + (data.message || 'Failed to update booking'));
                    }
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('Error updating booking');
                });
        });

        // Close modal when clicking outside
        window.onclick = function(event) {
            const modal = document.getElementById('editModal');
            if (event.target === modal) {
                closeEditModal();
            }
        }
    </script>

    <!-- Link to external JS files -->
    <script src="${pageContext.request.contextPath}/js/booking.js"></script>
    <script src="${pageContext.request.contextPath}/js/booking-form.js"></script>

    <%@ include file="includes/footer.jsp" %>
</body>
</html>