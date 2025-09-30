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
    <title>My Profile - Bus Management</title>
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
                <h1><i class="fas fa-user-circle"></i> My Profile</h1>
            </div>
        </header>

        <div class="profile-container">
            <!-- Profile Card -->
            <div class="profile-card">
                <div class="profile-header">
                    <div class="profile-avatar">
                        <i class="fas fa-user-circle"></i>
                    </div>
                    <div class="profile-info">
                        <h2><%= username %></h2>
                        <span class="user-role">Passenger</span>
                    </div>
                </div>

                <!-- Update Profile Form -->
                <form id="profileForm" class="profile-form" action="${pageContext.request.contextPath}/update-profile" method="post">
                    <div class="form-section">
                        <h3><i class="fas fa-edit"></i> Update Profile Information</h3>
                        
                        <div class="form-group">
                            <label for="fullName">Full Name</label>
                            <input type="text" id="fullName" name="fullName" placeholder="Enter your full name" required>
                        </div>

                        <div class="form-group">
                            <label for="email">Email Address</label>
                            <input type="email" id="email" name="email" placeholder="Enter your email" required>
                        </div>

                        <div class="form-group">
                            <label for="phone">Phone Number</label>
                            <input type="tel" id="phone" name="phone" placeholder="Enter your phone number" required>
                        </div>

                        <div class="form-group">
                            <label for="address">Address</label>
                            <textarea id="address" name="address" rows="3" placeholder="Enter your address"></textarea>
                        </div>

                        <div class="form-group">
                            <label for="dateOfBirth">Date of Birth</label>
                            <input type="date" id="dateOfBirth" name="dateOfBirth">
                        </div>

                        <div class="form-group">
                            <label for="emergencyContact">Emergency Contact</label>
                            <input type="tel" id="emergencyContact" name="emergencyContact" placeholder="Emergency contact number">
                        </div>
                    </div>

                    <!-- Change Password Section -->
                    <div class="form-section">
                        <h3><i class="fas fa-lock"></i> Change Password</h3>
                        
                        <div class="form-group">
                            <label for="currentPassword">Current Password</label>
                            <input type="password" id="currentPassword" name="currentPassword" placeholder="Enter current password">
                        </div>

                        <div class="form-group">
                            <label for="newPassword">New Password</label>
                            <input type="password" id="newPassword" name="newPassword" placeholder="Enter new password">
                        </div>

                        <div class="form-group">
                            <label for="confirmPassword">Confirm New Password</label>
                            <input type="password" id="confirmPassword" name="confirmPassword" placeholder="Confirm new password">
                        </div>
                    </div>

                    <!-- Action Buttons -->
                    <div class="form-actions">
                        <button type="button" class="btn-secondary" onclick="loadProfile()">
                            <i class="fas fa-refresh"></i> Reset
                        </button>
                        <button type="submit" class="btn-primary" id="updateBtn">
                            <i class="fas fa-save"></i> Update Profile
                        </button>
                    </div>
                </form>
            </div>

            <!-- Booking History -->
            <div class="booking-history">
                <h3><i class="fas fa-history"></i> Recent Bookings</h3>
                <div id="bookingList" class="booking-list">
                    <div class="loading">Loading bookings...</div>
                </div>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            loadProfile();
            loadBookings();

            // Form submission
            document.getElementById('profileForm').addEventListener('submit', function(e) {
                e.preventDefault();
                
                const newPassword = document.getElementById('newPassword').value;
                const confirmPassword = document.getElementById('confirmPassword').value;
                
                if (newPassword && newPassword !== confirmPassword) {
                    alert('New passwords do not match!');
                    return;
                }
                
                const updateBtn = document.getElementById('updateBtn');
                updateBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Updating...';
                updateBtn.disabled = true;
                
                // Submit form
                setTimeout(() => {
                    this.submit();
                }, 1000);
            });
        });

        function loadProfile() {
            // Load existing profile data (placeholder)
            document.getElementById('fullName').value = '<%= username %>';
            document.getElementById('email').value = '<%= username %>@example.com';
            document.getElementById('phone').value = '';
            document.getElementById('address').value = '';
            document.getElementById('dateOfBirth').value = '';
            document.getElementById('emergencyContact').value = '';
        }

        function loadBookings() {
            fetch('${pageContext.request.contextPath}/get-user-bookings')
                .then(response => response.json())
                .then(data => {
                    const bookingList = document.getElementById('bookingList');
                    if (data.bookings && data.bookings.length > 0) {
                        bookingList.innerHTML = data.bookings.map(booking => `
                            <div class="booking-item">
                                <div class="booking-info">
                                    <strong>${booking.route}</strong>
                                    <span class="booking-date">${booking.travelDate}</span>
                                </div>
                                <div class="booking-details">
                                    <span class="seats">${booking.passengers} passenger(s)</span>
                                    <span class="fare">LKR ${booking.totalFare}</span>
                                    <span class="status status-${booking.status.toLowerCase()}">${booking.status}</span>
                                </div>
                            </div>
                        `).join('');
                    } else {
                        bookingList.innerHTML = '<div class="no-bookings">No bookings found</div>';
                    }
                })
                .catch(error => {
                    document.getElementById('bookingList').innerHTML = '<div class="error">Failed to load bookings</div>';
                });
        }
    </script>

    <style>
        .profile-container {
            max-width: 800px;
            margin: 20px auto;
            padding: 0 20px;
        }

        .profile-card {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            border-radius: 20px;
            padding: 30px;
            margin-bottom: 30px;
            border: 1px solid rgba(255, 255, 255, 0.2);
        }

        .profile-header {
            display: flex;
            align-items: center;
            margin-bottom: 30px;
            padding-bottom: 20px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }

        .profile-avatar {
            font-size: 60px;
            color: #4CAF50;
            margin-right: 20px;
        }

        .profile-info h2 {
            margin: 0;
            color: white;
            font-size: 24px;
        }

        .user-role {
            color: #4CAF50;
            font-size: 14px;
            padding: 4px 12px;
            background: rgba(76, 175, 80, 0.2);
            border-radius: 12px;
            display: inline-block;
            margin-top: 5px;
        }

        .form-section {
            margin-bottom: 30px;
        }

        .form-section h3 {
            color: white;
            margin-bottom: 20px;
            font-size: 18px;
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-group label {
            display: block;
            color: white;
            margin-bottom: 8px;
            font-weight: 500;
        }

        .form-group input,
        .form-group textarea {
            width: 100%;
            padding: 12px;
            border: 1px solid rgba(255, 255, 255, 0.3);
            border-radius: 8px;
            background: rgba(255, 255, 255, 0.1);
            color: #000000;
            font-size: 14px;
        }

        .form-group input::placeholder,
        .form-group textarea::placeholder {
            color: #000000;
        }

        .form-actions {
            display: flex;
            gap: 15px;
            justify-content: flex-end;
        }

        .btn-primary, .btn-secondary {
            padding: 12px 24px;
            border: none;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .btn-primary {
            background: linear-gradient(135deg, #4CAF50, #45a049);
            color: white;
        }

        .btn-secondary {
            background: rgba(255, 255, 255, 0.1);
            color: white;
            border: 1px solid rgba(255, 255, 255, 0.3);
        }

        .booking-history {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            border-radius: 20px;
            padding: 30px;
            border: 1px solid rgba(255, 255, 255, 0.2);
        }

        .booking-history h3 {
            color: white;
            margin-bottom: 20px;
        }

        .booking-item {
            background: rgba(255, 255, 255, 0.05);
            border-radius: 10px;
            padding: 15px;
            margin-bottom: 10px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .booking-info strong {
            color: white;
            display: block;
        }

        .booking-date {
            color: rgba(255, 255, 255, 0.7);
            font-size: 12px;
        }

        .booking-details {
            display: flex;
            gap: 15px;
            align-items: center;
        }

        .status {
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 12px;
            font-weight: 500;
        }

        .status-confirmed {
            background: rgba(76, 175, 80, 0.2);
            color: #4CAF50;
        }

        .no-bookings, .error, .loading {
            text-align: center;
            color: rgba(255, 255, 255, 0.7);
            padding: 20px;
        }
    </style>
</body>
</html>