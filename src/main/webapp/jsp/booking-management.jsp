<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.BookingDAO, model.Booking, java.util.List, java.text.SimpleDateFormat" %>
<%
    String userRole = (String) session.getAttribute("userRole");
    String currentUser = (String) session.getAttribute("loggedInUser");

    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }

    // Load user's bookings
    BookingDAO bookingDAO = new BookingDAO();
    List<Booking> userBookings = null;
    String errorMessage = null;

    try {
        userBookings = bookingDAO.getBookingsByUsername(currentUser);
    } catch (Exception e) {
        errorMessage = "Error loading bookings: " + e.getMessage();
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>My Bookings - Travel Management</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 50%, #f093fb 100%);
            min-height: 100vh;
            padding: 2rem;
        }

        .container {
            max-width: 1400px;
            margin: 0 auto;
        }

        .header {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            padding: 2rem;
            border-radius: 20px;
            border: 1px solid rgba(255, 255, 255, 0.18);
            margin-bottom: 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .header h1 {
            color: white;
            font-size: 2.5rem;
            font-weight: 800;
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .back-btn, .add-booking-btn {
            display: inline-block;
            padding: 0.75rem 1.5rem;
            background: rgba(255, 255, 255, 0.1);
            color: white;
            text-decoration: none;
            border-radius: 25px;
            font-weight: 600;
            border: 1px solid rgba(255, 255, 255, 0.3);
            transition: all 0.3s ease;
            cursor: pointer;
        }

        .add-booking-btn {
            background: linear-gradient(135deg, #00ff88 0%, #00b4db 100%);
            border: none;
        }

        .back-btn:hover, .add-booking-btn:hover {
            background: rgba(255, 255, 255, 0.2);
            transform: translateY(-2px);
        }

        .error-banner {
            background: rgba(255, 8, 68, 0.2);
            border: 2px solid #ff0844;
            color: white;
            padding: 1rem;
            border-radius: 15px;
            margin-bottom: 2rem;
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .bookings-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(400px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .booking-card {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            border: 1px solid rgba(255, 255, 255, 0.18);
            border-radius: 20px;
            padding: 1.5rem;
            transition: all 0.3s ease;
            position: relative;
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

        .status-cancelled {
            background: rgba(255, 8, 68, 0.2);
            color: #ff0844;
            border: 1px solid rgba(255, 8, 68, 0.3);
        }

        .booking-info {
            color: white;
            margin-bottom: 1rem;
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

        .card-actions {
            display: flex;
            gap: 0.5rem;
            margin-top: 1rem;
        }

        .btn-edit, .btn-delete {
            flex: 1;
            padding: 0.75rem;
            border: none;
            border-radius: 10px;
            cursor: pointer;
            font-weight: 600;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
        }

        .btn-edit {
            background: linear-gradient(135deg, #00d4ff 0%, #090979 100%);
            color: white;
        }

        .btn-delete {
            background: linear-gradient(135deg, #ff0844 0%, #ffb199 100%);
            color: white;
        }

        .btn-edit:hover, .btn-delete:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.3);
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

        /* Modal Styles */
        .modal {
            display: none;
            position: fixed;
            z-index: 1000;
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
            margin: 5% auto;
            padding: 2rem;
            border: 1px solid rgba(255, 255, 255, 0.18);
            border-radius: 20px;
            width: 90%;
            max-width: 600px;
            color: white;
        }

        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            padding-bottom: 1rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.18);
        }

        .modal-title {
            font-size: 1.5rem;
            font-weight: 700;
        }

        .close-btn {
            background: none;
            border: none;
            color: white;
            font-size: 1.5rem;
            cursor: pointer;
            padding: 0.5rem;
            border-radius: 50%;
            transition: all 0.3s ease;
        }

        .close-btn:hover {
            background: rgba(255, 255, 255, 0.1);
        }

        .form-group {
            margin-bottom: 1.5rem;
        }

        .form-group label {
            display: block;
            color: white;
            font-weight: 600;
            margin-bottom: 0.5rem;
        }

        .form-group input,
        .form-group select {
            width: 100%;
            padding: 1rem;
            border: 2px solid rgba(255, 255, 255, 0.3);
            border-radius: 15px;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            color: white;
            font-size: 1rem;
            transition: all 0.3s ease;
        }

        .form-group input:focus,
        .form-group select:focus {
            outline: none;
            border-color: #00ff88;
            background: rgba(255, 255, 255, 0.15);
            box-shadow: 0 0 25px rgba(0, 255, 136, 0.4);
        }

        .form-group input::placeholder {
            color: rgba(255, 255, 255, 0.7);
        }

        .form-group select option {
            background: rgba(0, 0, 0, 0.9);
            color: white;
        }

        .modal-actions {
            display: flex;
            gap: 1rem;
            justify-content: flex-end;
            margin-top: 2rem;
        }

        .btn-save, .btn-cancel {
            padding: 1rem 2rem;
            border: none;
            border-radius: 15px;
            cursor: pointer;
            font-weight: 600;
            transition: all 0.3s ease;
        }

        .btn-save {
            background: linear-gradient(135deg, #00ff88 0%, #00b4db 100%);
            color: white;
        }

        .btn-cancel {
            background: rgba(255, 255, 255, 0.1);
            color: white;
            border: 1px solid rgba(255, 255, 255, 0.3);
        }

        .btn-save:hover, .btn-cancel:hover {
            transform: translateY(-2px);
        }
    </style>
</head>
<body>
<div class="container">
    <div class="header">
        <div>
            <a href="${pageContext.request.contextPath}/jsp/passenger-dashboard.jsp" class="back-btn">
                <i class="fas fa-arrow-left"></i> Back to Dashboard
            </a>
        </div>
        <h1><i class="fas fa-ticket-alt"></i> My Bookings</h1>
        <div>
            <button class="add-booking-btn" onclick="openAddModal()">
                <i class="fas fa-plus"></i> New Booking
            </button>
        </div>
    </div>

    <% if (errorMessage != null) { %>
    <div class="error-banner">
        <i class="fas fa-exclamation-triangle"></i>
        <span><%= errorMessage %></span>
    </div>
    <% } %>

    <% if (userBookings == null || userBookings.isEmpty()) { %>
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
            SimpleDateFormat dateInputFormat = new SimpleDateFormat("yyyy-MM-dd");

            for (Booking booking : userBookings) {
                String route = booking.getRoute() != null ? booking.getRoute() : "N/A";
                String busId = booking.getBusId() != null ? booking.getBusId() : "N/A";
                String seatNumbers = booking.getSeatNumbers() != null ? booking.getSeatNumbers() : "N/A";
                String contact = booking.getContact() != null ? booking.getContact() : "N/A";
                String status = booking.getStatus() != null ? booking.getStatus() : "PENDING";
                String travelDateStr = booking.getTravelDate() != null ? dateInputFormat.format(booking.getTravelDate()) : "";
        %>
        <div class="booking-card"
             data-booking-id="<%= booking.getBookingId() %>"
             data-bus-id="<%= busId %>"
             data-bus-name="<%= booking.getBusName() != null ? booking.getBusName() : "" %>"
             data-route="<%= route %>"
             data-travel-date="<%= travelDateStr %>"
             data-passengers="<%= booking.getPassengers() %>"
             data-seats="<%= seatNumbers %>"
             data-contact="<%= contact %>"
             data-fare="<%= booking.getTotalFare() %>"
             data-status="<%= status %>">

            <div class="booking-header">
                <div class="booking-id">
                    <i class="fas fa-hashtag"></i> <%= booking.getBookingId() %>
                </div>
                <div class="booking-status status-<%= status.toLowerCase() %>">
                    <%= status %>
                </div>
            </div>

            <div class="booking-info">
                <div class="route-info">
                    <div class="route-text">
                        <i class="fas fa-route"></i> <%= route %>
                    </div>
                </div>

                <div class="info-row">
                    <span class="info-label">
                        <i class="fas fa-bus"></i> Bus ID
                    </span>
                    <span class="info-value"><%= busId %></span>
                </div>

                <div class="info-row">
                    <span class="info-label">
                        <i class="fas fa-calendar"></i> Travel Date
                    </span>
                    <span class="info-value">
                        <%= booking.getTravelDate() != null ? dateFormat.format(booking.getTravelDate()) : "N/A" %>
                    </span>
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
                    <span class="info-value"><%= seatNumbers %></span>
                </div>

                <div class="info-row">
                    <span class="info-label">
                        <i class="fas fa-phone"></i> Contact
                    </span>
                    <span class="info-value"><%= contact %></span>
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

            <div class="card-actions">
                <button class="btn-edit" onclick="editBooking(<%= booking.getBookingId() %>)">
                    <i class="fas fa-edit"></i> Edit
                </button>
                <button class="btn-delete" onclick="deleteBooking(<%= booking.getBookingId() %>)">
                    <i class="fas fa-trash"></i> Cancel
                </button>
            </div>
        </div>
        <% } %>
    </div>
    <% } %>
</div>

<!-- Add/Edit Booking Modal -->
<div id="bookingModal" class="modal">
    <div class="modal-content">
        <div class="modal-header">
            <h2 class="modal-title" id="modalTitle">
                <i class="fas fa-plus"></i> New Booking
            </h2>
            <button class="close-btn" onclick="closeModal()">&times;</button>
        </div>

        <form id="bookingForm">
            <input type="hidden" id="bookingId" name="bookingId">

            <div class="form-group">
                <label for="busId">Bus ID</label>
                <input type="text" id="busId" name="busId" placeholder="e.g., SL-001" required>
            </div>

            <div class="form-group">
                <label for="busName">Bus Name</label>
                <input type="text" id="busName" name="busName" placeholder="e.g., Colombo Express" required>
            </div>

            <div class="form-group">
                <label for="route">Route</label>
                <input type="text" id="route" name="route" placeholder="e.g., Colombo - Kandy" required>
            </div>

            <div class="form-group">
                <label for="travelDate">Travel Date</label>
                <input type="date" id="travelDate" name="travelDate" required>
            </div>

            <div class="form-group">
                <label for="passengers">Passengers</label>
                <input type="number" id="passengers" name="passengers" min="1" max="10" value="1" required>
            </div>

            <div class="form-group">
                <label for="seatNumbers">Seat Numbers</label>
                <input type="text" id="seatNumbers" name="seatNumbers" placeholder="e.g., A1,A2" required>
            </div>

            <div class="form-group">
                <label for="contact">Contact Number</label>
                <input type="tel" id="contact" name="contact" placeholder="e.g., 0771234567" required>
            </div>

            <div class="form-group">
                <label for="totalFare">Total Fare (LKR)</label>
                <input type="number" id="totalFare" name="totalFare" min="100" step="0.01" required>
            </div>

            <div class="form-group">
                <label for="status">Status</label>
                <select id="status" name="status" required>
                    <option value="CONFIRMED">Confirmed</option>
                    <option value="PENDING">Pending</option>
                    <option value="CANCELLED">Cancelled</option>
                </select>
            </div>

            <div class="modal-actions">
                <button type="button" class="btn-cancel" onclick="closeModal()">Cancel</button>
                <button type="submit" class="btn-save" id="saveBtn">Save Booking</button>
            </div>
        </form>
    </div>
</div>

<script>
    let isEditMode = false;

    function openAddModal() {
        isEditMode = false;
        document.getElementById('modalTitle').innerHTML = '<i class="fas fa-plus"></i> New Booking';
        document.getElementById('saveBtn').textContent = 'Create Booking';
        document.getElementById('bookingForm').reset();
        document.getElementById('bookingId').value = '';

        // Set minimum date to today
        const today = new Date().toISOString().split('T')[0];
        document.getElementById('travelDate').setAttribute('min', today);

        document.getElementById('bookingModal').style.display = 'block';
    }

    function editBooking(bookingId) {
        isEditMode = true;
        document.getElementById('modalTitle').innerHTML = '<i class="fas fa-edit"></i> Edit Booking';
        document.getElementById('saveBtn').textContent = 'Update Booking';

        // Get booking data from the data attributes
        const card = document.querySelector(`[data-booking-id="${bookingId}"]`);

        if (!card) {
            alert('Error: Booking not found');
            return;
        }

        // Fill form with data attributes
        document.getElementById('bookingId').value = bookingId;
        document.getElementById('busId').value = card.getAttribute('data-bus-id') || '';
        document.getElementById('busName').value = card.getAttribute('data-bus-name') || '';
        document.getElementById('route').value = card.getAttribute('data-route') || '';
        document.getElementById('travelDate').value = card.getAttribute('data-travel-date') || '';
        document.getElementById('passengers').value = card.getAttribute('data-passengers') || '1';
        document.getElementById('seatNumbers').value = card.getAttribute('data-seats') || '';
        document.getElementById('contact').value = card.getAttribute('data-contact') || '';

        // Parse fare (remove commas and LKR prefix)
        const fareStr = card.getAttribute('data-fare') || '0';
        const fare = parseFloat(fareStr.toString().replace(/,/g, ''));
        document.getElementById('totalFare').value = fare;

        document.getElementById('status').value = card.getAttribute('data-status') || 'PENDING';

        document.getElementById('bookingModal').style.display = 'block';
    }

    function deleteBooking(bookingId) {
        if (!confirm('Are you sure you want to cancel this booking?')) {
            return;
        }

        fetch('${pageContext.request.contextPath}/delete-booking', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded'
            },
            body: 'bookingId=' + bookingId
        })
            .then(response => {
                if (!response.ok) {
                    throw new Error('Network response was not ok');
                }
                return response.json();
            })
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
                alert('Error cancelling booking: ' + error.message);
            });
    }

    function closeModal() {
        document.getElementById('bookingModal').style.display = 'none';
    }

    // Handle form submission
    document.getElementById('bookingForm').addEventListener('submit', function(e) {
        e.preventDefault();

        const formData = new FormData(this);
        const params = new URLSearchParams();

        for (let [key, value] of formData.entries()) {
            params.append(key, value);
        }

        const url = isEditMode ?
            '${pageContext.request.contextPath}/update-booking' :
            '${pageContext.request.contextPath}/process-booking';

        const saveBtn = document.getElementById('saveBtn');
        const originalText = saveBtn.textContent;
        saveBtn.textContent = 'Saving...';
        saveBtn.disabled = true;

        fetch(url, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded'
            },
            body: params.toString()
        })
            .then(response => {
                if (!response.ok) {
                    throw new Error('Network response was not ok');
                }
                return response.json();
            })
            .then(data => {
                if (data.success) {
                    alert(isEditMode ? 'Booking updated successfully!' : 'Booking created successfully!');
                    closeModal();
                    location.reload();
                } else {
                    alert('Error: ' + (data.message || 'Failed to save booking'));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Error saving booking: ' + error.message);
            })
            .finally(() => {
                saveBtn.textContent = originalText;
                saveBtn.disabled = false;
            });
    });

    // Close modal when clicking outside
    window.onclick = function(event) {
        const modal = document.getElementById('bookingModal');
        if (event.target === modal) {
            closeModal();
        }
    }

    // Set minimum date on page load
    document.addEventListener('DOMContentLoaded', function() {
        const today = new Date().toISOString().split('T')[0];
        document.getElementById('travelDate').setAttribute('min', today);
    });
</script>
</body>
</html>