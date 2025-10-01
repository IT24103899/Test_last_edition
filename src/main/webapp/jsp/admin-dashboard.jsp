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
    <title>Admin Command Center - Premium Travel</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 50%, #f093fb 100%);
            --neon-blue: linear-gradient(135deg, #00d4ff 0%, #090979 100%);
            --neon-pink: linear-gradient(135deg, #ff0844 0%, #ffb199 100%);
            --neon-green: linear-gradient(135deg, #00ff88 0%, #00b4db 100%);
            --neon-purple: linear-gradient(135deg, #a29bfe 0%, #6c5ce7 100%);
            --neon-orange: linear-gradient(135deg, #fdcb6e 0%, #e17055 100%);
            --cosmic-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 25%, #f093fb 50%, #f5576c 75%, #4facfe 100%);
            --glass-bg: rgba(255, 255, 255, 0.08);
            --glass-border: rgba(255, 255, 255, 0.12);
            --dark-glass: rgba(0, 0, 0, 0.1);
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        
        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
            background-image: url('https://images.unsplash.com/photo-1451187580459-43490279c0fa?ixlib=rb-4.0.3&auto=format&fit=crop&w=2072&q=80');
            background-size: cover;
            background-position: center;
            background-attachment: fixed;
            min-height: 100vh;
            position: relative;
            overflow-x: hidden;
        }
        
        body::before {
            content: '';
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.92), rgba(118, 75, 162, 0.88), rgba(240, 147, 251, 0.85));
            z-index: -1;
            animation: cosmicFlow 15s ease-in-out infinite;
        }
        
        @keyframes cosmicFlow {
            0%, 100% { background: linear-gradient(135deg, rgba(102, 126, 234, 0.92), rgba(118, 75, 162, 0.88)); }
            25% { background: linear-gradient(135deg, rgba(240, 147, 251, 0.88), rgba(245, 87, 108, 0.92)); }
            50% { background: linear-gradient(135deg, rgba(79, 172, 254, 0.88), rgba(0, 242, 254, 0.92)); }
            75% { background: linear-gradient(135deg, rgba(0, 255, 136, 0.88), rgba(0, 180, 219, 0.92)); }
        }
        
        .dashboard {
            display: flex;
            min-height: 100vh;
            position: relative;
        }
        
        .sidebar {
            width: 320px;
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border-right: 1px solid var(--glass-border);
            position: fixed;
            height: 100vh;
            overflow-y: auto;
            z-index: 1000;
            box-shadow: 
                0 25px 80px rgba(0, 0, 0, 0.3),
                inset 0 1px 0 rgba(255, 255, 255, 0.1);
        }
        
        .sidebar-header {
            padding: 2.5rem 2rem;
            border-bottom: 1px solid var(--glass-border);
            background: rgba(255, 255, 255, 0.05);
            position: relative;
            overflow: hidden;
        }
        
        .sidebar-header::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 3px;
            background: var(--cosmic-gradient);
            animation: headerGlow 4s ease-in-out infinite;
        }
        
        @keyframes headerGlow {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.7; }
        }
        
        .sidebar h2 {
            color: white;
            font-size: 1.6rem;
            font-weight: 800;
            text-shadow: 0 2px 20px rgba(0, 0, 0, 0.5);
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }
        
        .sidebar h2 i {
            font-size: 2rem;
            background: var(--neon-blue);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            animation: iconPulse 3s ease-in-out infinite;
        }
        
        @keyframes iconPulse {
            0%, 100% { transform: scale(1); }
            50% { transform: scale(1.1); }
        }
        
        .sidebar ul {
            list-style: none;
            padding: 1.5rem 0;
        }
        
        .sidebar li {
            margin: 0.5rem 1.5rem;
        }
        
        .sidebar a {
            display: flex;
            align-items: center;
            padding: 1rem 1.5rem;
            color: rgba(255, 255, 255, 0.85);
            text-decoration: none;
            border-radius: 15px;
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            font-weight: 600;
            font-size: 0.95rem;
            position: relative;
            overflow: hidden;
            margin-bottom: 0.25rem;
        }
        
        .sidebar a::before {
            content: '';
            position: absolute;
            top: 0; left: -100%; width: 100%; height: 100%;
            background: var(--neon-blue);
            transition: all 0.4s ease;
            z-index: -1;
            border-radius: 15px;
        }
        
        .sidebar a:hover::before,
        .sidebar a.active::before {
            left: 0;
        }
        
        .sidebar a:hover,
        .sidebar a.active {
            color: white;
            transform: translateX(10px) scale(1.02);
            box-shadow: 
                0 15px 40px rgba(0, 212, 255, 0.4),
                0 0 30px rgba(0, 212, 255, 0.3);
            text-shadow: 0 2px 10px rgba(0, 0, 0, 0.3);
        }
        
        .sidebar a i {
            margin-right: 1rem;
            width: 24px;
            font-size: 1.1rem;
            text-align: center;
            transition: all 0.3s ease;
        }
        
        .sidebar a:hover i {
            transform: scale(1.2) rotate(5deg);
            filter: drop-shadow(0 0 8px rgba(255, 255, 255, 0.6));
        }
        
        .main-content {
            flex: 1;
            margin-left: 320px;
            padding: 2rem;
            overflow-y: auto;
            min-height: 100vh;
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
        
        @media (max-width: 1024px) {
            .sidebar {
                width: 280px;
            }
            
            .main-content {
                margin-left: 280px;
            }
        }
        
        @media (max-width: 768px) {
            .sidebar {
                width: 100%;
                position: relative;
                height: auto;
            }
            
            .main-content {
                margin-left: 0;
                padding: 1rem;
            }
            
            .header {
                flex-direction: column;
                gap: 1rem;
                text-align: center;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .actions-grid {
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
    <div class="dashboard">
        <div class="sidebar">
            <div class="sidebar-header">
                <h2><i class="fas fa-rocket"></i> Command Center</h2>
            </div>
            <ul>
                <li><a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp" class="active"><i class="fas fa-chart-pie"></i> Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/user-management.jsp"><i class="fas fa-users-cog"></i> User Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/bus-info.jsp"><i class="fas fa-bus-alt"></i> Fleet Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/schedule-management.jsp"><i class="fas fa-route"></i> Route Planning</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/admin-feedback.jsp"><i class="fas fa-comment-dots"></i> Feedback Center</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/booking-analytics.jsp"><i class="fas fa-clipboard-list"></i> Booking Analytics</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/reports-insights.jsp"><i class="fas fa-chart-line"></i> Reports & Insights</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/system-settings.jsp"><i class="fas fa-cog"></i> System Settings</a></li>
            </ul>
        </div>
        
        <div class="main-content">
            <div class="header">
                <h1><i class="fas fa-satellite-dish"></i> Command Center</h1>
                <div class="user-info">
                    <div class="user-avatar">
                        <i class="fas fa-user-astronaut"></i>
                    </div>
                    <div class="user-details">
                        <span>Welcome, <%= session.getAttribute("userFullName") %></span>
                        <span class="role-badge">System Administrator</span>
                    </div>
                    <a href="${pageContext.request.contextPath}/logout" class="logout-btn">
                        <i class="fas fa-power-off"></i> Logout
                    </a>
                </div>
            </div>
            
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-header">
                        <div class="stat-icon users">
                            <i class="fas fa-users-cog"></i>
                        </div>
                    </div>
                    <div class="stat-number"><%= stats.get("totalUsers") != null ? stats.get("totalUsers") : 0 %></div>
                    <div class="stat-label">Total Users</div>
                    <div class="stat-trend">
                        <i class="fas fa-users"></i>
                        <span>System registered</span>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-header">
                        <div class="stat-icon buses">
                            <i class="fas fa-shuttle-van"></i>
                        </div>
                    </div>
                    <div class="stat-number"><%= stats.get("totalBuses") != null ? stats.get("totalBuses") : 0 %></div>
                    <div class="stat-label">Fleet Vehicles</div>
                    <div class="stat-trend">
                        <i class="fas fa-check-circle"></i>
                        <span><%= stats.get("activeBuses") != null ? stats.get("activeBuses") : 0 %> operational</span>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-header">
                        <div class="stat-icon schedules">
                            <i class="fas fa-map-marked-alt"></i>
                        </div>
                    </div>
                    <div class="stat-number"><%= stats.get("totalSchedules") != null ? stats.get("totalSchedules") : 0 %></div>
                    <div class="stat-label">Active Routes</div>
                    <div class="stat-trend">
                        <i class="fas fa-route"></i>
                        <span>Scheduled routes</span>
                    </div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-header">
                        <div class="stat-icon revenue">
                            <i class="fas fa-ticket-alt"></i>
                        </div>
                    </div>
                    <div class="stat-number"><%= totalBookings %></div>
                    <div class="stat-label">Total Bookings</div>
                    <div class="stat-trend">
                        <i class="fas fa-chart-line"></i>
                        <span>All time bookings</span>
                    </div>
                </div>
            </div>
            
            <div class="quick-actions">
                <h2><i class="fas fa-rocket"></i> Mission Control</h2>
                <div class="actions-grid">
                    <a href="${pageContext.request.contextPath}/jsp/user-management.jsp" class="action-card">
                        <i class="fas fa-users-gear"></i>
                        <h3>User Operations</h3>
                        <p>Manage passenger accounts and permissions</p>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/jsp/bus-info.jsp" class="action-card">
                        <i class="fas fa-truck-monster"></i>
                        <h3>Fleet Command</h3>
                        <p>Monitor and control vehicle operations</p>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/schedule-management" class="action-card">
                        <i class="fas fa-satellite"></i>
                        <h3>Route Intelligence</h3>
                        <p>Optimize schedules and route planning</p>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/jsp/booking-analytics.jsp" class="action-card">
                        <i class="fas fa-chart-network"></i>
                        <h3>Booking Analytics</h3>
                        <p>Comprehensive booking data and insights</p>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/jsp/admin-feedback.jsp" class="action-card">
                        <i class="fas fa-headset"></i>
                        <h3>Support Center</h3>
                        <p>Customer feedback and support management</p>
                    </a>
                    
                    <a href="${pageContext.request.contextPath}/maintenance" class="action-card">
                        <i class="fas fa-tools"></i>
                        <h3>Maintenance Bay</h3>
                        <p>Vehicle maintenance and service tracking</p>
                    </a>
                </div>
            </div>
        </div>
    </div>
</body>
</html>