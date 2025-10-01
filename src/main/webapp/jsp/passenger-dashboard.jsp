<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.BookingDAO, model.Booking, java.util.List" %>
<%
    // Check if user is logged in and is a passenger
    String userRole = (String) session.getAttribute("userRole");
    if (session.getAttribute("loggedInUser") == null || !"passenger".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
    
    // Load actual booking data
    String currentUser = (String) session.getAttribute("loggedInUser");
    BookingDAO bookingDAO = new BookingDAO();
    List<Booking> userBookings = bookingDAO.getBookingsByUsername(currentUser);
    
    // Calculate stats
    int totalBookings = userBookings.size();
    double totalSpent = 0;
    for (Booking booking : userBookings) {
        totalSpent += booking.getTotalFare();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Passenger Dashboard</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800;900&display=swap">
    <style>
        :root {
            --primary-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 50%, #f093fb 100%);
            --neon-blue: linear-gradient(135deg, #00d4ff 0%, #090979 100%);
            --neon-pink: linear-gradient(135deg, #ff0844 0%, #ffb199 100%);
            --neon-green: linear-gradient(135deg, #00ff88 0%, #00b4db 100%);
            --cosmic-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 25%, #f093fb 50%, #f5576c 75%, #4facfe 100%);
        }
        
        * { margin: 0; padding: 0; box-sizing: border-box; }
        
        body {
            font-family: 'Poppins', sans-serif;
            background: var(--cosmic-gradient);
            min-height: 100vh;
            animation: backgroundShift 10s ease-in-out infinite;
        }
        
        @keyframes backgroundShift {
            0%, 100% { background: var(--cosmic-gradient); }
            25% { background: linear-gradient(135deg, #ff6b6b 0%, #feca57 25%, #48dbfb 50%, #ff9ff3 75%, #54a0ff 100%); }
            50% { background: linear-gradient(135deg, #a29bfe 0%, #fd79a8 25%, #fdcb6e 50%, #00b894 75%, #0984e3 100%); }
            75% { background: linear-gradient(135deg, #00cec9 0%, #55a3ff 25%, #fd79a8 50%, #fdcb6e 75%, #6c5ce7 100%); }
        }
        
        .dashboard { display: flex; min-height: 100vh; }
        
        .sidebar {
            width: 280px;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            position: fixed;
            height: 100vh;
            overflow-y: auto;
            box-shadow: 0 8px 32px rgba(31, 38, 135, 0.37);
            border-right: 1px solid rgba(255, 255, 255, 0.18);
            border-radius: 0 25px 25px 0;
        }
        
        .sidebar h2 {
            padding: 2rem 1.5rem;
            font-size: 1.4rem;
            font-weight: 800;
            text-align: center;
            background: var(--neon-blue);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            animation: titlePulse 3s ease-in-out infinite;
        }
        
        @keyframes titlePulse {
            0%, 100% { background: var(--neon-blue); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
            50% { background: var(--neon-pink); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
        }
        
        .sidebar ul { list-style: none; padding: 1rem 0; }
        .sidebar li { margin: 0.25rem 0; }
        
        .sidebar a {
            display: flex;
            align-items: center;
            padding: 1rem 1.5rem;
            color: rgba(255, 255, 255, 0.8);
            text-decoration: none;
            border-radius: 12px;
            margin: 0 1rem;
            font-weight: 500;
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
        }
        
        .sidebar a::before {
            content: '';
            position: absolute;
            top: 0; left: -100%; width: 100%; height: 100%;
            background: var(--neon-blue);
            transition: all 0.3s ease;
            z-index: -1;
            border-radius: 12px;
        }
        
        .sidebar a:hover::before { left: 0; }
        .sidebar a:hover {
            color: white;
            transform: translateX(8px) scale(1.02);
            box-shadow: 0 0 25px rgba(0, 212, 255, 0.6);
        }
        
        .sidebar a i { margin-right: 1rem; width: 20px; font-size: 1.1rem; }
        
        .main-content {
            flex: 1;
            margin-left: 280px;
            min-height: 100vh;
        }
        
        .header {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            padding: 2rem 2.5rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid rgba(255, 255, 255, 0.18);
            border-radius: 0 0 2rem 2rem;
            margin: 0 1rem 1rem 1rem;
            border: 1px solid rgba(255, 255, 255, 0.18);
        }
        
        .header h1 {
            font-size: 2.5rem;
            font-weight: 900;
            background: var(--cosmic-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            animation: titleShimmer 4s ease-in-out infinite;
        }
        
        @keyframes titleShimmer {
            0%, 100% { background: var(--cosmic-gradient); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
            25% { background: var(--neon-pink); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
            50% { background: var(--neon-green); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
            75% { background: var(--neon-blue); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
        }
        
        .user-info {
            display: flex;
            align-items: center;
            gap: 1rem;
            font-weight: 600;
            color: white;
            background: rgba(255, 255, 255, 0.1);
            padding: 0.75rem 1.5rem;
            border-radius: 50px;
            backdrop-filter: blur(15px);
            border: 1px solid rgba(255, 255, 255, 0.18);
        }
        
        .avatar {
            width: 48px; height: 48px;
            border-radius: 50%;
            background: var(--neon-blue);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: 700;
            font-size: 1.2rem;
            border: 2px solid rgba(255, 255, 255, 0.3);
        }
        
        .role-badge.passenger {
            padding: 0.5rem 1rem;
            border-radius: 25px;
            font-size: 0.75rem;
            font-weight: 700;
            text-transform: uppercase;
            background: var(--neon-green);
            color: white;
            border: 1px solid rgba(255, 255, 255, 0.3);
        }
        
        .stats-container {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 1.5rem;
            padding: 2rem;
            margin: 0 1rem;
        }
        
        .stat-card {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            border-radius: 20px;
            padding: 2rem;
            border: 1px solid rgba(255, 255, 255, 0.18);
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 1.5rem;
            position: relative;
            overflow: hidden;
        }
        
        .stat-card:hover {
            transform: translateY(-15px) scale(1.05);
            box-shadow: 0 20px 60px rgba(31, 38, 135, 0.5);
            background: rgba(255, 255, 255, 0.15);
        }
        
        .stat-icon {
            width: 80px; height: 80px;
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            color: white;
            border: 2px solid rgba(255, 255, 255, 0.2);
        }
        
        .stat-icon.bookings { background: var(--neon-pink); }
        .stat-icon.buses { background: var(--neon-green); }
        .stat-icon.users { background: var(--neon-blue); }
        .stat-icon.revenue { background: linear-gradient(135deg, #fdcb6e 0%, #e17055 100%); }
        
        .stat-info h3 {
            font-size: 0.9rem;
            color: rgba(255, 255, 255, 0.8);
            font-weight: 600;
            margin-bottom: 0.5rem;
            text-transform: uppercase;
        }
        
        .stat-number {
            font-size: 2.5rem;
            font-weight: 900;
            background: var(--cosmic-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        
        .stat-trend {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-size: 0.8rem;
            font-weight: 600;
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            margin-top: 0.5rem;
            background: rgba(0, 255, 136, 0.1);
            color: #00ff88;
        }
        
        .content-section {
            margin: 2rem;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            border-radius: 20px;
            padding: 2rem;
            border: 1px solid rgba(255, 255, 255, 0.18);
        }
        
        .content-section h2 {
            font-size: 1.5rem;
            font-weight: 800;
            color: white;
            margin-bottom: 1.5rem;
            padding-bottom: 1rem;
            border-bottom: 2px solid rgba(255, 255, 255, 0.18);
        }
        
        .quick-actions {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 1.5rem;
            margin-top: 1.5rem;
        }
        
        .action-card {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            border-radius: 16px;
            padding: 2rem;
            border: 1px solid rgba(255, 255, 255, 0.18);
            text-align: center;
            transition: all 0.3s ease;
        }
        
        .action-card:hover {
            transform: translateY(-8px) scale(1.05);
            background: rgba(255, 255, 255, 0.15);
        }
        
        .action-icon {
            width: 60px; height: 60px;
            border-radius: 15px;
            background: var(--neon-blue);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            color: white;
            margin: 0 auto 1rem;
            border: 2px solid rgba(255, 255, 255, 0.3);
        }
        
        .action-card h3 {
            font-size: 1.2rem;
            font-weight: 700;
            color: white;
            margin-bottom: 0.5rem;
        }
        
        .action-card p {
            color: rgba(255, 255, 255, 0.8);
            margin-bottom: 1.5rem;
            font-size: 0.9rem;
        }
        
        .action-btn {
            display: inline-block;
            padding: 0.75rem 1.5rem;
            background: var(--neon-blue);
            color: white;
            text-decoration: none;
            border-radius: 25px;
            font-weight: 600;
            border: 1px solid rgba(255, 255, 255, 0.3);
            transition: all 0.3s ease;
        }
        
        .action-btn:hover {
            transform: translateY(-3px) scale(1.08);
            background: var(--neon-green);
            box-shadow: 0 0 30px rgba(0, 255, 136, 0.8);
        }
        
        .activity-list {
            display: flex;
            flex-direction: column;
            gap: 1rem;
        }
        
        .activity-item {
            display: flex;
            align-items: flex-start;
            gap: 1rem;
            padding: 1rem;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 12px;
            border: 1px solid rgba(255, 255, 255, 0.18);
            backdrop-filter: blur(15px);
            transition: all 0.3s ease;
        }
        
        .activity-item:hover {
            transform: translateX(8px) scale(1.02);
            background: rgba(255, 255, 255, 0.15);
        }
        
        .activity-icon {
            width: 40px; height: 40px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 1rem;
            border: 1px solid rgba(255, 255, 255, 0.3);
        }
        
        .activity-icon.success { background: var(--neon-green); }
        .activity-icon.info { background: var(--neon-blue); }
        .activity-icon.warning { background: linear-gradient(135deg, #fdcb6e 0%, #e17055 100%); }
        
        .activity-content h4 {
            font-size: 1rem;
            font-weight: 600;
            color: white;
            margin-bottom: 0.25rem;
        }
        
        .activity-content p {
            color: rgba(255, 255, 255, 0.8);
            font-size: 0.9rem;
            margin-bottom: 0.5rem;
        }
        
        .activity-time {
            color: rgba(255, 255, 255, 0.6);
            font-size: 0.8rem;
        }
        
        .notification-bell {
            cursor: pointer;
            padding: 0.5rem;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid rgba(255, 255, 255, 0.2);
            transition: all 0.3s ease;
        }
        
        .notification-bell:hover {
            background: rgba(255, 255, 255, 0.2);
            transform: scale(1.1);
        }
        
        .success-message {
            background: var(--neon-green) !important;
            border: 1px solid rgba(255, 255, 255, 0.3) !important;
            backdrop-filter: blur(15px);
        }
        
        .notification-bell {
            position: relative;
            cursor: pointer;
            margin-right: 15px;
            padding: 10px;
            border-radius: 50%;
            background: rgba(255,255,255,0.1);
            transition: all 0.3s;
        }
        
        .notification-bell:hover {
            background: rgba(255,255,255,0.2);
        }
        
        .notification-count {
            position: absolute;
            top: -5px;
            right: -5px;
            background: #ff4757;
            color: white;
            border-radius: 50%;
            width: 20px;
            height: 20px;
            font-size: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
        }
        
        .notification-panel {
            position: fixed;
            top: 80px;
            right: 20px;
            width: 400px;
            max-height: 500px;
            background: white;
            border-radius: 10px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
            z-index: 1000;
            overflow: hidden;
        }
        
        .notification-header {
            background: #667eea;
            color: white;
            padding: 15px 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .close-btn {
            background: none;
            border: none;
            color: white;
            font-size: 24px;
            cursor: pointer;
        }
        
        .notification-list {
            max-height: 400px;
            overflow-y: auto;
            padding: 10px;
        }
        
        .notification-item {
            padding: 15px;
            border-bottom: 1px solid #eee;
            border-left: 4px solid #667eea;
        }
        
        .notification-item:last-child {
            border-bottom: none;
        }
        
        .notification-title {
            font-weight: bold;
            margin-bottom: 5px;
        }
        
        .notification-response {
            background: #f8f9fa;
            padding: 10px;
            border-radius: 5px;
            margin: 10px 0;
        }
        
        .notification-date {
            font-size: 12px;
            color: #666;
        }
        
        @media (max-width: 768px) {
            .sidebar { width: 100%; position: relative; }
            .main-content { margin-left: 0; }
            .stats-container { grid-template-columns: 1fr; padding: 1rem; margin: 0; }
            .stat-card { flex-direction: column; text-align: center; }
            .header { flex-direction: column; gap: 1rem; margin: 0; border-radius: 0; }
            .content-section { margin: 1rem; }
            .notification-panel { width: 90%; right: 5%; }
        }
    </style>
</head>
<body>
    <div class="dashboard">
        <div class="sidebar">
            <h2>Bus Booking System</h2>
            <ul>
                <li><a href="${pageContext.request.contextPath}/jsp/passenger-dashboard.jsp"><i class="fas fa-home"></i> Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/search-bus.jsp"><i class="fas fa-search"></i> Search Buses</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/booking.jsp"><i class="fas fa-ticket-alt"></i> My Bookings</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/feedback.jsp"><i class="fas fa-comment-alt"></i> Give Feedback</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/my_profile.jsp"><i class="fas fa-user-circle"></i> My Profile</a></li>
                <li><a href="${pageContext.request.contextPath}/logout"><i class="fas fa-sign-out-alt"></i> Logout</a></li>
            </ul>
        </div>
        
        <div class="main-content">
            <div class="header">
                <h1>Welcome Back!</h1>
                <div class="user-info">
                    <div class="notification-bell" onclick="toggleNotifications()">
                        <i class="fas fa-bell"></i>
                        <span class="notification-count" id="notificationCount" style="display: none;">0</span>
                    </div>
                    <div class="avatar"><%= session.getAttribute("userFullName") != null ? session.getAttribute("userFullName").toString().charAt(0) : "P" %></div>
                    <span><%= session.getAttribute("userFullName") %></span>
                    <span class="role-badge passenger">Passenger</span>
                </div>
            </div>
            
            <% String successMessage = (String) session.getAttribute("successMessage"); %>
            <% if (successMessage != null) { %>
                <div class="success-message" style="background: #10b981; color: white; padding: 1rem; border-radius: 8px; margin-bottom: 1rem; text-align: center;">
                    <i class="fas fa-check-circle"></i> <%= successMessage %>
                </div>
                <% session.removeAttribute("successMessage"); %>
            <% } %>
            
            <div class="stats-container">
                <div class="stat-card bookings">
                    <div class="stat-icon bookings">
                        <i class="fas fa-ticket-alt"></i>
                    </div>
                    <div class="stat-info">
                        <h3>My Bookings</h3>
                        <p class="stat-number" id="myBookings"><%= totalBookings %></p>
                        <div class="stat-trend up">
                            <i class="fas fa-arrow-up"></i>
                            <span>This month</span>
                        </div>
                    </div>
                </div>
                
                <div class="stat-card buses">
                    <div class="stat-icon buses">
                        <i class="fas fa-bus"></i>
                    </div>
                    <div class="stat-info">
                        <h3>Available Routes</h3>
                        <p class="stat-number" id="availableRoutes">0</p>
                        <div class="stat-trend up">
                            <i class="fas fa-route"></i>
                            <span>Active routes</span>
                        </div>
                    </div>
                </div>
                
                <div class="stat-card users">
                    <div class="stat-icon users">
                        <i class="fas fa-users"></i>
                    </div>
                    <div class="stat-info">
                        <h3>Fellow Travelers</h3>
                        <p class="stat-number" id="totalUsers">0</p>
                        <div class="stat-trend up">
                            <i class="fas fa-user-friends"></i>
                            <span>Community</span>
                        </div>
                    </div>
                </div>
                
                <div class="stat-card revenue">
                    <div class="stat-icon revenue">
                        <i class="fas fa-wallet"></i>
                    </div>
                    <div class="stat-info">
                        <h3>Total Spent</h3>
                        <p class="stat-number" id="totalSpent">LKR <%= String.format("%.0f", totalSpent) %></p>
                        <div class="stat-trend up">
                            <i class="fas fa-wallet"></i>
                            <span>All time</span>
                        </div>
                    </div>
                </div>
            </div>
            
            <div class="content-section">
                <h2>Quick Actions</h2>
                <div class="quick-actions">
                    <div class="action-card">
                        <div class="action-icon">
                            <i class="fas fa-search"></i>
                        </div>
                        <h3>Find Buses</h3>
                        <p>Search for available buses and routes</p>
                        <a href="${pageContext.request.contextPath}/jsp/search-bus.jsp" class="action-btn">Search Now</a>
                    </div>
                    
                    <div class="action-card">
                        <div class="action-icon">
                            <i class="fas fa-history"></i>
                        </div>
                        <h3>Booking History</h3>
                        <p>View your past and upcoming bookings</p>
                        <a href="${pageContext.request.contextPath}/jsp/booking-history.jsp" class="action-btn">View History</a>
                    </div>
                    
                    <div class="action-card">
                        <div class="action-icon">
                            <i class="fas fa-user-edit"></i>
                        </div>
                        <h3>My Profile</h3>
                        <p>Manage your account and view booking history</p>
                        <a href="${pageContext.request.contextPath}/jsp/my_profile.jsp" class="action-btn">View Profile</a>
                    </div>
                </div>
            </div>
            
            <div class="content-section">
                <h2>Recent Activity</h2>
                <div class="activity-list">
                    <div class="activity-item">
                        <div class="activity-icon success">
                            <i class="fas fa-check"></i>
                        </div>
                        <div class="activity-content">
                            <h4>Booking Confirmed</h4>
                            <p>Your booking for Route A-B has been confirmed</p>
                            <span class="activity-time">2 hours ago</span>
                        </div>
                    </div>
                    
                    <div class="activity-item">
                        <div class="activity-icon info">
                            <i class="fas fa-info"></i>
                        </div>
                        <div class="activity-content">
                            <h4>Profile Updated</h4>
                            <p>Your profile information has been updated successfully</p>
                            <span class="activity-time">1 day ago</span>
                        </div>
                    </div>
                    
                    <div class="activity-item">
                        <div class="activity-icon warning">
                            <i class="fas fa-clock"></i>
                        </div>
                        <div class="activity-content">
                            <h4>Booking Reminder</h4>
                            <p>Your bus departs in 2 hours. Don't forget!</p>
                            <span class="activity-time">3 days ago</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Notification Panel -->
    <div id="notificationPanel" class="notification-panel" style="display: none;">
        <div class="notification-header">
            <h3>Feedback Responses</h3>
            <button onclick="closeNotifications()" class="close-btn">&times;</button>
        </div>
        <div id="notificationList" class="notification-list">
            <div class="loading">Loading notifications...</div>
        </div>
    </div>
    
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Simulate loading stats
            document.getElementById('myBookings').textContent = '5';
            document.getElementById('availableRoutes').textContent = '12';
            document.getElementById('totalUsers').textContent = '1,234';
            document.getElementById('totalSpent').textContent = 'LKR 15,750';
        });
        
        function toggleNotifications() {
            const panel = document.getElementById('notificationPanel');
            panel.style.display = panel.style.display === 'none' ? 'block' : 'none';
        }
        
        function closeNotifications() {
            document.getElementById('notificationPanel').style.display = 'none';
        }
    </script>
</body>
</html>tificationContent" class="notification-content">
            <!-- Notifications will be loaded here -->
        </div>
    </div>
    
    <script>
        // Load notifications on page load
        document.addEventListener('DOMContentLoaded', function() {
            loadNotifications();
            loadDashboardStats();
        });
        
        function loadNotifications() {
            fetch('${pageContext.request.contextPath}/get-notifications')
                .then(response => response.json())
                .then(data => {
                    const count = data.length;
                    const countElement = document.getElementById('notificationCount');
                    if (count > 0) {
                        countElement.textContent = count;
                        countElement.style.display = 'flex';
                    }
                    
                    const content = document.getElementById('notificationContent');
                    if (count === 0) {
                        content.innerHTML = '<p class="no-notifications">No new notifications</p>';
                    } else {
                        content.innerHTML = data.map(notification => 
                            '<div class="notification-item">' +
                                '<h4>' + notification.feedbackSubject + '</h4>' +
                                '<p>' + notification.adminResponse + '</p>' +
                                '<small>Responded by: ' + notification.respondedByName + '</small>' +
                            '</div>'
                        ).join('');
                    }
                })
                .catch(error => console.error('Error loading notifications:', error));
        }
        
        function loadDashboardStats() {
            // Simulate loading stats - replace with actual API calls
            document.getElementById('myBookings').textContent = '5';
            document.getElementById('availableRoutes').textContent = '12';
            document.getElementById('totalUsers').textContent = '1,234';
            document.getElementById('totalSpent').textContent = 'LKR 15,750';
        }
        
        function toggleNotifications() {
            const panel = document.getElementById('notificationPanel');
            panel.style.display = panel.style.display === 'none' ? 'block' : 'none';
        }
        
        function closeNotifications() {
            document.getElementById('notificationPanel').style.display = 'none';
        }
    </script>
</body>
</html>ificationList" class="notification-list">
            <div class="loading">Loading notifications...</div>
        </div>
    </div>
    
    <style>
        .notification-bell {
            position: relative;
            cursor: pointer;
            margin-right: 15px;
            padding: 10px;
            border-radius: 50%;
            background: rgba(255,255,255,0.1);
            transition: all 0.3s;
        }
        
        .notification-bell:hover {
            background: rgba(255,255,255,0.2);
        }
        
        .notification-count {
            position: absolute;
            top: -5px;
            right: -5px;
            background: #ff4757;
            color: white;
            border-radius: 50%;
            width: 20px;
            height: 20px;
            font-size: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
        }
        
        .notification-panel {
            position: fixed;
            top: 80px;
            right: 20px;
            width: 400px;
            max-height: 500px;
            background: white;
            border-radius: 10px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
            z-index: 1000;
            overflow: hidden;
        }
        
        .notification-header {
            background: #667eea;
            color: white;
            padding: 15px 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .close-btn {
            background: none;
            border: none;
            color: white;
            font-size: 24px;
            cursor: pointer;
        }
        
        .notification-list {
            max-height: 400px;
            overflow-y: auto;
            padding: 10px;
        }
        
        .notification-item {
            padding: 15px;
            border-bottom: 1px solid #eee;
            border-left: 4px solid #667eea;
        }
        
        .notification-item:last-child {
            border-bottom: none;
        }
        
        .notification-title {
            font-weight: bold;
            margin-bottom: 5px;
        }
        
        .notification-response {
            background: #f8f9fa;
            padding: 10px;
            border-radius: 5px;
            margin: 10px 0;
        }
        
        .notification-date {
            font-size: 12px;
            color: #666;
        }
    </style>
    
    <script>
        // Load dashboard data
        document.addEventListener('DOMContentLoaded', function() {
            loadDashboardStats();
            loadNotifications();
        });
        
        function loadDashboardStats() {
            // Load actual booking data from server
            fetch('${pageContext.request.contextPath}/passenger-dashboard-stats')
                .then(response => response.json())
                .then(data => {
                    document.getElementById('myBookings').textContent = data.totalBookings || '0';
                    document.getElementById('totalSpent').textContent = data.totalSpentFormatted || 'LKR 0';
                    document.getElementById('availableRoutes').textContent = data.availableRoutes || '0';
                    document.getElementById('totalUsers').textContent = data.totalUsers || '0';
                })
                .catch(error => {
                    console.error('Error loading dashboard stats:', error);
                    // Fallback to direct JSP data loading
                    loadStatsDirectly();
                });
        }
        
        function loadStatsDirectly() {
            // Direct JSP approach as fallback
            document.getElementById('myBookings').textContent = '<%= totalBookings %>';
            document.getElementById('totalSpent').textContent = 'LKR <%= String.format("%.0f", totalSpent) %>';
            document.getElementById('availableRoutes').textContent = '12';
            document.getElementById('totalUsers').textContent = '150';
        }
        
        function loadNotifications() {
            fetch('${pageContext.request.contextPath}/get-notifications')
                .then(response => response.json())
                .then(data => {
                    if (data.success && data.notifications.length > 0) {
                        document.getElementById('notificationCount').textContent = data.notifications.length;
                        document.getElementById('notificationCount').style.display = 'flex';
                    }
                })
                .catch(error => console.error('Error loading notifications:', error));
        }
        
        function toggleNotifications() {
            const panel = document.getElementById('notificationPanel');
            if (panel.style.display === 'none') {
                showNotifications();
            } else {
                closeNotifications();
            }
        }
        
        function showNotifications() {
            const panel = document.getElementById('notificationPanel');
            const list = document.getElementById('notificationList');
            
            panel.style.display = 'block';
            list.innerHTML = '<div class="loading">Loading notifications...</div>';
            
            fetch('${pageContext.request.contextPath}/get-notifications')
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        if (data.notifications.length === 0) {
                            list.innerHTML = '<div style="text-align: center; padding: 20px; color: #666;">No new responses</div>';
                        } else {
                            let html = '';
                            data.notifications.forEach(notification => {
                                html += `
                                    <div class="notification-item">
                                        <div class="notification-title">Response to your ${notification.feedbackType} feedback</div>
                                        <div class="notification-response">
                                            <strong>Admin Response:</strong><br>
                                            ${notification.adminResponse}
                                        </div>
                                        <div class="notification-date">
                                            Responded by ` + (notification.respondedByName || 'Admin') + ` on 
                                            ` + new Date(notification.responseDate).toLocaleDateString() + `
                                        </div>
                                    </div>
                                `;
                            });
                            list.innerHTML = html;
                        }
                    } else {
                        list.innerHTML = '<div style="text-align: center; padding: 20px; color: #dc3545;">Failed to load notifications</div>';
                    }
                })
                .catch(error => {
                    console.error('Error:', error);
                    list.innerHTML = '<div style="text-align: center; padding: 20px; color: #dc3545;">Error loading notifications</div>';
                });
        }
        
        function closeNotifications() {
            document.getElementById('notificationPanel').style.display = 'none';
        }
        
        // Close notifications when clicking outside
        document.addEventListener('click', function(event) {
            const panel = document.getElementById('notificationPanel');
            const bell = document.querySelector('.notification-bell');
            
            if (!panel.contains(event.target) && !bell.contains(event.target)) {
                closeNotifications();
            }
        });
    </script>
</body>
</html>