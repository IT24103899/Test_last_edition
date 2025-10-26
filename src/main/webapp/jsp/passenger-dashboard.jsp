<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.BookingDAO, model.Booking, java.util.List" %>
<%
    // Check if user is logged in and is a passenger
    String userRole = (String) session.getAttribute("userRole");
    if (session.getAttribute("loggedInUser") == null || !"passenger".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
    
    String currentUser = (String) session.getAttribute("loggedInUser");
    BookingDAO bookingDAO = new BookingDAO();
    List<Booking> userBookings = bookingDAO.getBookingsByUsername(currentUser);
    
    int totalBookings = userBookings.size();
    double totalSpent = 0;
    
    // Debug information
    System.out.println("=== PASSENGER DASHBOARD DEBUG ===");
    System.out.println("Current User: " + currentUser);
    System.out.println("Total Bookings Found: " + totalBookings);
    
    for (Booking booking : userBookings) {
        double fare = booking.getTotalFare();
        System.out.println("Booking ID: " + booking.getBookingId() + ", Total Fare: " + fare);
        totalSpent += fare;
    }
    
    System.out.println("Total Spent Calculated: " + totalSpent);
    System.out.println("===================================");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Passenger Dashboard - Bus Booking System</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap">
    <style>
        :root {
            --primary: #1e40af;
            --primary-dark: #1e3a8a;
            --secondary: #64748b;
            --success: #059669;
            --warning: #d97706;
            --danger: #dc2626;
            --light: #f8fafc;
            --white: #ffffff;
            --gray-50: #f9fafb;
            --gray-100: #f3f4f6;
            --gray-200: #e5e7eb;
            --gray-300: #d1d5db;
            --gray-600: #4b5563;
            --gray-800: #1f2937;
            --gray-900: #111827;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', sans-serif;
            background: linear-gradient(rgba(0,0,0,0.5), rgba(0,0,0,0.7)), 
                        url('https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?ixlib=rb-4.0.3&auto=format&fit=crop&w=2070&q=80') center/cover fixed;
            min-height: 100vh;
            color: var(--gray-800);
            position: relative;
        }
        
        body::before {
            content: '';
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(45deg, rgba(30, 64, 175, 0.1) 0%, rgba(5, 150, 105, 0.1) 100%);
            pointer-events: none;
            z-index: 1;
        }
        
        /* Top Navigation */
        .navbar {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-bottom: 1px solid var(--gray-200);
            padding: 1rem 0;
            position: sticky;
            top: 0;
            z-index: 1000;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
        }

        .nav-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .nav-brand {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--primary);
            text-decoration: none;
        }

        .nav-menu {
            display: flex;
            list-style: none;
            gap: 2rem;
            align-items: center;
        }

        .nav-link {
            color: var(--gray-600);
            text-decoration: none;
            font-weight: 500;
            padding: 0.5rem 1rem;
            border-radius: 6px;
            transition: all 0.2s;
        }

        .nav-link:hover, .nav-link.active {
            color: var(--primary);
            background: rgba(30, 64, 175, 0.1);
        }

        .user-menu {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .user-avatar {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: var(--primary);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--white);
            font-weight: 600;
        }

        .user-info {
            display: flex;
            flex-direction: column;
        }

        .user-name {
            font-weight: 600;
            color: var(--gray-800);
        }

        .user-role {
            font-size: 0.75rem;
            color: var(--gray-600);
            text-transform: uppercase;
        }

        /* Main Content */
        .main-content {
            max-width: 1200px;
            margin: 0 auto;
            padding: 2rem;
            position: relative;
            z-index: 2;
        }
        
        .page-header {
            margin-bottom: 2rem;
        }

        .page-title {
            font-size: 2rem;
            font-weight: 700;
            color: var(--white);
            margin-bottom: 0.5rem;
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }

        .page-subtitle {
            color: rgba(255, 255, 255, 0.8);
            font-size: 1.1rem;
        }
        
        /* Stats Grid */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-radius: 15px;
            padding: 2rem;
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
            border: 1px solid rgba(255, 255, 255, 0.3);
            text-align: center;
            transition: all 0.3s ease;
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 12px 35px rgba(0, 0, 0, 0.2);
        }

        .stat-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1rem;
        }

        .stat-title {
            font-size: 0.875rem;
            font-weight: 500;
            color: var(--gray-600);
            text-transform: uppercase;
            letter-spacing: 0.05em;
        }

        .stat-icon {
            width: 40px;
            height: 40px;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.25rem;
            color: var(--white);
        }

        .stat-icon.bookings { background: var(--primary); }
        .stat-icon.routes { background: var(--success); }
        .stat-icon.users { background: var(--warning); }
        .stat-icon.spent { background: var(--danger); }
        
        .stat-value {
            font-size: 2rem;
            font-weight: 700;
            color: var(--gray-900);
            margin-bottom: 0.25rem;
        }

        .stat-change {
            font-size: 0.875rem;
            color: var(--success);
            display: flex;
            align-items: center;
            gap: 0.25rem;
        }

        /* Content Grid */
        .content-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 2rem;
        }

        .content-card {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-radius: 15px;
            padding: 2rem;
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
            border: 1px solid rgba(255, 255, 255, 0.3);
        }

        .card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
            padding-bottom: 1rem;
            border-bottom: 1px solid var(--gray-200);
        }

        .card-title {
            font-size: 1.25rem;
            font-weight: 600;
            color: var(--gray-900);
        }

        .card-action {
            color: var(--primary);
            text-decoration: none;
            font-weight: 500;
            font-size: 0.875rem;
        }

        /* Quick Actions */
        .quick-actions {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 1rem;
        }

        .action-btn {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            padding: 1rem;
            background: var(--gray-50);
            border: 1px solid var(--gray-200);
            border-radius: 8px;
            text-decoration: none;
            color: var(--gray-700);
            font-weight: 500;
            transition: all 0.2s;
        }

        .action-btn:hover {
            background: var(--primary);
            color: var(--white);
            border-color: var(--primary);
        }

        .action-icon {
            width: 32px;
            height: 32px;
            border-radius: 6px;
            background: var(--primary);
            color: var(--white);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.875rem;
        }

        /* Recent Activity */
        .activity-list {
            display: flex;
            flex-direction: column;
            gap: 1rem;
        }

        .activity-item {
            display: flex;
            gap: 1rem;
            padding: 1rem;
            background: var(--gray-50);
            border-radius: 8px;
            border-left: 3px solid var(--primary);
        }

        .activity-icon {
            width: 32px;
            height: 32px;
            border-radius: 50%;
            background: var(--primary);
            color: var(--white);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.875rem;
            flex-shrink: 0;
        }

        .activity-content h4 {
            font-weight: 600;
            color: var(--gray-900);
            margin-bottom: 0.25rem;
        }

        .activity-content p {
            color: var(--gray-600);
            font-size: 0.875rem;
            margin-bottom: 0.5rem;
        }

        .activity-time {
            color: var(--gray-500);
            font-size: 0.75rem;
        }

        /* Responsive */
        @media (max-width: 768px) {
            .nav-menu {
                display: none;
            }
            
            .content-grid {
                grid-template-columns: 1fr;
            }
            
            .quick-actions {
                grid-template-columns: 1fr;
            }
            
            .main-content {
                padding: 1rem;
            }
        }
        
        .content-section {
            margin: 2rem 0;
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-radius: 15px;
            padding: 2rem;
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
            border: 1px solid rgba(255, 255, 255, 0.3);
        }
        
        .content-section h2 {
            font-size: 1.5rem;
            font-weight: 700;
            color: var(--primary-blue);
            margin-bottom: 1.5rem;
            padding-bottom: 1rem;
            border-bottom: 2px solid var(--light-gray);
        }
        
        .quick-actions {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 1.5rem;
            margin-top: 1.5rem;
        }
        
        .action-card {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-radius: 12px;
            padding: 2rem;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
            text-align: center;
            transition: all 0.3s ease;
        }
        
        .action-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
        }
        
        .action-icon {
            width: 60px; height: 60px;
            border-radius: 12px;
            background: var(--accent-blue);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            color: var(--white);
            margin: 0 auto 1rem;
        }
        
        .action-card h3 {
            font-size: 1.2rem;
            font-weight: 700;
            color: var(--primary-blue);
            margin-bottom: 0.5rem;
        }
        
        .action-card p {
            color: var(--dark-gray);
            margin-bottom: 1.5rem;
            font-size: 0.9rem;
        }
        
        .action-btn {
            display: inline-block;
            padding: 0.75rem 1.5rem;
            background: var(--accent-blue);
            color: var(--white);
            text-decoration: none;
            border-radius: 8px;
            font-weight: 600;
            transition: all 0.3s ease;
        }
        
        .action-btn:hover {
            background: var(--primary-blue);
            transform: translateY(-2px);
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
            background: rgba(236, 240, 241, 0.5);
            border-radius: 8px;
            border-left: 4px solid var(--accent-blue);
            transition: all 0.3s ease;
        }
        
        .activity-item:hover {
            background: rgba(236, 240, 241, 0.8);
            transform: translateX(5px);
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
        
        .activity-icon.success { background: var(--success-green); }
        .activity-icon.info { background: var(--accent-blue); }
        .activity-icon.warning { background: var(--warning-orange); }
        
        .activity-content h4 {
            font-size: 1rem;
            font-weight: 600;
            color: var(--primary-blue);
            margin-bottom: 0.25rem;
        }
        
        .activity-content p {
            color: var(--dark-gray);
            font-size: 0.9rem;
            margin-bottom: 0.5rem;
        }
        
        .activity-time {
            color: var(--dark-gray);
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
    <!-- Top Navigation -->
    <nav class="navbar">
        <div class="nav-container">
            <a href="#" class="nav-brand">
                <i class="fas fa-bus"></i>
                BusBooking Pro
            </a>
            
            <ul class="nav-menu">
                <li><a href="${pageContext.request.contextPath}/jsp/passenger-dashboard.jsp" class="nav-link active">Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/search-bus.jsp" class="nav-link">Search Buses</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/booking.jsp" class="nav-link">My Bookings</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/message-center.jsp" class="nav-link">Messages</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/my_profile.jsp" class="nav-link">Profile</a></li>
            </ul>
            
            <div class="user-menu">
                <div class="notification-bell" onclick="toggleNotifications()">
                    <i class="fas fa-bell"></i>
                    <div id="notificationCount" class="notification-count" style="display: none;">0</div>
                </div>
                <div class="user-avatar">
                    <%= session.getAttribute("userFullName") != null ? session.getAttribute("userFullName").toString().charAt(0) : "P" %>
                </div>
                <div class="user-info">
                    <div class="user-name"><%= session.getAttribute("userFullName") %></div>
                    <div class="user-role">Passenger</div>
                </div>
                <a href="${pageContext.request.contextPath}/logout" class="nav-link">
                    <i class="fas fa-sign-out-alt"></i>
                </a>
            </div>
        </div>
    </nav>

    <!-- Main Content -->
    <main class="main-content">
        <!-- Page Header -->
        <div class="page-header">
            <h1 class="page-title">Welcome back, <%= session.getAttribute("userFullName") %>!</h1>
            <p class="page-subtitle">Here's what's happening with your bookings today.</p>
        </div>
            
            <% String successMessage = (String) session.getAttribute("successMessage"); %>
            <% if (successMessage != null) { %>
                <div class="success-message" style="background: #10b981; color: white; padding: 1rem; border-radius: 8px; margin-bottom: 1rem; text-align: center;">
                    <i class="fas fa-check-circle"></i> <%= successMessage %>
                </div>
                <% session.removeAttribute("successMessage"); %>
            <% } %>
            
        <!-- Stats Grid -->
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-header">
                    <div class="stat-title">My Bookings</div>
                    <div class="stat-icon bookings">
                        <i class="fas fa-ticket-alt"></i>
                    </div>
                </div>
                <div class="stat-value"><%= totalBookings %></div>
                <div class="stat-change">
                    <i class="fas fa-arrow-up"></i>
                    This month
                </div>
            </div>

            <div class="stat-card">
                <div class="stat-header">
                    <div class="stat-title">Available Routes</div>
                    <div class="stat-icon routes">
                        <i class="fas fa-route"></i>
                    </div>
                </div>
                <div class="stat-value">12</div>
                <div class="stat-change">
                    <i class="fas fa-arrow-up"></i>
                    Active routes
                </div>
            </div>

            <div class="stat-card">
                <div class="stat-header">
                    <div class="stat-title">Community</div>
                    <div class="stat-icon users">
                        <i class="fas fa-users"></i>
                    </div>
                </div>
                <div class="stat-value">1,234</div>
                <div class="stat-change">
                    <i class="fas fa-arrow-up"></i>
                    Total users
                </div>
            </div>

            <div class="stat-card">
                <div class="stat-header">
                    <div class="stat-title">Total Spent</div>
                    <div class="stat-icon spent">
                        <i class="fas fa-wallet"></i>
                    </div>
                </div>
                <div class="stat-value">LKR <%= String.format("%.0f", totalSpent) %></div>
                <div class="stat-change">
                    <i class="fas fa-arrow-up"></i>
                    All time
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
                            <i class="fas fa-envelope"></i>
                        </div>
                        <h3>Message Center</h3>
                        <p>View all your booking updates and notifications</p>
                        <a href="${pageContext.request.contextPath}/jsp/message-center.jsp" class="action-btn">View Messages</a>
                    </div>
                </div>
            </div>
            
            <div class="content-section">
                <h2>Booking Messages</h2>
                <div class="activity-list" id="bookingMessages">
                    <% if (userBookings.isEmpty()) { %>
                        <div class="activity-item">
                            <div class="activity-icon info">
                                <i class="fas fa-info-circle"></i>
                            </div>
                            <div class="activity-content">
                                <h4>No Booking Messages</h4>
                                <p>You do not have any booking messages yet. Start by making your first booking!</p>
                                <span class="activity-time">Ready to travel?</span>
                            </div>
                        </div>
                    <% } else { %>
                        <% for (int i = 0; i < Math.min(userBookings.size(), 5); i++) {
                            Booking booking = userBookings.get(i);
                            String statusIcon = "CONFIRMED".equals(booking.getStatus()) ? "check-circle" : 
                                              "PENDING".equals(booking.getStatus()) ? "clock" : "times-circle";
                            String statusClass = "CONFIRMED".equals(booking.getStatus()) ? "success" : 
                                               "PENDING".equals(booking.getStatus()) ? "warning" : "info";
                        %>
                            <div class="activity-item">
                                <div class="activity-icon <%= statusClass %>">
                                    <i class="fas fa-<%= statusIcon %>"></i>
                                </div>
                                <div class="activity-content">
                                    <h4>Booking <%= booking.getStatus() %></h4>
                                    <p><%= booking.getRoute() %> - <%= booking.getPassengers() %> passenger(s) - LKR <%= String.format("%.2f", booking.getTotalFare()) %></p>
                                    <span class="activity-time">Travel Date: <%= new java.text.SimpleDateFormat("MMM dd, yyyy").format(booking.getTravelDate()) %></span>
                                </div>
                            </div>
                        <% } %>
                    <% } %>
                </div>
            </div>
            
            <div class="content-section">
                <h2>My Notifications</h2>
                <%@ include file="includes/notifications-panel.jsp" %>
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
            <h3>Notifications</h3>
            <button onclick="closeNotifications()" class="close-btn">&times;</button>
        </div>
        <div id="notificationList" class="notification-list">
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
            loadBookingMessages();
            // Auto-refresh booking messages every 10 seconds
            setInterval(loadBookingMessages, 10000);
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
        
        function loadBookingMessages() {
            fetch('${pageContext.request.contextPath}/get-user-bookings')
                .then(response => response.json())
                .then(data => {
                    const messagesContainer = document.getElementById('bookingMessages');
                    
                    if (data.bookings && data.bookings.length > 0) {
                        let html = '';
                        data.bookings.slice(0, 5).forEach(booking => {
                            const statusIcon = booking.status === 'CONFIRMED' ? 'check-circle' : 
                                             booking.status === 'PENDING' ? 'clock' : 'times-circle';
                            const statusClass = booking.status === 'CONFIRMED' ? 'success' : 
                                              booking.status === 'PENDING' ? 'warning' : 'info';
                            
                            html += '<div class="activity-item">' +
                                    '<div class="activity-icon ' + statusClass + '">' +
                                        '<i class="fas fa-' + statusIcon + '"></i>' +
                                    '</div>' +
                                    '<div class="activity-content">' +
                                        '<h4>Booking ' + booking.status + '</h4>' +
                                        '<p>' + booking.route + ' - ' + booking.passengers + ' passenger(s) - LKR ' + parseFloat(booking.totalFare).toFixed(2) + '</p>' +
                                        '<span class="activity-time">Travel Date: ' + new Date(booking.travelDate).toLocaleDateString() + '</span>' +
                                    '</div>' +
                                '</div>';
                        });
                        messagesContainer.innerHTML = html;
                    } else {
                        messagesContainer.innerHTML = '<div class="activity-item">' +
                            '<div class="activity-icon info">' +
                                '<i class="fas fa-info-circle"></i>' +
                            '</div>' +
                            '<div class="activity-content">' +
                                '<h4>No Booking Messages</h4>' +
                                '<p>You do not have any booking messages yet. Start by making your first booking!</p>' +
                                '<span class="activity-time">Ready to travel?</span>' +
                            '</div>' +
                        '</div>';
                    }
                })
                .catch(error => {
                    console.error('Error loading booking messages:', error);
                });
        }
    </script>
    
    <%@ include file="includes/footer.jsp" %>

</body>
</html>