<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.DashboardStatsDAO, dao.BookingDAO, java.util.Map" %>
<%
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
    
    // Fetch real statistics from database
    DashboardStatsDAO statsDAO = new DashboardStatsDAO();
    Map<String, Integer> stats = statsDAO.getDashboardStats();
    
    BookingDAO bookingDAO = new BookingDAO();
    int totalBookings = bookingDAO.getAllBookings().size();
%>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard - Bus Booking System</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/css/style.css" rel="stylesheet">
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
                        url('https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?ixlib=rb-4.0.3&auto=format&fit=crop&w=2070&q=80') center/cover fixed;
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
            max-width: 1400px;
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
            gap: 1.5rem;
            align-items: center;
        }

        .nav-link {
            color: var(--gray-600);
            text-decoration: none;
            font-weight: 500;
            padding: 0.5rem 1rem;
            border-radius: 6px;
            transition: all 0.2s;
            font-size: 0.9rem;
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
            width: 100%;
            max-width: none;
            margin: 0;
            padding: 2rem 3rem;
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
            grid-template-columns: repeat(auto-fit, minmax(320px, 1fr));
            gap: 2rem;
            margin-bottom: 3rem;
            width: 100%;
        }

        .stat-card {
            background: var(--white);
            border-radius: 16px;
            padding: 2rem;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
            border: 1px solid var(--gray-200);
            transition: all 0.3s;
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

        .stat-icon.users { background: var(--primary); }
        .stat-icon.buses { background: var(--success); }
        .stat-icon.schedules { background: var(--warning); }
        .stat-icon.revenue { background: var(--danger); }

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
            grid-template-columns: 1fr;
            gap: 2rem;
        }

        .content-card {
            background: var(--white);
            border-radius: 16px;
            padding: 2.5rem;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
            border: 1px solid var(--gray-200);
            width: 100%;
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

        /* Quick Actions */
        .quick-actions {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(350px, 1fr));
            gap: 2rem;
            width: 100%;
        }

        .action-btn {
            display: flex;
            align-items: center;
            gap: 1rem;
            padding: 2rem;
            background: var(--gray-50);
            border: 1px solid var(--gray-200);
            border-radius: 12px;
            text-decoration: none;
            color: var(--gray-700);
            font-weight: 500;
            transition: all 0.3s;
            min-height: 100px;
            width: 100%;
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

        /* Responsive */
        @media (max-width: 768px) {
            .nav-menu {
                display: none;
            }
            
            .main-content {
                padding: 1rem;
            }
        }
        
        @keyframes headerGlow {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.7; }
        }
        
        @keyframes iconPulse {
            0%, 100% { transform: scale(1); }
            50% { transform: scale(1.1); }
        }
        

        
        .header {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            padding: 2rem 2.5rem;
            border-radius: 25px;
            box-shadow: 
                0 25px 80px rgba(0, 0, 0, 0.2),
                inset 0 1px 0 rgba(255, 255, 255, 0.1);
            border: 1px solid var(--glass-border);
            margin-bottom: 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            position: relative;
            overflow: hidden;
        }
        
        .header::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 4px;
            background: var(--cosmic-gradient);
            border-radius: 25px 25px 0 0;
        }
        
        .header h1 {
            font-size: 2.5rem;
            font-weight: 900;
            background: var(--cosmic-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            text-shadow: 0 2px 20px rgba(0, 0, 0, 0.3);
            animation: titleShimmer 5s ease-in-out infinite;
            display: flex;
            align-items: center;
            gap: 1rem;
        }
        
        @keyframes titleShimmer {
            0%, 100% { background: var(--cosmic-gradient); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
            25% { background: var(--neon-blue); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
            50% { background: var(--neon-pink); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
            75% { background: var(--neon-green); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
        }
        
        .header h1 i {
            font-size: 2.2rem;
            animation: dashboardIcon 4s ease-in-out infinite;
        }
        
        @keyframes dashboardIcon {
            0%, 100% { transform: rotate(0deg) scale(1); }
            50% { transform: rotate(10deg) scale(1.1); }
        }
        
        .user-info {
            display: flex;
            align-items: center;
            gap: 1rem;
            color: white;
            font-weight: 600;
            background: rgba(255, 255, 255, 0.1);
            padding: 1rem 1.5rem;
            border-radius: 50px;
            backdrop-filter: blur(15px);
            border: 1px solid var(--glass-border);
            transition: all 0.3s ease;
        }
        
        .user-info:hover {
            background: rgba(255, 255, 255, 0.15);
            transform: translateY(-2px);
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }
        
        .user-avatar {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background: var(--neon-blue);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 1.3rem;
            border: 2px solid rgba(255, 255, 255, 0.3);
            box-shadow: 0 0 20px rgba(0, 212, 255, 0.4);
            position: relative;
            overflow: hidden;
        }
        
        .user-avatar::before {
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
        
        .role-badge {
            background: var(--neon-pink);
            color: white;
            padding: 0.6rem 1.2rem;
            border-radius: 25px;
            font-size: 0.8rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            box-shadow: 0 0 20px rgba(255, 8, 68, 0.4);
            border: 1px solid rgba(255, 255, 255, 0.2);
            animation: badgeGlow 3s ease-in-out infinite;
        }
        
        @keyframes badgeGlow {
            0%, 100% { box-shadow: 0 0 20px rgba(255, 8, 68, 0.4); }
            50% { box-shadow: 0 0 30px rgba(255, 8, 68, 0.7); }
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(320px, 1fr));
            gap: 2rem;
            margin-bottom: 2.5rem;
        }
        
        .stat-card {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border-radius: 25px;
            padding: 2.5rem;
            box-shadow: 
                0 25px 80px rgba(0, 0, 0, 0.2),
                inset 0 1px 0 rgba(255, 255, 255, 0.1);
            border: 1px solid var(--glass-border);
            position: relative;
            overflow: hidden;
            transition: all 0.5s cubic-bezier(0.4, 0, 0.2, 1);
            cursor: pointer;
        }
        
        .stat-card::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 5px;
            background: var(--cosmic-gradient);
            border-radius: 25px 25px 0 0;
            animation: cardGlow 4s ease-in-out infinite;
        }
        
        .stat-card::after {
            content: '';
            position: absolute;
            top: -50%; right: -50%;
            width: 100%; height: 100%;
            background: radial-gradient(circle, rgba(255, 255, 255, 0.1) 0%, transparent 70%);
            transform: rotate(45deg);
            transition: all 0.5s ease;
            opacity: 0;
        }
        
        @keyframes cardGlow {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.7; }
        }
        
        .stat-card:hover {
            transform: translateY(-15px) scale(1.02);
            box-shadow: 
                0 35px 100px rgba(0, 0, 0, 0.3),
                0 0 40px rgba(255, 255, 255, 0.1);
            background: rgba(255, 255, 255, 0.12);
        }
        
        .stat-card:hover::after {
            opacity: 1;
            top: -25%;
            right: -25%;
        }
        
        .stat-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
        }
        
        .stat-icon {
            width: 80px;
            height: 80px;
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            color: white;
            position: relative;
            overflow: hidden;
            border: 2px solid rgba(255, 255, 255, 0.2);
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
        }
        
        .stat-icon::before {
            content: '';
            position: absolute;
            top: -50%; left: -50%; width: 200%; height: 200%;
            background: linear-gradient(45deg, transparent, rgba(255, 255, 255, 0.3), transparent);
            animation: iconShine 3s infinite;
        }
        
        @keyframes iconShine {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        .stat-icon.users { 
            background: var(--neon-blue);
            box-shadow: 0 10px 30px rgba(0, 212, 255, 0.4);
        }
        .stat-icon.buses { 
            background: var(--neon-pink);
            box-shadow: 0 10px 30px rgba(255, 8, 68, 0.4);
        }
        .stat-icon.schedules { 
            background: var(--neon-green);
            box-shadow: 0 10px 30px rgba(0, 255, 136, 0.4);
        }
        .stat-icon.revenue { 
            background: var(--neon-orange);
            box-shadow: 0 10px 30px rgba(253, 203, 110, 0.4);
        }
        
        .stat-number {
            font-size: 3rem;
            font-weight: 900;
            color: white;
            margin: 1rem 0;
            text-shadow: 0 2px 20px rgba(0, 0, 0, 0.5);
            background: var(--cosmic-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            animation: numberPulse 3s ease-in-out infinite;
        }
        
        @keyframes numberPulse {
            0%, 100% { transform: scale(1); }
            50% { transform: scale(1.05); }
        }
        
        .stat-label {
            color: rgba(255, 255, 255, 0.9);
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1px;
            font-size: 0.85rem;
            text-shadow: 0 1px 10px rgba(0, 0, 0, 0.3);
        }
        
        .stat-trend {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            margin-top: 1rem;
            font-size: 0.8rem;
            font-weight: 600;
            color: rgba(255, 255, 255, 0.8);
            background: rgba(255, 255, 255, 0.1);
            padding: 0.5rem 1rem;
            border-radius: 20px;
            backdrop-filter: blur(10px);
        }
        
        .stat-trend i {
            color: #00ff88;
            text-shadow: 0 0 10px rgba(0, 255, 136, 0.6);
        }
        
        .quick-actions {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border-radius: 25px;
            padding: 2.5rem;
            box-shadow: 
                0 25px 80px rgba(0, 0, 0, 0.2),
                inset 0 1px 0 rgba(255, 255, 255, 0.1);
            border: 1px solid var(--glass-border);
            position: relative;
            overflow: hidden;
        }
        
        .quick-actions::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 4px;
            background: var(--cosmic-gradient);
            border-radius: 25px 25px 0 0;
        }
        
        .quick-actions h2 {
            color: white;
            font-size: 1.8rem;
            font-weight: 800;
            margin-bottom: 2rem;
            display: flex;
            align-items: center;
            gap: 1rem;
            text-shadow: 0 2px 15px rgba(0, 0, 0, 0.3);
        }
        
        .quick-actions h2 i {
            background: var(--neon-green);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            animation: actionIconSpin 4s linear infinite;
        }
        
        @keyframes actionIconSpin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
        .actions-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 1.5rem;
        }
        
        .action-card {
            background: rgba(255, 255, 255, 0.08);
            border: 1px solid var(--glass-border);
            border-radius: 20px;
            padding: 2rem;
            text-align: center;
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            text-decoration: none;
            color: white;
            backdrop-filter: blur(15px);
            position: relative;
            overflow: hidden;
        }
        
        .action-card::before {
            content: '';
            position: absolute;
            top: 0; left: -100%; width: 100%; height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.1), transparent);
            transition: all 0.5s ease;
        }
        
        .action-card:hover {
            transform: translateY(-8px) scale(1.03);
            box-shadow: 
                0 20px 60px rgba(0, 0, 0, 0.3),
                0 0 30px rgba(255, 255, 255, 0.2);
            background: rgba(255, 255, 255, 0.12);
            border-color: rgba(255, 255, 255, 0.3);
        }
        
        .action-card:hover::before {
            left: 100%;
        }
        
        .action-card i {
            font-size: 3rem;
            background: var(--cosmic-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            margin-bottom: 1.5rem;
            display: block;
            animation: actionIconFloat 3s ease-in-out infinite;
        }
        
        @keyframes actionIconFloat {
            0%, 100% { transform: translateY(0px); }
            50% { transform: translateY(-10px); }
        }
        
        .action-card h3 {
            font-size: 1.2rem;
            font-weight: 700;
            margin-bottom: 0.75rem;
            text-shadow: 0 1px 10px rgba(0, 0, 0, 0.3);
        }
        
        .action-card p {
            font-size: 0.9rem;
            color: rgba(255, 255, 255, 0.8);
            line-height: 1.5;
            text-shadow: 0 1px 5px rgba(0, 0, 0, 0.3);
        }
        
        @media (max-width: 768px) {
            .nav-menu {
                display: none;
            }
            
            .main-content {
                padding: 1rem;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .quick-actions {
                grid-template-columns: 1fr;
            }
        }
        
        .logout-btn {
            background: var(--neon-orange);
            color: white;
            padding: 0.75rem 1.5rem;
            border-radius: 25px;
            text-decoration: none;
            font-weight: 600;
            transition: all 0.3s ease;
            border: 1px solid rgba(255, 255, 255, 0.2);
            box-shadow: 0 0 20px rgba(253, 203, 110, 0.3);
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .logout-btn:hover {
            transform: translateY(-3px) scale(1.05);
            box-shadow: 0 15px 40px rgba(253, 203, 110, 0.5);
            background: var(--neon-pink);
        }
    </style>
</head>
<body>
    <!-- Top Navigation -->
    <nav class="navbar">
        <div class="nav-container">
            <a href="#" class="nav-brand">
                <i class="fas fa-shield-alt"></i>
                Admin Control Panel
            </a>
            
            <ul class="nav-menu">
                <li><a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp" class="nav-link active">Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/user-management.jsp" class="nav-link">Users</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/bus-info.jsp" class="nav-link">Fleet</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/schedule-management.jsp" class="nav-link">Routes</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/booking-manager.jsp" class="nav-link">Bookings</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/admin-feedback.jsp" class="nav-link">Feedback</a></li>
                <li><a href="${pageContext.request.contextPath}/fleet-tracking" class="nav-link">Tracking</a></li>
                <li><a href="${pageContext.request.contextPath}/activity-logs" class="nav-link">Logs</a></li>
            </ul>
            
            <div class="user-menu">
                <div class="user-avatar">
                    <%= session.getAttribute("userFullName") != null ? session.getAttribute("userFullName").toString().charAt(0) : "A" %>
                </div>
                <div class="user-info">
                    <div class="user-name"><%= session.getAttribute("userFullName") %></div>
                    <div class="user-role">Administrator</div>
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
            <h1 class="page-title">Admin Dashboard</h1>
            <p class="page-subtitle">System overview and management controls</p>
        </div>
            
        <!-- Stats Grid -->
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-header">
                    <div class="stat-title">Total Users</div>
                    <div class="stat-icon users">
                        <i class="fas fa-users"></i>
                    </div>
                </div>
                <div class="stat-value"><%= stats.get("totalUsers") != null ? stats.get("totalUsers") : 0 %></div>
                <div class="stat-change">
                    <i class="fas fa-arrow-up"></i>
                    System registered
                </div>
            </div>

            <div class="stat-card">
                <div class="stat-header">
                    <div class="stat-title">Fleet Vehicles</div>
                    <div class="stat-icon buses">
                        <i class="fas fa-bus"></i>
                    </div>
                </div>
                <div class="stat-value"><%= stats.get("totalBuses") != null ? stats.get("totalBuses") : 0 %></div>
                <div class="stat-change">
                    <i class="fas fa-check-circle"></i>
                    <%= stats.get("activeBuses") != null ? stats.get("activeBuses") : 0 %> operational
                </div>
            </div>

            <div class="stat-card">
                <div class="stat-header">
                    <div class="stat-title">Active Routes</div>
                    <div class="stat-icon schedules">
                        <i class="fas fa-route"></i>
                    </div>
                </div>
                <div class="stat-value"><%= stats.get("totalSchedules") != null ? stats.get("totalSchedules") : 0 %></div>
                <div class="stat-change">
                    <i class="fas fa-map-marked-alt"></i>
                    Scheduled routes
                </div>
            </div>

            <div class="stat-card">
                <div class="stat-header">
                    <div class="stat-title">Total Bookings</div>
                    <div class="stat-icon revenue">
                        <i class="fas fa-ticket-alt"></i>
                    </div>
                </div>
                <div class="stat-value"><%= totalBookings %></div>
                <div class="stat-change">
                    <i class="fas fa-chart-line"></i>
                    All time bookings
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
                    <a href="${pageContext.request.contextPath}/jsp/user-management.jsp" class="action-btn">
                        <div class="action-icon">
                            <i class="fas fa-users"></i>
                        </div>
                        <div>
                            <div>User Management</div>
                            <small>Manage passenger accounts</small>
                        </div>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/jsp/bus-info.jsp" class="action-btn">
                        <div class="action-icon">
                            <i class="fas fa-bus"></i>
                        </div>
                        <div>
                            <div>Fleet Management</div>
                            <small>Monitor vehicle operations</small>
                        </div>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/jsp/schedule-management.jsp" class="action-btn">
                        <div class="action-icon">
                            <i class="fas fa-route"></i>
                        </div>
                        <div>
                            <div>Route Planning</div>
                            <small>Optimize schedules</small>
                        </div>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/jsp/booking-manager.jsp" class="action-btn">
                        <div class="action-icon">
                            <i class="fas fa-ticket-alt"></i>
                        </div>
                        <div>
                            <div>Booking Manager</div>
                            <small>Dynamic pricing control</small>
                        </div>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/jsp/admin-feedback.jsp" class="action-btn">
                        <div class="action-icon">
                            <i class="fas fa-comment-dots"></i>
                        </div>
                        <div>
                            <div>Feedback Center</div>
                            <small>Customer support</small>
                        </div>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/fleet-tracking" class="action-btn">
                        <div class="action-icon">
                            <i class="fas fa-map-marker-alt"></i>
                        </div>
                        <div>
                            <div>Fleet Tracking</div>
                            <small>Real-time GPS monitoring</small>
                        </div>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/activity-logs" class="action-btn">
                        <div class="action-icon">
                            <i class="fas fa-history"></i>
                        </div>
                        <div>
                            <div>Activity Logs</div>
                            <small>System audit trail</small>
                        </div>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/maintenance" class="action-btn">
                        <div class="action-icon">
                            <i class="fas fa-tools"></i>
                        </div>
                        <div>
                            <div>Maintenance</div>
                            <small>Vehicle service tracking</small>
                        </div>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/jsp/route-optimization.jsp" class="action-btn">
                        <div class="action-icon">
                            <i class="fas fa-route"></i>
                        </div>
                        <div>
                            <div>Route Optimization</div>
                            <small>AI-powered route planning</small>
                        </div>
                    </a>
                </div>
            </div>
        </div>
    </main>

    <%@ include file="includes/footer.jsp" %>

</body>
</html>