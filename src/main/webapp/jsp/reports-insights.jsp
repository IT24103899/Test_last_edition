<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.ReportsDAO" %>
<%@ page import="java.util.*" %>
<%@ page import="java.text.DecimalFormat" %>
<%
    String userRole = (String) session.getAttribute("userRole");
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
    
    // Fetch real data from database
    ReportsDAO reportsDAO = new ReportsDAO();
    Map<String, Object> reportsData = reportsDAO.getReportsData();
    
    DecimalFormat df = new DecimalFormat("#,##0.00");
    DecimalFormat intFormat = new DecimalFormat("#,##0");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Reports & Insights - Premium Travel</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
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
        
        .dashboard { display: flex; min-height: 100vh; position: relative; }
        
        .sidebar {
            width: 320px;
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border-right: 1px solid var(--glass-border);
            position: fixed;
            height: 100vh;
            overflow-y: auto;
            z-index: 1000;
            box-shadow: 0 25px 80px rgba(0, 0, 0, 0.3), inset 0 1px 0 rgba(255, 255, 255, 0.1);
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
        
        @keyframes headerGlow { 0%, 100% { opacity: 1; } 50% { opacity: 0.7; } }
        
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
        
        @keyframes iconPulse { 0%, 100% { transform: scale(1); } 50% { transform: scale(1.1); } }
        
        .sidebar ul { list-style: none; padding: 1.5rem 0; }
        .sidebar li { margin: 0.5rem 1.5rem; }
        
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
        
        .sidebar a:hover::before, .sidebar a.active::before { left: 0; }
        .sidebar a:hover, .sidebar a.active {
            color: white;
            transform: translateX(10px) scale(1.02);
            box-shadow: 0 15px 40px rgba(0, 212, 255, 0.4), 0 0 30px rgba(0, 212, 255, 0.3);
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
            box-shadow: 0 25px 80px rgba(0, 0, 0, 0.2), inset 0 1px 0 rgba(255, 255, 255, 0.1);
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
        }
        
        .stats-overview {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 2rem;
            margin-bottom: 2.5rem;
        }
        
        .stat-card {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border-radius: 25px;
            padding: 2rem;
            box-shadow: 0 25px 80px rgba(0, 0, 0, 0.2), inset 0 1px 0 rgba(255, 255, 255, 0.1);
            border: 1px solid var(--glass-border);
            position: relative;
            overflow: hidden;
            transition: all 0.5s cubic-bezier(0.4, 0, 0.2, 1);
        }
        
        .stat-card::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 5px;
            background: var(--cosmic-gradient);
            border-radius: 25px 25px 0 0;
        }
        
        .stat-card:hover {
            transform: translateY(-10px) scale(1.02);
            box-shadow: 0 35px 100px rgba(0, 0, 0, 0.3), 0 0 40px rgba(255, 255, 255, 0.1);
        }
        
        .stat-icon {
            width: 70px;
            height: 70px;
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.8rem;
            color: white;
            margin-bottom: 1.5rem;
            border: 2px solid rgba(255, 255, 255, 0.2);
        }
        
        .stat-icon.revenue { background: var(--neon-orange); }
        .stat-icon.bookings { background: var(--neon-pink); }
        .stat-icon.routes { background: var(--neon-green); }
        .stat-icon.satisfaction { background: var(--neon-blue); }
        
        .stat-number {
            font-size: 2.5rem;
            font-weight: 900;
            color: white;
            margin-bottom: 0.5rem;
            text-shadow: 0 2px 20px rgba(0, 0, 0, 0.5);
        }
        
        .stat-label {
            color: rgba(255, 255, 255, 0.9);
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 1px;
            font-size: 0.85rem;
        }
        
        .charts-section {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 2rem;
            margin-bottom: 2rem;
        }
        
        .chart-card {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border-radius: 25px;
            padding: 2rem;
            box-shadow: 0 25px 80px rgba(0, 0, 0, 0.2), inset 0 1px 0 rgba(255, 255, 255, 0.1);
            border: 1px solid var(--glass-border);
            position: relative;
            overflow: hidden;
        }
        
        .chart-card::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 4px;
            background: var(--cosmic-gradient);
            border-radius: 25px 25px 0 0;
        }
        
        .chart-title {
            color: white;
            font-size: 1.5rem;
            font-weight: 700;
            margin-bottom: 2rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .chart-container {
            position: relative;
            height: 400px;
        }
        
        .insights-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(350px, 1fr));
            gap: 2rem;
        }
        
        .insight-card {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border-radius: 25px;
            padding: 2rem;
            box-shadow: 0 25px 80px rgba(0, 0, 0, 0.2), inset 0 1px 0 rgba(255, 255, 255, 0.1);
            border: 1px solid var(--glass-border);
            position: relative;
            overflow: hidden;
            transition: all 0.3s ease;
        }
        
        .insight-card::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 4px;
            background: var(--cosmic-gradient);
            border-radius: 25px 25px 0 0;
        }
        
        .insight-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 30px 90px rgba(0, 0, 0, 0.3);
        }
        
        .insight-header {
            display: flex;
            align-items: center;
            gap: 1rem;
            margin-bottom: 1.5rem;
        }
        
        .insight-icon {
            width: 50px;
            height: 50px;
            border-radius: 15px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            color: white;
        }
        
        .insight-icon.trend { background: var(--neon-green); }
        .insight-icon.alert { background: var(--neon-pink); }
        .insight-icon.recommendation { background: var(--neon-blue); }
        
        .insight-title {
            color: white;
            font-size: 1.2rem;
            font-weight: 700;
        }
        
        .insight-content {
            color: rgba(255, 255, 255, 0.9);
            line-height: 1.6;
            margin-bottom: 1rem;
        }
        
        .insight-metric {
            background: rgba(255, 255, 255, 0.1);
            padding: 1rem;
            border-radius: 15px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .metric-label {
            color: rgba(255, 255, 255, 0.8);
            font-size: 0.9rem;
        }
        
        .metric-value {
            color: white;
            font-weight: 700;
            font-size: 1.1rem;
        }
        
        @media (max-width: 1024px) {
            .sidebar { width: 280px; }
            .main-content { margin-left: 280px; }
            .charts-section { grid-template-columns: 1fr; }
        }
        
        @media (max-width: 768px) {
            .sidebar { width: 100%; position: relative; height: auto; }
            .main-content { margin-left: 0; padding: 1rem; }
            .header { flex-direction: column; gap: 1rem; text-align: center; }
            .stats-overview { grid-template-columns: 1fr; }
            .insights-grid { grid-template-columns: 1fr; }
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
                <li><a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp"><i class="fas fa-chart-pie"></i> Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/user-management.jsp"><i class="fas fa-users-cog"></i> User Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/bus-info.jsp"><i class="fas fa-bus-alt"></i> Fleet Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/schedule-management.jsp"><i class="fas fa-route"></i> Route Planning</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/admin-feedback.jsp"><i class="fas fa-comment-dots"></i> Feedback Center</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/booking.jsp"><i class="fas fa-clipboard-list"></i> Booking Analytics</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/reports-insights.jsp" class="active"><i class="fas fa-chart-line"></i> Reports & Insights</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/system-settings.jsp"><i class="fas fa-cog"></i> System Settings</a></li>
            </ul>
        </div>
        
        <div class="main-content">
            <div class="header">
                <h1><i class="fas fa-chart-line"></i> Reports & Insights</h1>
                <div class="user-info">
                    <div class="user-avatar">
                        <%= session.getAttribute("userFullName") != null ? session.getAttribute("userFullName").toString().charAt(0) : "A" %>
                    </div>
                    <div class="user-details">
                        <span>Welcome, <%= session.getAttribute("userFullName") %></span>
                        <span class="role-badge">Administrator</span>
                    </div>
                </div>
            </div>
            
            <div class="stats-overview">
                <div class="stat-card">
                    <div class="stat-icon revenue">
                        <i class="fas fa-coins"></i>
                    </div>
                    <div class="stat-number">LKR <%= df.format((Double)reportsData.get("totalRevenue")) %></div>
                    <div class="stat-label">Total Revenue</div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon bookings">
                        <i class="fas fa-ticket-alt"></i>
                    </div>
                    <div class="stat-number"><%= intFormat.format((Integer)reportsData.get("totalBookings")) %></div>
                    <div class="stat-label">Total Bookings</div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon routes">
                        <i class="fas fa-map-marked-alt"></i>
                    </div>
                    <div class="stat-number"><%= reportsData.get("activeRoutes") %></div>
                    <div class="stat-label">Active Routes</div>
                </div>
                
                <div class="stat-card">
                    <div class="stat-icon satisfaction">
                        <i class="fas fa-star"></i>
                    </div>
                    <div class="stat-number"><%= reportsData.get("avgRating") %></div>
                    <div class="stat-label">Avg Rating</div>
                </div>
            </div>
            
            <div class="charts-section">
                <div class="chart-card">
                    <div class="chart-title">
                        <i class="fas fa-chart-area"></i> Revenue Analytics
                    </div>
                    <div class="chart-container">
                        <canvas id="revenueChart"></canvas>
                    </div>
                </div>
                
                <div class="chart-card">
                    <div class="chart-title">
                        <i class="fas fa-chart-pie"></i> Booking Distribution
                    </div>
                    <div class="chart-container">
                        <canvas id="bookingChart"></canvas>
                    </div>
                </div>
            </div>
            
            <div class="insights-grid">
                <div class="insight-card">
                    <div class="insight-header">
                        <div class="insight-icon trend">
                            <i class="fas fa-trending-up"></i>
                        </div>
                        <div class="insight-title">Growth Trends</div>
                    </div>
                    <div class="insight-content">
                        <% 
                        Double growth = (Double)reportsData.get("monthlyGrowth");
                        String growthText = growth >= 0 ? "increased" : "decreased";
                        %>
                        Bookings have <%= growthText %> by <%= Math.abs(growth) %>% this month compared to last month. Peak hours are between 8-10 AM and 6-8 PM.
                    </div>
                    <div class="insight-metric">
                        <span class="metric-label">Monthly Growth</span>
                        <span class="metric-value"><%= growth >= 0 ? "+" : "" %><%= growth %>%</span>
                    </div>
                </div>
                
                <div class="insight-card">
                    <div class="insight-header">
                        <div class="insight-icon alert">
                            <i class="fas fa-exclamation-triangle"></i>
                        </div>
                        <div class="insight-title">Performance Alerts</div>
                    </div>
                    <div class="insight-content">
                        <% 
                        Integer pendingFeedback = (Integer)reportsData.get("pendingFeedback");
                        %>
                        <%= pendingFeedback %> feedback items are pending review. Prompt responses improve customer satisfaction.
                    </div>
                    <div class="insight-metric">
                        <span class="metric-label">Pending Reviews</span>
                        <span class="metric-value"><%= pendingFeedback %></span>
                    </div>
                </div>
                
                <div class="insight-card">
                    <div class="insight-header">
                        <div class="insight-icon recommendation">
                            <i class="fas fa-lightbulb"></i>
                        </div>
                        <div class="insight-title">Recommendations</div>
                    </div>
                    <div class="insight-content">
                        <% 
                        List<Map<String, Object>> topRoutes = (List<Map<String, Object>>)reportsData.get("topRoutes");
                        String topRoute = topRoutes.size() > 0 ? (String)topRoutes.get(0).get("route") : "N/A";
                        Integer topBookings = topRoutes.size() > 0 ? (Integer)topRoutes.get(0).get("bookings") : 0;
                        %>
                        Route "<%= topRoute %>" is your most popular with <%= topBookings %> bookings. Consider adding more buses during peak hours.
                    </div>
                    <div class="insight-metric">
                        <span class="metric-label">Top Route Bookings</span>
                        <span class="metric-value"><%= topBookings %></span>
                    </div>
                </div>
                
                <div class="insight-card">
                    <div class="insight-header">
                        <div class="insight-icon trend">
                            <i class="fas fa-users"></i>
                        </div>
                        <div class="insight-title">Customer Insights</div>
                    </div>
                    <div class="insight-content">
                        <% 
                        Integer totalFeedback = (Integer)reportsData.get("totalFeedback");
                        Double feedbackRating = (Double)reportsData.get("feedbackRating");
                        %>
                        You have received <%= totalFeedback %> customer feedback entries with an average rating of <%= feedbackRating %>/5.
                    </div>
                    <div class="insight-metric">
                        <span class="metric-label">Customer Satisfaction</span>
                        <span class="metric-value"><%= feedbackRating %>/5</span>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        // Revenue Chart with real data
        const revenueCtx = document.getElementById('revenueChart').getContext('2d');
        <% 
        List<Map<String, Object>> monthlyRevenue = (List<Map<String, Object>>)reportsData.get("monthlyRevenue");
        StringBuilder labels = new StringBuilder();
        StringBuilder data = new StringBuilder();
        String[] months = {"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"};
        
        for (int i = 0; i < monthlyRevenue.size(); i++) {
            Map<String, Object> monthData = monthlyRevenue.get(i);
            int month = (Integer)monthData.get("month");
            double revenue = (Double)monthData.get("revenue");
            
            if (i > 0) {
                labels.append(", ");
                data.append(", ");
            }
            labels.append("'").append(months[month-1]).append("'");
            data.append(revenue);
        }
        %>
        new Chart(revenueCtx, {
            type: 'line',
            data: {
                labels: [<%= labels.toString() %>],
                datasets: [{
                    label: 'Revenue (LKR)',
                    data: [<%= data.toString() %>],
                    borderColor: '#00d4ff',
                    backgroundColor: 'rgba(0, 212, 255, 0.1)',
                    borderWidth: 3,
                    fill: true,
                    tension: 0.4
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { labels: { color: 'white' } }
                },
                scales: {
                    x: { ticks: { color: 'white' }, grid: { color: 'rgba(255,255,255,0.1)' } },
                    y: { ticks: { color: 'white' }, grid: { color: 'rgba(255,255,255,0.1)' } }
                }
            }
        });

        // Booking Distribution Chart with real data
        const bookingCtx = document.getElementById('bookingChart').getContext('2d');
        <% 
        Map<String, Integer> bookingDist = (Map<String, Integer>)reportsData.get("bookingDistribution");
        StringBuilder distLabels = new StringBuilder();
        StringBuilder distData = new StringBuilder();
        int count = 0;
        
        for (Map.Entry<String, Integer> entry : bookingDist.entrySet()) {
            if (count > 0) {
                distLabels.append(", ");
                distData.append(", ");
            }
            distLabels.append("'").append(entry.getKey()).append("'");
            distData.append(entry.getValue());
            count++;
        }
        %>
        new Chart(bookingCtx, {
            type: 'doughnut',
            data: {
                labels: [<%= distLabels.toString() %>],
                datasets: [{
                    data: [<%= distData.toString() %>],
                    backgroundColor: ['#00d4ff', '#ff0844', '#00ff88', '#fdcb6e', '#a29bfe'],
                    borderWidth: 0
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: { labels: { color: 'white' } }
                }
            }
        });
    </script>
</body>
</html>