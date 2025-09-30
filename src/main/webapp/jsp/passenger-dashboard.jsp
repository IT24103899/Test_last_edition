<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Check if user is logged in and is a passenger
    String userRole = (String) session.getAttribute("userRole");
    if (session.getAttribute("loggedInUser") == null || !"passenger".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Passenger Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/passenger-dashboard.css">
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
                        <p class="stat-number" id="myBookings">0</p>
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
                        <p class="stat-number" id="totalSpent">LKR 0</p>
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
    
    <script>
        // Load dashboard data
        document.addEventListener('DOMContentLoaded', function() {
            // Load passenger statistics
            Promise.all([
                fetch('${pageContext.request.contextPath}/passenger-stats'),
                fetch('${pageContext.request.contextPath}/route-stats')
            ])
            .then(responses => Promise.all(responses.map(r => r.json())))
            .then(([passengerData, routeData]) => {
                document.getElementById('myBookings').textContent = passengerData.totalBookings || '0';
                document.getElementById('totalSpent').textContent = passengerData.totalSpentFormatted || 'LKR 0';
                document.getElementById('availableRoutes').textContent = routeData.totalRoutes || '0';
                document.getElementById('totalUsers').textContent = '150'; // Placeholder for community
                
                console.log('Dashboard stats loaded:', { passengerData, routeData });
            })
            .catch(error => {
                console.error('Error loading dashboard stats:', error);
                document.getElementById('myBookings').textContent = '0';
                document.getElementById('totalSpent').textContent = 'LKR 0';
                document.getElementById('availableRoutes').textContent = '0';
                document.getElementById('totalUsers').textContent = '0';
            });
        });
    </script>
</body>
</html>