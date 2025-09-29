<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String busId = request.getParameter("busId");
    String route = request.getParameter("route");
    String date = request.getParameter("date");
    
    // Provide fallback values if parameters are null
    if (busId == null) busId = "BUS001";
    if (route == null) route = "Delhi - Mumbai";
    if (date == null) date = "2024-01-15";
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
                    <h2 class="bus-name">Premium Express <%= busId %></h2>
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
                            <span id="summaryBus">Premium Express <%= busId %></span>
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

    <script>
        // Simple inline booking functionality
        document.addEventListener('DOMContentLoaded', function() {
            let passengers = 1;
            let selectedSeats = [];
            const seatPrice = 1500; // LKR 1500 per seat
            const takenSeats = ['A2', 'B1', 'C3', 'D4'];
            
            // Generate seats
            function generateSeats() {
                const seatsGrid = document.getElementById('seatsGrid');
                const rows = ['A', 'B', 'C', 'D', 'E'];
                const seatsPerRow = 4;
                
                seatsGrid.innerHTML = '';
                
                for (let row of rows) {
                    for (let i = 1; i <= seatsPerRow; i++) {
                        const seatNumber = row + i;
                        const seat = document.createElement('div');
                        seat.className = 'seat';
                        seat.dataset.seat = seatNumber;
                        seat.textContent = seatNumber;
                        
                        if (takenSeats.includes(seatNumber)) {
                            seat.classList.add('taken');
                        } else {
                            seat.classList.add('available');
                            seat.addEventListener('click', () => toggleSeat(seatNumber));
                        }
                        
                        seatsGrid.appendChild(seat);
                    }
                }
            }
            
            // Toggle seat selection
            function toggleSeat(seatNumber) {
                const seatElement = document.querySelector('[data-seat="' + seatNumber + '"]');
                
                if (seatElement.classList.contains('taken')) {
                    return;
                }
                
                if (selectedSeats.includes(seatNumber)) {
                    selectedSeats = selectedSeats.filter(seat => seat !== seatNumber);
                    seatElement.classList.remove('selected');
                    seatElement.classList.add('available');
                } else {
                    if (selectedSeats.length < passengers) {
                        selectedSeats.push(seatNumber);
                        seatElement.classList.remove('available');
                        seatElement.classList.add('selected');
                    } else {
                        alert('Please select only ' + passengers + ' seat(s)');
                    }
                }
                
                updateSeatSummary();
                updateSummary();
                validateForm();
            }
            
            // Update seat summary
            function updateSeatSummary() {
                const seatNumbers = document.getElementById('seatNumbers');
                const summarySeats = document.getElementById('summarySeats');
                
                if (selectedSeats.length > 0) {
                    const seatList = selectedSeats.sort().join(', ');
                    seatNumbers.value = seatList;
                    summarySeats.textContent = seatList;
                } else {
                    seatNumbers.value = '';
                    summarySeats.textContent = 'Not selected';
                }
            }
            
            // Update summary
            function updateSummary() {
                const totalFare = selectedSeats.length * seatPrice;
                document.getElementById('totalFare').textContent = 'LKR ' + totalFare.toLocaleString();
            }
            
            // Validate form
            function validateForm() {
                const proceedBtn = document.getElementById('proceedBtn');
                const hasSeats = selectedSeats.length === passengers;
                const hasContact = document.getElementById('contact').value.trim() !== '';
                
                proceedBtn.disabled = !(hasSeats && hasContact);
            }
            
            // Passenger counter
            document.getElementById('decreaseBtn').addEventListener('click', function() {
                if (passengers > 1) {
                    passengers--;
                    document.getElementById('passengers').value = passengers;
                    document.getElementById('summaryPassengers').textContent = passengers;
                    
                    // Clear excess seats
                    if (selectedSeats.length > passengers) {
                        const excessSeats = selectedSeats.slice(passengers);
                        excessSeats.forEach(seat => toggleSeat(seat));
                    }
                    
                    updateSummary();
                    validateForm();
                }
            });
            
            document.getElementById('increaseBtn').addEventListener('click', function() {
                if (passengers < 6) {
                    passengers++;
                    document.getElementById('passengers').value = passengers;
                    document.getElementById('summaryPassengers').textContent = passengers;
                    updateSummary();
                    validateForm();
                }
            });
            
            // Contact validation
            document.getElementById('contact').addEventListener('input', function() {
                validateForm();
            });
            
            // Form submission
            document.getElementById('bookingForm').addEventListener('submit', function(e) {
                e.preventDefault();
                
                const proceedBtn = document.getElementById('proceedBtn');
                const btnText = document.getElementById('btnText');
                
                // Validate form
                if (selectedSeats.length !== passengers) {
                    alert('Please select ' + passengers + ' seat(s)');
                    return false;
                }
                
                if (!document.getElementById('contact').value.trim()) {
                    alert('Please enter your contact number');
                    return false;
                }
                
                // Show loading state
                btnText.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Confirming Booking...';
                proceedBtn.disabled = true;
                
                // Submit form after short delay
                setTimeout(() => {
                    this.submit();
                }, 1000);
                
                return false;
            });
            
            // Initialize
            generateSeats();
            updateSummary();
            validateForm();
        });
    </script>
</body>
</html>