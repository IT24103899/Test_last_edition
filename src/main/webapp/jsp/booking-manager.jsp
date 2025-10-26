<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.BookingDAO, model.Booking, java.util.List, java.text.SimpleDateFormat" %>
<%
    // Load all bookings from database
    BookingDAO bookingDAO = new BookingDAO();
    List<Booking> allBookings = null;
    String errorMessage = null;
    
    try {
        allBookings = bookingDAO.getAllBookings();
    } catch (Exception e) {
        errorMessage = "Error loading bookings: " + e.getMessage();
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Booking Manager</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }

        .container {
            max-width: 1400px;
            margin: 0 auto;
        }

        .header-card {
            background: white;
            border-radius: 12px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
            padding: 30px;
            margin-bottom: 30px;
        }

        .header-card h1 {
            color: #333;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .header-card h1 i {
            color: #667eea;
        }

        .button {
            padding: 12px 24px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-size: 14px;
            font-weight: 600;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            transition: all 0.3s ease;
            text-decoration: none;
        }

        .button-primary {
            background-color: #667eea;
            color: white;
        }

        .button-primary:hover {
            background-color: #5568d3;
            transform: translateY(-2px);
            box-shadow: 0 4px 8px rgba(102, 126, 234, 0.3);
        }

        .button-success {
            background-color: #10b981;
            color: white;
        }

        .button-success:hover {
            background-color: #059669;
        }

        .button-warning {
            background-color: #f59e0b;
            color: white;
        }

        .button-warning:hover {
            background-color: #d97706;
        }

        .card {
            background: white;
            border-radius: 12px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
            padding: 30px;
            margin-bottom: 30px;
        }

        .card h2 {
            color: #333;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .card h2 i {
            color: #667eea;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            background: white;
            border-radius: 8px;
            overflow: hidden;
        }

        thead {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        }

        th {
            padding: 16px;
            text-align: left;
            color: white;
            font-weight: 600;
            text-transform: uppercase;
            font-size: 12px;
            letter-spacing: 0.5px;
        }

        td {
            padding: 16px;
            border-bottom: 1px solid #e5e7eb;
            color: #374151;
        }

        tr:hover {
            background-color: #f9fafb;
        }

        tr:last-child td {
            border-bottom: none;
        }

        .status-badge {
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            display: inline-block;
        }

        .status-confirmed {
            background: #d1fae5;
            color: #065f46;
        }

        .status-pending {
            background: #fef3c7;
            color: #92400e;
        }

        .status-cancelled {
            background: #fee2e2;
            color: #991b1b;
        }

        .status-reminded {
            background: #e0e7ff;
            color: #3730a3;
        }

        .action-buttons {
            display: flex;
            gap: 8px;
        }

        .action-buttons .button {
            padding: 8px 16px;
            font-size: 13px;
        }

        .notification {
            position: fixed;
            top: 20px;
            right: 20px;
            padding: 16px 24px;
            border-radius: 8px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.3);
            z-index: 9999;
            display: flex;
            align-items: center;
            gap: 12px;
            animation: slideIn 0.5s ease-out;
            min-width: 300px;
            max-width: 500px;
            font-weight: 600;
            border: 2px solid rgba(255,255,255,0.2);
        }

        .notification-success {
            background: linear-gradient(135deg, #10b981, #059669);
            color: white;
            border-color: #34d399;
        }

        .notification-error {
            background: linear-gradient(135deg, #ef4444, #dc2626);
            color: white;
            border-color: #f87171;
        }

        .notification i {
            font-size: 18px;
        }

        .error-message {
            background: #fee2e2;
            color: #991b1b;
            padding: 16px;
            border-radius: 8px;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 12px;
            border-left: 4px solid #ef4444;
        }

        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #6b7280;
        }

        .empty-state i {
            font-size: 64px;
            color: #d1d5db;
            margin-bottom: 20px;
        }

        .loading {
            pointer-events: none;
            opacity: 0.7;
        }

        @keyframes slideIn {
            0% {
                transform: translateX(400px);
                opacity: 0;
            }
            100% {
                transform: translateX(0);
                opacity: 1;
            }
        }

        @keyframes slideOut {
            0% {
                transform: translateX(0);
                opacity: 1;
            }
            100% {
                transform: translateX(400px);
                opacity: 0;
            }
        }

        @keyframes fadeOut {
            0% {
                opacity: 1;
                transform: scale(1);
            }
            100% {
                opacity: 0;
                transform: scale(0.9);
            }
        }

        .notification.slide-out {
            animation: slideOut 0.5s ease-in forwards;
        }

        .notification.fade-out {
            animation: fadeOut 0.5s ease-in forwards;
        }

        @media (max-width: 768px) {
            .container {
                padding: 10px;
            }

            table {
                font-size: 14px;
            }

            th, td {
                padding: 12px 8px;
            }

            .action-buttons {
                flex-direction: column;
            }

            .button {
                width: 100%;
                justify-content: center;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <!-- Header -->
        <div class="header-card">
            <h1><i class="fas fa-ticket-alt"></i> Booking Manager</h1>
            <div style="display: flex; gap: 10px;">
                <a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp" class="button button-primary">
                    <i class="fas fa-arrow-left"></i> Back to Dashboard
                </a>
                <button onclick="testNotification()" class="button button-success">
                    <i class="fas fa-bell"></i> Test Notification
                </button>
            </div>
        </div>

        <!-- Error Message -->
        <% if (errorMessage != null) { %>
        <div class="error-message">
            <i class="fas fa-exclamation-triangle"></i>
            <span><%= errorMessage %></span>
        </div>
        <% } %>

        <!-- Bookings Table -->
        <div class="card">
            <h2><i class="fas fa-clipboard-list"></i> All Bookings</h2>
            <div id="bookingsContainer">
                <table id="bookingsTable">
                    <thead>
                        <tr>
                            <th>Booking ID</th>
                            <th>User</th>
                            <th>Route</th>
                            <th>Travel Date</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody id="bookingsBody">
                        <% if (allBookings != null && !allBookings.isEmpty()) { 
                            SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
                            for (Booking booking : allBookings) { 
                                String statusClass = "status-" + booking.getStatus().toLowerCase();
                        %>
                        <tr data-booking-id="<%= booking.getBookingId() %>" data-username="<%= booking.getUsername() %>" data-route="<%= booking.getRoute() %>" data-travel-date="<%= dateFormat.format(booking.getTravelDate()) %>">
                            <td>#<%= booking.getBookingId() %></td>
                            <td><%= booking.getUsername() %></td>
                            <td><%= booking.getRoute() %></td>
                            <td><%= dateFormat.format(booking.getTravelDate()) %></td>
                            <td>
                                <span class="status-badge <%= statusClass %>"><%= booking.getStatus() %></span>
                            </td>
                            <td>
                                <% if ("PENDING".equalsIgnoreCase(booking.getStatus()) || "REMINDED".equalsIgnoreCase(booking.getStatus())) { %>
                                <div class="action-buttons">
                                    <button class="button button-success confirm-btn">
                                        <i class="fas fa-check"></i> Confirm
                                    </button>
                                    <% if ("PENDING".equalsIgnoreCase(booking.getStatus())) { %>
                                    <button class="button button-warning remind-btn">
                                        <i class="fas fa-bell"></i> Remind
                                    </button>
                                    <% } %>
                                </div>
                                <% } else { %>
                                <span class="status-badge status-confirmed">
                                    <i class="fas fa-check-circle"></i> <%= booking.getStatus() %>
                                </span>
                                <% } %>
                            </td>
                        </tr>
                        <% } 
                        } else { %>
                        <tr>
                            <td colspan="6" class="empty-state">
                                <i class="fas fa-inbox"></i>
                                <h3>No bookings found</h3>
                                <p>There are currently no bookings to display.</p>
                            </td>
                        </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <script>
        // Get context path for API calls
        const contextPath = '<%= request.getContextPath() %>';
        
        // Show notification function
        function showNotification(message, type = 'success') {
            console.log('Showing notification:', message, 'Type:', type);
            
            // Remove existing notifications with animation
            const existingNotifications = document.querySelectorAll('.notification');
            existingNotifications.forEach(notif => {
                notif.classList.add('slide-out');
                setTimeout(() => {
                    if (notif.parentNode) {
                        notif.remove();
                    }
                }, 300);
            });
            
            // Wait a bit for existing notifications to start sliding out
            setTimeout(() => {
                const notification = document.createElement('div');
                notification.className = `notification notification-${type}`;
                
                const icon = type === 'error' ? 'exclamation-circle' : 
                            type === 'warning' ? 'exclamation-triangle' : 'check-circle';
                
                notification.innerHTML = `
                    <i class="fas fa-${icon}"></i>
                    <span>${message}</span>
                `;
                
                // Add to body
                document.body.appendChild(notification);
                console.log('Notification added to DOM');
                
                // Force reflow to ensure animation works
                notification.offsetHeight;
                
                // Auto-remove after 4 seconds
                setTimeout(() => {
                    if (notification.parentNode) {
                        notification.classList.add('slide-out');
                        setTimeout(() => {
                            if (notification.parentNode) {
                                notification.remove();
                                console.log('Notification removed');
                            }
                        }, 500);
                    }
                }, 4000);
                
            }, 100);
        }
        
        // Test notification function
        function testNotification() {
            console.log('🧪 Testing notification system...');
            showNotification('This is a test notification!', 'success');
            
            // Also test if the DOM elements exist
            console.log('📊 Button counts:');
            console.log('  - Confirm buttons:', document.querySelectorAll('.confirm-btn').length);
            console.log('  - Remind buttons:', document.querySelectorAll('.remind-btn').length);
            console.log('  - Data rows:', document.querySelectorAll('tr[data-booking-id]').length);
            
            // Test the first confirm button if it exists
            const firstConfirmBtn = document.querySelector('.confirm-btn');
            if (firstConfirmBtn) {
                console.log('✅ First confirm button found:', firstConfirmBtn);
                const row = firstConfirmBtn.closest('tr');
                if (row) {
                    console.log('✅ Parent row found:', row.dataset.bookingId);
                } else {
                    console.log('❌ No parent row found for confirm button');
                }
            } else {
                console.log('❌ No confirm buttons found on page');
            }
        }

        // Handle booking confirmation
        function handleConfirmation(row) {
            const bookingId = row.getAttribute('data-booking-id');
            console.log('🎯 Starting handleConfirmation for booking:', bookingId);
            console.log('📋 Full row data:', row.dataset);
            
            if (!bookingId) {
                console.error('❌ No booking ID found on row:', row);
                showNotification('Error: No booking ID found', 'error');
                return;
            }
            
            const actionButtons = row.querySelector('.action-buttons');
            const originalContent = actionButtons ? actionButtons.innerHTML : '';
            
            console.log('🔍 Action buttons found:', !!actionButtons);
            
            if (actionButtons) {
                actionButtons.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Confirming...';
                console.log('⏳ UI updated to show loading state');
            } else {
                console.error('❌ No action buttons found in row');
            }
            
            // Create form data
            const formData = new URLSearchParams();
            formData.append('bookingId', bookingId);
            formData.append('status', 'CONFIRMED');
            
            const apiUrl = contextPath + '/update-booking';
            const requestBody = formData.toString();
            
            console.log('📡 Making API call:');
            console.log('  URL:', apiUrl);
            console.log('  Method: POST');
            console.log('  Body:', requestBody);
            
            // Make API call to confirm booking
            fetch(apiUrl, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: formData
            })
            .then(response => {
                console.log('Response status:', response.status);
                if (!response.ok) {
                    throw new Error(`HTTP ${response.status}: ${response.statusText}`);
                }
                return response.json();
            })
            .then(data => {
                console.log('Response data:', data);
                if (data.success) {
                    // Update the row status
                    const statusCell = row.querySelector('td:nth-child(5)');
                    if (statusCell) {
                        statusCell.innerHTML = '<span class="status-badge status-confirmed">CONFIRMED</span>';
                    }
                    
                    // Remove action buttons
                    const actionCell = row.querySelector('td:last-child');
                    if (actionCell) {
                        actionCell.innerHTML = '<span class="status-badge status-confirmed"><i class="fas fa-check-circle"></i> CONFIRMED</span>';
                    }
                    
                    console.log('About to show success notification');
                    showNotification('Booking #' + bookingId + ' confirmed successfully!', 'success');
                } else {
                    throw new Error(data.message || 'Failed to confirm booking');
                }
            })
            .catch(error => {
                console.error('Error confirming booking:', error);
                // Restore original buttons
                if (actionButtons) {
                    actionButtons.innerHTML = originalContent;
                    // Re-attach event listeners to the restored buttons
                    attachEventListenersToRow(row);
                }
                console.log('About to show error notification');
                showNotification('Error confirming booking: ' + error.message, 'error');
            });
        }

        // Handle reminder
        function handleReminder(row) {
            const bookingId = row.getAttribute('data-booking-id');
            const username = row.getAttribute('data-username');
            const travelDate = row.getAttribute('data-travel-date');
            const route = row.getAttribute('data-route');
            
            console.log('Sending reminder for booking:', bookingId);
            
            const remindButton = row.querySelector('.remind-btn');
            const originalContent = remindButton ? remindButton.innerHTML : '';
            
            if (remindButton) {
                remindButton.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Sending...';
                remindButton.disabled = true;
            }
            
            // Create form data for reminder
            const formData = new URLSearchParams();
            formData.append('action', 'sendReminder');
            formData.append('bookingId', bookingId);
            formData.append('username', username);
            formData.append('route', route);
            formData.append('travelDate', travelDate);
            
            // Make API call to send reminder
            fetch(contextPath + '/notifications', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: formData
            })
            .then(response => {
                console.log('Reminder response status:', response.status);
                if (!response.ok) {
                    throw new Error(`HTTP ${response.status}: ${response.statusText}`);
                }
                return response.json();
            })
            .then(data => {
                console.log('Reminder response data:', data);
                if (data.success) {
                    // Update status to REMINDED
                    const statusCell = row.querySelector('td:nth-child(5)');
                    if (statusCell) {
                        statusCell.innerHTML = '<span class="status-badge status-reminded">REMINDED</span>';
                    }
                    
                    if (remindButton) {
                        remindButton.innerHTML = '<i class="fas fa-check"></i> Reminded';
                        remindButton.className = 'button button-success';
                        remindButton.disabled = true;
                    }
                    
                    console.log('About to show reminder success notification');
                    showNotification('Reminder sent for booking #' + bookingId, 'success');
                } else {
                    throw new Error(data.message || 'Failed to send reminder');
                }
            })
            .catch(error => {
                console.error('Error sending reminder:', error);
                if (remindButton) {
                    remindButton.innerHTML = originalContent;
                    remindButton.disabled = false;
                }
                console.log('About to show reminder error notification');
                showNotification('Error sending reminder: ' + error.message, 'error');
            });
        }

        // Attach event listeners to a specific row
        function attachEventListenersToRow(row) {
            const confirmBtn = row.querySelector('.confirm-btn');
            const remindBtn = row.querySelector('.remind-btn');
            
            console.log(`🔗 Attaching to booking ${row.dataset.bookingId}:`, {
                confirmBtn: !!confirmBtn,
                remindBtn: !!remindBtn
            });
            
            if (confirmBtn) {
                // Remove any existing listeners first
                const newConfirmBtn = confirmBtn.cloneNode(true);
                confirmBtn.parentNode.replaceChild(newConfirmBtn, confirmBtn);
                
                newConfirmBtn.addEventListener('click', function(e) {
                    e.preventDefault();
                    e.stopPropagation();
                    console.log('🎯 CONFIRM BUTTON CLICKED for booking:', row.dataset.bookingId);
                    console.log('📋 Row data:', {
                        bookingId: row.dataset.bookingId,
                        username: row.dataset.username,
                        route: row.dataset.route,
                        travelDate: row.dataset.travelDate
                    });
                    handleConfirmation(row);
                });
                
                console.log('✅ Confirm button listener attached');
            } else {
                console.log('❌ No confirm button found in this row');
            }
            
            if (remindBtn) {
                // Remove any existing listeners first
                const newRemindBtn = remindBtn.cloneNode(true);
                remindBtn.parentNode.replaceChild(newRemindBtn, remindBtn);
                
                newRemindBtn.addEventListener('click', function(e) {
                    e.preventDefault();
                    e.stopPropagation();
                    console.log('🔔 REMIND BUTTON CLICKED for booking:', row.dataset.bookingId);
                    handleReminder(row);
                });
                
                console.log('✅ Remind button listener attached');
            } else {
                console.log('ℹ️ No remind button in this row (may be already confirmed)');
            }
        }

        // Initialize event listeners
        document.addEventListener('DOMContentLoaded', function() {
            console.log('🚀 Booking Manager loaded. Context path:', contextPath);
            
            // Check if we have any bookings loaded
            const allRows = document.querySelectorAll('tr[data-booking-id]');
            const confirmBtns = document.querySelectorAll('.confirm-btn');
            const remindBtns = document.querySelectorAll('.remind-btn');
            
            console.log('📊 DOM Elements found:');
            console.log('  - Booking rows:', allRows.length);
            console.log('  - Confirm buttons:', confirmBtns.length);
            console.log('  - Remind buttons:', remindBtns.length);
            
            if (allRows.length === 0) {
                console.log('⚠️ No booking rows found - check if bookings are loaded from database');
            }
            
            // Attach event listeners to all existing buttons
            allRows.forEach((row, index) => {
                console.log(`🔗 Attaching listeners to row ${index + 1}, booking ID: ${row.dataset.bookingId}`);
                attachEventListenersToRow(row);
            });
            
            console.log('✅ Event listeners attached successfully');
            
            // Verify event listeners are working with a test
            confirmBtns.forEach((btn, index) => {
                console.log(`🔍 Confirm button ${index + 1}:`, btn);
            });
        });

        // Debug function to check if buttons are working
        document.addEventListener('click', function(e) {
            if (e.target.classList.contains('confirm-btn') || 
                e.target.closest('.confirm-btn')) {
                console.log('Confirm button clicked (global listener)');
            }
            if (e.target.classList.contains('remind-btn') || 
                e.target.closest('.remind-btn')) {
                console.log('Remind button clicked (global listener)');
            }
        });
    </script>
</body>
</html>