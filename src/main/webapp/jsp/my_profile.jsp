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
    <title>My Profile - Premium Travel</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 50%, #f093fb 100%);
            --neon-blue: linear-gradient(135deg, #00d4ff 0%, #090979 100%);
            --neon-pink: linear-gradient(135deg, #ff0844 0%, #ffb199 100%);
            --neon-green: linear-gradient(135deg, #00ff88 0%, #00b4db 100%);
            --cosmic-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 25%, #f093fb 50%, #f5576c 75%, #4facfe 100%);
            --glass-bg: rgba(255, 255, 255, 0.1);
            --glass-border: rgba(255, 255, 255, 0.18);
        }

        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: 'Poppins', sans-serif;
            background-image: url('https://images.unsplash.com/photo-1506905925346-21bda4d32df4?ixlib=rb-4.0.3&auto=format&fit=crop&w=2070&q=80');
            background-size: cover;
            background-position: center;
            background-attachment: fixed;
            min-height: 100vh;
            position: relative;
        }

        body::before {
            content: '';
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.85), rgba(118, 75, 162, 0.8), rgba(240, 147, 251, 0.75));
            z-index: -1;
            animation: gradientFlow 12s ease-in-out infinite;
        }

        @keyframes gradientFlow {
            0%, 100% { background: linear-gradient(135deg, rgba(102, 126, 234, 0.85), rgba(118, 75, 162, 0.8)); }
            33% { background: linear-gradient(135deg, rgba(240, 147, 251, 0.8), rgba(245, 87, 108, 0.85)); }
            66% { background: linear-gradient(135deg, rgba(79, 172, 254, 0.8), rgba(0, 242, 254, 0.85)); }
        }

        .container { min-height: 100vh; }

        .header {
            background: var(--glass-bg);
            backdrop-filter: blur(25px);
            border-bottom: 1px solid var(--glass-border);
            padding: 1.5rem 0;
            position: sticky;
            top: 0;
            z-index: 100;
        }

        .header-content {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 2rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .back-btn {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            color: white;
            text-decoration: none;
            background: var(--glass-bg);
            padding: 0.75rem 1.5rem;
            border-radius: 50px;
            border: 1px solid var(--glass-border);
            transition: all 0.3s ease;
            backdrop-filter: blur(15px);
            font-weight: 500;
        }

        .back-btn:hover {
            background: rgba(255, 255, 255, 0.2);
            transform: translateY(-2px);
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }

        .header h1 {
            font-size: 2.2rem;
            font-weight: 800;
            color: white;
            text-shadow: 0 2px 15px rgba(0, 0, 0, 0.3);
        }

        .profile-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 2rem;
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 2rem;
        }

        .profile-main {
            display: flex;
            flex-direction: column;
            gap: 2rem;
        }

        .profile-card {
            background: var(--glass-bg);
            backdrop-filter: blur(25px);
            border-radius: 25px;
            padding: 2.5rem;
            border: 1px solid var(--glass-border);
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.2);
            position: relative;
            overflow: hidden;
        }

        .profile-card::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 4px;
            background: var(--cosmic-gradient);
            border-radius: 25px 25px 0 0;
        }

        .profile-header {
            display: flex;
            align-items: center;
            margin-bottom: 2rem;
            padding-bottom: 1.5rem;
            border-bottom: 1px solid var(--glass-border);
        }

        .profile-avatar {
            width: 100px;
            height: 100px;
            border-radius: 50%;
            background: var(--neon-blue);
            display: flex;
            align-items: center;
            justify-content: center;
            margin-right: 1.5rem;
            border: 4px solid rgba(255, 255, 255, 0.3);
            box-shadow: 0 10px 30px rgba(0, 212, 255, 0.4);
            position: relative;
            overflow: hidden;
            cursor: pointer;
        }

        .profile-avatar img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            border-radius: 50%;
        }

        .profile-avatar i {
            font-size: 3rem;
            color: white;
        }

        .profile-avatar::before {
            content: '';
            position: absolute;
            top: -50%; left: -50%; width: 200%; height: 200%;
            background: linear-gradient(45deg, transparent, rgba(255, 255, 255, 0.3), transparent);
            animation: avatarShine 3s infinite;
        }

        @keyframes avatarShine {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }

        .profile-info h2 {
            font-size: 2rem;
            font-weight: 700;
            color: white;
            margin-bottom: 0.5rem;
            text-shadow: 0 2px 10px rgba(0, 0, 0, 0.3);
        }

        .user-role {
            background: var(--neon-green);
            color: white;
            padding: 0.5rem 1rem;
            border-radius: 25px;
            font-size: 0.8rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            box-shadow: 0 5px 15px rgba(0, 255, 136, 0.4);
        }

        .photo-upload-container {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.7);
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            opacity: 0;
            transition: opacity 0.3s ease;
            border-radius: 50%;
        }

        .profile-avatar:hover .photo-upload-container {
            opacity: 1;
        }

        .photo-upload-text {
            color: white;
            font-size: 0.8rem;
            text-align: center;
            margin-top: 0.5rem;
        }

        .form-section {
            margin-bottom: 2rem;
        }

        .form-section h3 {
            color: white;
            font-size: 1.3rem;
            font-weight: 600;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .form-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 1.5rem;
        }

        .form-group {
            margin-bottom: 1.5rem;
        }

        .form-group.full-width {
            grid-column: 1 / -1;
        }

        .form-group label {
            display: block;
            color: white;
            font-weight: 500;
            margin-bottom: 0.5rem;
            font-size: 0.9rem;
        }

        .form-group input,
        .form-group textarea {
            width: 100%;
            padding: 1rem 1.5rem;
            border: 2px solid rgba(255, 255, 255, 0.3);
            border-radius: 15px;
            background: rgba(255, 255, 255, 0.9);
            backdrop-filter: blur(10px);
            font-size: 1rem;
            font-weight: 500;
            transition: all 0.3s ease;
            color: #333;
        }

        .form-group input:focus,
        .form-group textarea:focus {
            outline: none;
            border-color: #00d4ff;
            background: rgba(255, 255, 255, 1);
            box-shadow: 0 0 25px rgba(0, 212, 255, 0.4);
            transform: translateY(-2px);
        }

        .form-actions {
            display: flex;
            gap: 1rem;
            justify-content: flex-end;
            margin-top: 2rem;
        }

        .btn-primary, .btn-secondary {
            padding: 1rem 2rem;
            border: none;
            border-radius: 15px;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .btn-primary {
            background: var(--neon-blue);
            color: white;
            box-shadow: 0 10px 30px rgba(0, 212, 255, 0.4);
        }

        .btn-primary:hover {
            transform: translateY(-3px) scale(1.05);
            box-shadow: 0 15px 40px rgba(0, 212, 255, 0.6);
        }

        .btn-secondary {
            background: rgba(255, 255, 255, 0.1);
            color: white;
            border: 2px solid var(--glass-border);
            backdrop-filter: blur(10px);
        }

        .btn-secondary:hover {
            background: rgba(255, 255, 255, 0.2);
            transform: translateY(-2px);
        }

        .sidebar-content {
            display: flex;
            flex-direction: column;
            gap: 2rem;
        }

        .stats-card {
            background: var(--glass-bg);
            backdrop-filter: blur(25px);
            border-radius: 20px;
            padding: 2rem;
            border: 1px solid var(--glass-border);
            text-align: center;
        }

        .stats-card h3 {
            color: white;
            font-size: 1.1rem;
            margin-bottom: 1rem;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 1rem;
        }

        .stat-item {
            background: rgba(255, 255, 255, 0.1);
            padding: 1rem;
            border-radius: 15px;
            text-align: center;
        }

        .stat-number {
            font-size: 1.5rem;
            font-weight: 700;
            color: white;
            display: block;
        }

        .stat-label {
            font-size: 0.8rem;
            color: rgba(255, 255, 255, 0.7);
            text-transform: uppercase;
        }

        .booking-history {
            background: var(--glass-bg);
            backdrop-filter: blur(25px);
            border-radius: 20px;
            padding: 2rem;
            border: 1px solid var(--glass-border);
        }

        .booking-history h3 {
            color: white;
            font-size: 1.3rem;
            font-weight: 600;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .booking-item {
            background: rgba(255, 255, 255, 0.1);
            border-radius: 15px;
            padding: 1.5rem;
            margin-bottom: 1rem;
            border: 1px solid rgba(255, 255, 255, 0.1);
            transition: all 0.3s ease;
        }

        .booking-item:hover {
            background: rgba(255, 255, 255, 0.15);
            transform: translateY(-2px);
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.1);
        }

        .booking-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 0.5rem;
        }

        .booking-route {
            font-size: 1.1rem;
            font-weight: 600;
            color: white;
        }

        .booking-status {
            padding: 0.3rem 0.8rem;
            border-radius: 15px;
            font-size: 0.8rem;
            font-weight: 600;
            text-transform: uppercase;
        }

        .status-confirmed {
            background: rgba(0, 255, 136, 0.2);
            color: #00ff88;
        }

        .status-completed {
            background: rgba(0, 212, 255, 0.2);
            color: #00d4ff;
        }

        .booking-details {
            display: flex;
            justify-content: space-between;
            color: rgba(255, 255, 255, 0.8);
            font-size: 0.9rem;
        }

        .no-bookings, .loading, .error {
            text-align: center;
            color: rgba(255, 255, 255, 0.7);
            padding: 2rem;
            font-style: italic;
        }

        .file-input {
            display: none;
        }

        .upload-btn {
            background: rgba(255, 255, 255, 0.2);
            color: white;
            border: none;
            border-radius: 50%;
            width: 40px;
            height: 40px;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .upload-btn:hover {
            background: rgba(255, 255, 255, 0.3);
            transform: scale(1.1);
        }

        @media (max-width: 768px) {
            .profile-container {
                grid-template-columns: 1fr;
                padding: 1rem;
            }

            .form-grid {
                grid-template-columns: 1fr;
            }

            .profile-header {
                flex-direction: column;
                text-align: center;
            }

            .profile-avatar {
                margin-right: 0;
                margin-bottom: 1rem;
            }

            .form-actions {
                flex-direction: column;
            }
        }
    </style>
</head>
<body>
<%@ include file="includes/passenger-navbar.jsp" %>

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
        <!-- Main Profile Section -->
        <div class="profile-main">
            <div class="profile-card">
                <div class="profile-header">
                    <div class="profile-avatar" id="avatarContainer">
                        <i class="fas fa-user" id="avatarIcon"></i>
                        <div class="photo-upload-container">
                            <label for="photoUpload" class="upload-btn">
                                <i class="fas fa-camera"></i>
                            </label>
                            <div class="photo-upload-text">Change Photo</div>
                        </div>
                        <input type="file" id="photoUpload" class="file-input" accept="image/*">
                    </div>
                    <div class="profile-info">
                        <h2><%= username %></h2>
                        <span class="user-role">Premium Passenger</span>
                    </div>
                </div>

                <!-- Update Profile Form -->
                <form id="profileForm" class="profile-form" action="${pageContext.request.contextPath}/update-profile" method="post" enctype="multipart/form-data">
                    <input type="hidden" id="profilePhotoData" name="profilePhotoData">

                    <div class="form-section">
                        <h3><i class="fas fa-edit"></i> Personal Information</h3>

                        <div class="form-grid">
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
                                <input type="tel" id="phone" name="phone" placeholder="+94 XX XXX XXXX" required>
                            </div>

                            <div class="form-group">
                                <label for="dateOfBirth">Date of Birth</label>
                                <input type="date" id="dateOfBirth" name="dateOfBirth">
                            </div>

                            <div class="form-group full-width">
                                <label for="address">Address</label>
                                <textarea id="address" name="address" rows="3" placeholder="Enter your complete address"></textarea>
                            </div>

                            <div class="form-group">
                                <label for="emergencyContact">Emergency Contact</label>
                                <input type="tel" id="emergencyContact" name="emergencyContact" placeholder="Emergency contact number">
                            </div>
                        </div>
                    </div>

                    <!-- Change Password Section -->
                    <div class="form-section">
                        <h3><i class="fas fa-shield-alt"></i> Security Settings</h3>

                        <div class="form-grid">
                            <div class="form-group full-width">
                                <label for="currentPassword">Current Password</label>
                                <input type="password" id="currentPassword" name="currentPassword" placeholder="Enter current password">
                            </div>

                            <div class="form-group">
                                <label for="newPassword">New Password</label>
                                <input type="password" id="newPassword" name="newPassword" placeholder="Enter new password">
                            </div>

                            <div class="form-group">
                                <label for="confirmPassword">Confirm Password</label>
                                <input type="password" id="confirmPassword" name="confirmPassword" placeholder="Confirm new password">
                            </div>
                        </div>
                    </div>

                    <!-- Action Buttons -->
                    <div class="form-actions">
                        <button type="button" class="btn-secondary" onclick="loadProfile()">
                            <i class="fas fa-undo"></i> Reset Changes
                        </button>
                        <button type="submit" class="btn-primary" id="updateBtn">
                            <i class="fas fa-save"></i> Save Changes
                        </button>
                    </div>
                </form>
            </div>
        </div>

        <!-- Sidebar Content -->
        <div class="sidebar-content">
            <!-- Profile Stats -->
            <div class="stats-card">
                <h3><i class="fas fa-chart-line"></i> Account Statistics</h3>
                <div class="stats-grid">
                    <div class="stat-item">
                        <span class="stat-number" id="totalBookings">12</span>
                        <span class="stat-label">Total Trips</span>
                    </div>
                    <div class="stat-item">
                        <span class="stat-number" id="totalSpent">LKR 45,750</span>
                        <span class="stat-label">Total Spent</span>
                    </div>
                    <div class="stat-item">
                        <span class="stat-number" id="memberSince">2023</span>
                        <span class="stat-label">Member Since</span>
                    </div>
                    <div class="stat-item">
                        <span class="stat-number" id="loyaltyPoints">1,250</span>
                        <span class="stat-label">Loyalty Points</span>
                    </div>
                </div>
            </div>

            <!-- Recent Bookings -->
            <div class="booking-history">
                <h3><i class="fas fa-history"></i> Recent Bookings</h3>
                <div id="bookingList" class="booking-list">
                    <div class="loading">Loading bookings...</div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    document.addEventListener('DOMContentLoaded', function() {
        loadProfile();
        loadBookings();

        // Photo upload functionality
        const photoUpload = document.getElementById('photoUpload');
        const avatarContainer = document.getElementById('avatarContainer');
        const avatarIcon = document.getElementById('avatarIcon');

        photoUpload.addEventListener('change', function(e) {
            if (this.files && this.files[0]) {
                const reader = new FileReader();

                reader.onload = function(e) {
                    // Create image element
                    const img = document.createElement('img');
                    img.src = e.target.result;
                    img.alt = 'Profile Photo';

                    // Remove the icon if it exists
                    if (avatarIcon) {
                        avatarIcon.style.display = 'none';
                    }

                    // Remove existing image if any
                    const existingImg = avatarContainer.querySelector('img');
                    if (existingImg) {
                        avatarContainer.removeChild(existingImg);
                    }

                    // Add the new image
                    avatarContainer.insertBefore(img, avatarContainer.firstChild);

                    // Store the image data in hidden field for form submission
                    document.getElementById('profilePhotoData').value = e.target.result;
                };

                reader.readAsDataURL(this.files[0]);
            }
        });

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
        // Simulate loading with mock data
        setTimeout(() => {
            const mockBookings = [
                {
                    route: 'Colombo → Kandy',
                    travelDate: '2024-01-15',
                    passengers: 2,
                    totalFare: 3500,
                    status: 'Confirmed'
                },
                {
                    route: 'Galle → Colombo',
                    travelDate: '2024-01-10',
                    passengers: 1,
                    totalFare: 1750,
                    status: 'Completed'
                },
                {
                    route: 'Kandy → Jaffna',
                    travelDate: '2024-01-05',
                    passengers: 3,
                    totalFare: 6000,
                    status: 'Completed'
                }
            ];

            const bookingList = document.getElementById('bookingList');
            if (mockBookings.length > 0) {
                bookingList.innerHTML = mockBookings.map(booking => `
                        <div class="booking-item">
                            <div class="booking-header">
                                <span class="booking-route">${booking.route}</span>
                                <span class="booking-status status-${booking.status.toLowerCase()}">${booking.status}</span>
                            </div>
                            <div class="booking-details">
                                <span>${booking.travelDate}</span>
                                <span>${booking.passengers} passenger(s)</span>
                                <span>LKR ${booking.totalFare.toLocaleString()}</span>
                            </div>
                        </div>
                    `).join('');
            } else {
                bookingList.innerHTML = '<div class="no-bookings">No bookings found</div>';
            }
        }, 1000);
    }
</script>

<%@ include file="includes/footer.jsp" %>
</body>
</html>