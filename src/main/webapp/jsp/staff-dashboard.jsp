<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session == null || session.getAttribute("loggedInUser") == null) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
    String username = (String) session.getAttribute("loggedInUser");
    String fullName = (String) session.getAttribute("userFullName");
    String role = (String) session.getAttribute("userRole");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Staff Dashboard - Bus Booking System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/staff-dashboard-new.css">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
</head>
<body>
    <!-- Header -->
    <header class="header">
        <div class="logo">
            <i class="fas fa-bus"></i>
            <span>Bus System</span>
        </div>
        <nav class="nav-menu">
            <a href="#" class="nav-item active">Dashboard</a>
            <a href="#" class="nav-item">Schedule</a>
        </nav>
        <div class="user-info">
            <span><%= fullName != null ? fullName : username %> • Staff</span>
        </div>
    </header>

    <div class="main-layout">
        <!-- Sidebar -->
        <aside class="sidebar">
            <nav class="sidebar-nav">
                <a href="#" class="nav-link active">
                    <i class="fas fa-tachometer-alt"></i>
                    Dashboard
                </a>
                <a href="#" class="nav-link">
                    <i class="fas fa-calendar-alt"></i>
                    Schedule
                </a>
                <a href="#" class="nav-link">
                    <i class="fas fa-tasks"></i>
                    Tasks
                </a>
                <a href="#" class="nav-link">
                    <i class="fas fa-chart-bar"></i>
                    Reports
                </a>
                <a href="#" class="nav-link">
                    <i class="fas fa-cog"></i>
                    Settings
                </a>
            </nav>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <!-- Welcome Section -->
            <div class="welcome-section">
                <h1>Good morning, <%= fullName != null ? fullName.split(" ")[0] : username %>!</h1>
                <p>Here's what's happening today...</p>
            </div>

            <!-- Stats Cards -->
            <div class="stats-grid">
                <div class="stat-card tasks">
                    <div class="stat-header">
                        <h3>TASKS</h3>
                        <i class="fas fa-tasks"></i>
                    </div>
                    <div class="stat-number" id="totalTasks">8</div>
                    <div class="stat-label">Pending</div>
                </div>
                <div class="stat-card sales">
                    <div class="stat-header">
                        <h3>SALES</h3>
                        <i class="fas fa-chart-line"></i>
                    </div>
                    <div class="stat-number" id="todaySales">$2,450</div>
                    <div class="stat-label">Today</div>
                </div>
                <div class="stat-card tickets">
                    <div class="stat-header">
                        <h3>TICKETS</h3>
                        <i class="fas fa-ticket-alt"></i>
                    </div>
                    <div class="stat-number" id="totalTickets">156</div>
                    <div class="stat-label">Sold</div>
                </div>
            </div>

            <!-- Today's Tasks -->
            <div class="section-card">
                <h2>TODAY'S TASKS</h2>
                <div class="task-list">
                    <div class="task-item urgent">
                        <div class="task-priority"></div>
                        <div class="task-content">
                            <span class="task-text">Process order #1234</span>
                            <span class="task-label">(Urgent)</span>
                        </div>
                    </div>
                    <div class="task-item">
                        <div class="task-priority"></div>
                        <div class="task-content">
                            <span class="task-text">Respond to customer inquiry</span>
                        </div>
                    </div>
                    <div class="task-item">
                        <div class="task-priority"></div>
                        <div class="task-content">
                            <span class="task-text">Update inventory records</span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Sales Performance -->
            <div class="section-card">
                <h2>SALES PERFORMANCE</h2>
                <div class="chart-container">
                    <div class="chart-placeholder">
                        <i class="fas fa-chart-line"></i>
                        <p>Line chart showing sales trends</p>
                    </div>
                </div>
                
                <div class="recent-activity">
                    <h3>RECENT ACTIVITY</h3>
                    <div class="activity-list">
                        <div class="activity-item">
                            <span class="activity-time">10:30 AM:</span>
                            <span class="activity-text">Processed order #1234</span>
                        </div>
                        <div class="activity-item">
                            <span class="activity-time">11:15 AM:</span>
                            <span class="activity-text">Responded to inquiry</span>
                        </div>
                        <div class="activity-item">
                            <span class="activity-time">1:45 PM:</span>
                            <span class="activity-text">Updated inventory</span>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>

    <script>
        // Load dashboard statistics
        function loadStats() {
            fetch('${pageContext.request.contextPath}/dashboard-stats')
                .then(response => response.json())
                .then(data => {
                    document.getElementById('totalTasks').textContent = '8';
                    document.getElementById('todaySales').textContent = '$2,450';
                    document.getElementById('totalTickets').textContent = data.totalUsers || '156';
                })
                .catch(error => {
                    console.error('Error loading stats:', error);
                });
        }

        // Load stats on page load
        document.addEventListener('DOMContentLoaded', loadStats);
    </script>
</body>
</html>