<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.BookingDAO, model.Booking, java.util.List, java.text.SimpleDateFormat" %>
<%
    String busId = request.getParameter("busId");
    String route = request.getParameter("route");
    String date = request.getParameter("date");
    String busType = request.getParameter("busType");
    
    // Load user's existing bookings
    String currentUser = (String) session.getAttribute("loggedInUser");
    List<Booking> userBookings = null;
    if (currentUser != null) {
        BookingDAO bookingDAO = new BookingDAO();
        userBookings = bookingDAO.getBookingsByUsername(currentUser);
    }
    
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
                        <div class="booking-status status-<%= booking.getStatus().toLowerCase() %>"><%= booking.getStatus() %></div>
                    </div>
                    
                    <div class="booking-details">
                        <div class="route-display">
                            <i class="fas fa-route"></i> <%= booking.getRoute() %>
                        </div>
                        
                        <div class="booking-info">
                            <div class="info-item">
                                <span class="label"><i class="fas fa-bus"></i> Bus:</span>
                                <span class="value"><%= booking.getBusId() %></span>
                            </div>
                            <div class="info-item">
                                <span class="label"><i class="fas fa-calendar"></i> Date:</span>
                                <span class="value"><%= dateFormat.format(booking.getTravelDate()) %></span>
                            </div>
                            <div class="info-item">
                                <span class="label"><i class="fas fa-users"></i> Passengers:</span>
                                <span class="value"><%= booking.getPassengers() %></span>
                            </div>
                            <div class="info-item">
                                <span class="label"><i class="fas fa-chair"></i> Seats:</span>
                                <span class="value"><%= booking.getSeatNumbers() %></span>
                            </div>
                            <div class="info-item">
                                <span class="label"><i class="fas fa-phone"></i> Contact:</span>
                                <span class="value"><%= booking.getContact() %></span>
                            </div>
                            <div class="info-item">
                                <span class="label"><i class="fas fa-money-bill"></i> Fare:</span>
                                <span class="value fare">LKR <%= String.format("%.2f", booking.getTotalFare()) %></span>
                            </div>
                        </div>
                        
                        <div class="booking-actions">
                            <button class="edit-btn" onclick="editBooking(<%= booking.getBookingId() %>)">
                                <i class="fas fa-edit"></i> Edit
                            </button>
                            <button class="delete-btn" onclick="deleteBooking(<%= booking.getBookingId() %>)">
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
    <div id="busType" style="display: none;"><%= busType %></div>
    <div id="busModel" style="display: none;"><%= busModel %></div>
    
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
        // Edit booking function
        function editBooking(bookingId) {
            alert('Edit button clicked for booking ID: ' + bookingId);
            
            try {
                document.getElementById('editBookingId').value = bookingId;
                document.getElementById('editBusId').value = 'SL-001';
                document.getElementById('editRoute').value = 'Colombo - Kandy';
                document.getElementById('editTravelDate').value = '2024-12-25';
                document.getElementById('editPassengers').value = '2';
                document.getElementById('editSeatNumbers').value = 'A1,A2';
                document.getElementById('editContact').value = '0771234567';
                document.getElementById('editTotalFare').value = '3000';
                document.getElementById('editStatus').value = 'CONFIRMED';
                
                document.getElementById('editModal').style.display = 'block';
                alert('Modal should be open now');
            } catch (error) {
                alert('Error: ' + error.message);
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
    
    <!-- Link to external booking.js file -->
    <script src="${pageContext.request.contextPath}/js/booking.js"></script>
</body>
</html>