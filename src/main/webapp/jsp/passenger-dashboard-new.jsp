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
    for (Booking booking : userBookings) {
        totalSpent += booking.getTotalFare();
    }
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
            background: linear-gradient(135deg, rgba(30, 64, 175, 0.1) 0%, rgba(219, 234, 254, 0.3) 100%),
                        url('https://images.unsplash.com/photo-1449824913935-59a10b8d2000?ixlib=rb-4.0.3&auto=format&fit=crop&w=2070&q=80') center/cover fixed;
            min-height: 100vh;
            color: var(--gray-800);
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
        }

        .page-header {
            margin-bottom: 2rem;
        }

        .page-title {
            font-size: 2rem;
            font-weight: 700;
            color: var(--gray-900);
            margin-bottom: 0.5rem;
        }

        .page-subtitle {
            color: var(--gray-600);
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
            background: var(--white);
            border-radius: 12px;
            padding: 1.5rem;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
            border: 1px solid var(--gray-200);
            transition: all 0.2s;
        }

        .stat-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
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
            background: var(--white);
            border-radius: 12px;
            padding: 1.5rem;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
            border: 1px solid var(--gray-200);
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
                <li><a href="${pageContext.request.contextPath}/jsp/passenger-dashboard-new.jsp" class="nav-link active">Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/search-bus.jsp" class="nav-link">Search Buses</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/booking.jsp" class="nav-link">My Bookings</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/message-center.jsp" class="nav-link">Messages</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/my_profile.jsp" class="nav-link">Profile</a></li>
            </ul>
            
            <div class="user-menu">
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

        <!-- Content Grid -->
        <div class="content-grid">
            <!-- Quick Actions -->
            <div class="content-card">
                <div class="card-header">
                    <h2 class="card-title">Quick Actions</h2>
                </div>
                <div class="quick-actions">
                    <a href="${pageContext.request.contextPath}/jsp/search-bus.jsp" class="action-btn">
                        <div class="action-icon">
                            <i class="fas fa-search"></i>
                        </div>
                        <div>
                            <div>Search Buses</div>
                            <small>Find available routes</small>
                        </div>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/jsp/booking.jsp" class="action-btn">
                        <div class="action-icon">
                            <i class="fas fa-history"></i>
                        </div>
                        <div>
                            <div>My Bookings</div>
                            <small>View booking history</small>
                        </div>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/jsp/message-center.jsp" class="action-btn">
                        <div class="action-icon">
                            <i class="fas fa-envelope"></i>
                        </div>
                        <div>
                            <div>Messages</div>
                            <small>Check notifications</small>
                        </div>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/jsp/my_profile.jsp" class="action-btn">
                        <div class="action-icon">
                            <i class="fas fa-user"></i>
                        </div>
                        <div>
                            <div>My Profile</div>
                            <small>Account settings</small>
                        </div>
                    </a>
                </div>
            </div>

            <!-- Recent Activity -->
            <div class="content-card">
                <div class="card-header">
                    <h2 class="card-title">Recent Activity</h2>
                    <a href="${pageContext.request.contextPath}/jsp/message-center.jsp" class="card-action">View all</a>
                </div>
                <div class="activity-list">
                    <% if (!userBookings.isEmpty()) { %>
                        <% for (int i = 0; i < Math.min(userBookings.size(), 3); i++) {
                            Booking booking = userBookings.get(i);
                        %>
                            <div class="activity-item">
                                <div class="activity-icon">
                                    <i class="fas fa-<%= "CONFIRMED".equals(booking.getStatus()) ? "check" : "clock" %>"></i>
                                </div>
                                <div class="activity-content">
                                    <h4>Booking <%= booking.getStatus() %></h4>
                                    <p><%= booking.getRoute() %> - <%= booking.getPassengers() %> passenger(s)</p>
                                    <div class="activity-time">
                                        <%= new java.text.SimpleDateFormat("MMM dd, yyyy").format(booking.getTravelDate()) %>
                                    </div>
                                </div>
                            </div>
                        <% } %>
                    <% } else { %>
                        <div class="activity-item">
                            <div class="activity-icon">
                                <i class="fas fa-info"></i>
                            </div>
                            <div class="activity-content">
                                <h4>Welcome!</h4>
                                <p>Start by searching for available buses and make your first booking.</p>
                                <div class="activity-time">Ready to travel?</div>
                            </div>
                        </div>
                    <% } %>
                </div>
            </div>
        </div>
    </main>
</body>
</html>