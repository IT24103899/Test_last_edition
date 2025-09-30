<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String busId = request.getParameter("busId");
    String route = request.getParameter("route");
    String date = request.getParameter("date");
    String busType = request.getParameter("busType");
    
    // Provide fallback values if parameters are null
    if (busId == null) busId = "BUS001";
    if (route == null) route = "Colombo - Kandy";
    if (date == null) date = "2024-01-15";
    if (busType == null) busType = "Premium";
    
    // Determine bus type and fare based on bus model/type
    String busModel = "Premium Express";
    int baseFare = 1500; // Default
    
    // Bus type pricing logic
    if (busType.toLowerCase().contains("premium") || busId.contains("SL-006") || busId.contains("SL-008")) {
        busModel = "Premium Express";
        baseFare = 1750; // Premium buses
    } else if (busType.toLowerCase().contains("luxury") || busId.contains("SL-010")) {
        busModel = "Luxury Coach";
        baseFare = 2000; // Luxury buses
    } else if (busType.toLowerCase().contains("standard") || busId.contains("SL-001") || busId.contains("SL-002")) {
        busModel = "Standard Express";
        baseFare = 1200; // Standard buses
    } else if (busType.toLowerCase().contains("economy") || busId.contains("SL-009")) {
        busModel = "Economy Bus";
        baseFare = 800; // Economy buses
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Book Your Bus - Premium Travel</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/booking-premium.css">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
</head>
<body>
    <div class="booking-wrapper">
        <!-- Header -->
        <header class="booking-header">
            <div class="header-content">
                <a href="${pageContext.request.contextPath}/jsp/passenger-dashboard.jsp" class="back-btn">
                    <i class="fas fa-arrow-left"></i>
                    <span>Back to Dashboard</span>
                </a>
                <h1><i class="fas fa-bus"></i> Book Your Journey</h1>
            </div>
        </header>

        <div class="booking-container">
            <!-- Bus Information Card -->
            <div class="bus-info-card">
                <div class="bus-image">
                    <i class="fas fa-bus"></i>
                </div>
                <div class="bus-details">
                    <h2 class="bus-name"><%= busModel %> <%= busId %></h2>
                    <div class="bus-type-badge" style="display: inline-block; background: linear-gradient(135deg, #4f46e5, #7c3aed); color: white; padding: 4px 12px; border-radius: 20px; font-size: 12px; font-weight: 600; margin-bottom: 10px;">
                        <%= busType.toUpperCase() %> - LKR <%= baseFare %>/seat
                    </div>
                    <div class="route-info">
                        <div class="route-item">
                            <i class="fas fa-map-marker-alt departure"></i>
                            <span class="route-text"><%= route.split(" - ")[0] %></span>
                            <span class="time">08:00 AM</span>
                        </div>
                        <div class="route-arrow">
                            <i class="fas fa-arrow-right"></i>
                        </div>
                        <div class="route-item">
                            <i class="fas fa-map-marker-alt arrival"></i>
                            <span class="route-text"><%= route.split(" - ")[1] %></span>
                            <span class="time">06:00 PM</span>
                        </div>
                    </div>
                    <div class="travel-date">
                        <i class="fas fa-calendar-alt"></i>
                        <span><%= date %></span>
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
                <input type="hidden" name="route" value="<%= route %>">
                <input type="hidden" name="date" value="<%= date %>">
                <input type="hidden" name="busType" value="<%= busType %>">
                <input type="hidden" name="baseFare" value="<%= baseFare %>">
                
                <!-- Passenger Selection -->
                <div class="form-section">
                    <h3><i class="fas fa-users"></i> Passengers</h3>
                    <div class="passenger-selector">
                        <button type="button" class="qty-btn" id="decreaseBtn">
                            <i class="fas fa-minus"></i>
                        </button>
                        <input type="number" id="passengers" name="passengers" value="1" min="1" max="6" readonly>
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

    <!-- Add fare and bus type elements for JavaScript to read -->
    <div id="busFare" style="display: none;"><%= baseFare %></div>
    <div id="busType" style="display: none;"><%= busType %></div>
    <div id="busModel" style="display: none;"><%= busModel %></div>
    
    <!-- Link to external booking.js file -->
    <script src="${pageContext.request.contextPath}/js/booking.js"></script>
</body>
</html>