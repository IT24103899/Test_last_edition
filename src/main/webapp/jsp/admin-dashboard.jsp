<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Check if user is logged in and is an admin
    String userRole = (String) session.getAttribute("userRole");
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin-dashboard.css?v=<%= System.currentTimeMillis() %>">

</head>
<body>
    <div class="dashboard">
        <div class="sidebar">
            <h2>Bus Booking System</h2>
            <ul>
                <li><a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp"><i class="fas fa-home"></i> Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/user-management.jsp"><i class="fas fa-users"></i> User Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/bus-info.jsp"><i class="fas fa-bus"></i> Bus Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/schedule-management.jsp"><i class="fas fa-calendar"></i> Schedule Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/booking.jsp"><i class="fas fa-chart-bar"></i> Bookings</a></li>
                <li><a href="${pageContext.request.contextPath}/logout"><i class="fas fa-sign-out-alt"></i> Logout</a></li>
            </ul>
        </div>
        
        <div class="main-content">
            <div class="header">
                <h1>Admin Dashboard</h1>
                <div class="user-info">
                    <i class="fas fa-user"></i> <%= session.getAttribute("userFullName") %> 
                    <span class="role-badge admin">Admin</span>
                </div>
            </div>
            
            <div class="stats-container">
                <div class="stat-card">
                    <div class="stat-icon users">
                        <i class="fas fa-users"></i>
                    </div>
                    <div class="stat-info">
                        <h3>Total Users</h3>
                        <p id="totalUsers">0</p>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon buses">
                        <i class="fas fa-bus"></i>
                    </div>
                    <div class="stat-info">
                        <h3>Active Buses</h3>
                        <p id="activeBuses">0</p>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon bookings">
                        <i class="fas fa-ticket-alt"></i>
                    </div>
                    <div class="stat-info">
                        <h3>Daily Bookings</h3>
                        <p id="dailyBookings">0</p>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon revenue">
                        <i class="fas fa-money-bill-wave"></i>
                    </div>
                    <div class="stat-info">
                        <h3>Today's Revenue</h3>
                        <p id="todayRevenue">$0</p>
                    </div>
                </div>
            </div>
            
            <div class="content-section">
                <h2>Recent Activities</h2>
                <table class="activity-table">
                    <thead>
                        <tr>
                            <th>Time</th>
                            <th>User</th>
                            <th>Action</th>
                            <th>Details</th>
                        </tr>
                    </thead>
                    <tbody id="activityLog">
                        <!-- Activities will be loaded here -->
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    
    <script>
        // Load dashboard data
        document.addEventListener('DOMContentLoaded', function() {
            // Load user statistics
            fetch('${pageContext.request.contextPath}/dashboard-stats')
                .then(response => response.json())
                .then(data => {
                    document.getElementById('totalUsers').textContent = data.username;
                    document.getElementById('activeBuses').textContent = '12'; // Placeholder
                    document.getElementById('dailyBookings').textContent = '45'; // Placeholder
                    document.getElementById('todayRevenue').textContent = '$2,340'; // Placeholder
                    
                    console.log('Dashboard stats loaded:', data);
                })
                .catch(error => {
                    console.error('Error loading dashboard stats:', error);
                    document.getElementById('totalUsers').textContent = '0';
                    document.getElementById('activeBuses').textContent = '0';
                    document.getElementById('dailyBookings').textContent = '0';
                    document.getElementById('todayRevenue').textContent = '$0';
                });
                
            // Load bus stats
            fetch('${pageContext.request.contextPath}/bus-stats')
                .then(response => response.json())
                .then(data => {
                    document.getElementById('activeBuses').textContent = data.active;
                });
                
            // Load booking stats
            fetch('${pageContext.request.contextPath}/booking-stats')
                .then(response => response.json())
                .then(data => {
                    document.getElementById('dailyBookings').textContent = data.today;
                    document.getElementById('todayRevenue').textContent = '$' + data.revenue;
                });
                
            // Load recent activities
            fetch('${pageContext.request.contextPath}/activity-log')
                .then(response => response.json())
                .then(data => {
                    const activityLog = document.getElementById('activityLog');
                    activityLog.innerHTML = '';
                    
                    data.activities.forEach(activity => {
                        const row = document.createElement('tr');
                        row.innerHTML = `
                            <td>${activity.time}</td>
                            <td>${activity.user}</td>
                            <td>${activity.action}</td>
                            <td>${activity.details}</td>
                        `;
                        activityLog.appendChild(row);
                    });
                });
        });
    </script>
</body>
</html>