<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.BookingDAO, model.Booking, java.util.List, java.text.SimpleDateFormat, java.util.Map, java.util.HashMap, java.util.ArrayList" %>
<%
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
    
    BookingDAO bookingDAO = new BookingDAO();
    List<Booking> allBookings = bookingDAO.getAllBookings();
    
    // Calculate analytics
    int totalBookings = allBookings.size();
    double totalRevenue = 0;
    int confirmedBookings = 0;
    int totalPassengers = 0;
    Map<String, Integer> routeStats = new HashMap<>();
    Map<String, Integer> busStats = new HashMap<>();
    Map<String, Double> monthlyRevenue = new HashMap<>();
    
    SimpleDateFormat monthFormat = new SimpleDateFormat("MMM yyyy");
    
    for (Booking booking : allBookings) {
        totalRevenue += booking.getTotalFare();
        totalPassengers += booking.getPassengers();
        
        if ("CONFIRMED".equals(booking.getStatus())) {
            confirmedBookings++;
        }
        
        // Route statistics
        String route = booking.getRoute();
        routeStats.put(route, routeStats.getOrDefault(route, 0) + 1);
        
        // Bus statistics
        String busId = booking.getBusId();
        busStats.put(busId, busStats.getOrDefault(busId, 0) + 1);
        
        // Monthly revenue
        String month = monthFormat.format(booking.getBookingDate());
        monthlyRevenue.put(month, monthlyRevenue.getOrDefault(month, 0.0) + booking.getTotalFare());
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Booking Analytics - Admin Panel</title>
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
            --glass-bg: rgba(255, 255, 255, 0.08);
            --glass-border: rgba(255, 255, 255, 0.12);
        }
        
        * { margin: 0; padding: 0; box-sizing: border-box; }
        
        body {
            font-family: 'Inter', sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 25%, #f093fb 50%, #f5576c 75%, #4facfe 100%);
            min-height: 100vh;
        }
        
        .dashboard {
            display: flex;
            min-height: 100vh;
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
        }
        
        .sidebar-header {
            padding: 2.5rem 2rem;
            border-bottom: 1px solid var(--glass-border);
            background: rgba(255, 255, 255, 0.05);
        }
        
        .sidebar h2 {
            color: white;
            font-size: 1.6rem;
            font-weight: 800;
            display: flex;
            align-items: center;
            gap: 0.75rem;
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
            transition: all 0.4s ease;
            font-weight: 600;
            font-size: 0.95rem;
            margin-bottom: 0.25rem;
        }
        
        .sidebar a:hover,
        .sidebar a.active {
            background: var(--neon-blue);
            color: white;
            transform: translateX(10px);
        }
        
        .sidebar a i {
            margin-right: 1rem;
            width: 24px;
            font-size: 1.1rem;
            text-align: center;
        }
        
        .main-content {
            flex: 1;
            margin-left: 320px;
            padding: 2rem;
        }
        
        .analytics-container {
            max-width: 1400px;
            margin: 0 auto;
        }
        
        .header {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            padding: 2rem;
            border-radius: 20px;
            border: 1px solid var(--glass-border);
            margin-bottom: 2rem;
            text-align: center;
        }
        
        .header h1 {
            color: white;
            font-size: 2.5rem;
            font-weight: 800;
            margin-bottom: 0.5rem;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 1rem;
        }
        
        .header p {
            color: rgba(255, 255, 255, 0.8);
            font-size: 1.1rem;
        }
        

        
        .stats-overview {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }
        
        .stat-card {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border: 1px solid var(--glass-border);
            border-radius: 20px;
            padding: 2rem;
            text-align: center;
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
        }
        
        .stat-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: var(--primary-gradient);
            border-radius: 20px 20px 0 0;
        }
        
        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.2);
        }
        
        .stat-icon {
            width: 60px;
            height: 60px;
            border-radius: 15px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            color: white;
            margin: 0 auto 1rem;
        }
        
        .stat-icon.bookings { background: var(--neon-blue); }
        .stat-icon.revenue { background: var(--neon-green); }
        .stat-icon.passengers { background: var(--neon-purple); }
        .stat-icon.confirmed { background: var(--neon-orange); }
        
        .stat-number {
            font-size: 2.5rem;
            font-weight: 800;
            color: white;
            margin-bottom: 0.5rem;
        }
        
        .stat-label {
            color: rgba(255, 255, 255, 0.8);
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 1px;
            font-size: 0.9rem;
        }
        
        .bookings-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(400px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }
        
        .booking-card {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border: 1px solid var(--glass-border);
            border-radius: 20px;
            padding: 1.5rem;
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
        }
        
        .booking-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 3px;
            background: var(--primary-gradient);
            border-radius: 20px 20px 0 0;
        }
        
        .booking-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 15px 30px rgba(0, 0, 0, 0.2);
        }
        
        .booking-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1rem;
        }
        
        .booking-id {
            background: var(--neon-blue);
            color: white;
            padding: 0.5rem 1rem;
            border-radius: 10px;
            font-weight: 700;
            font-size: 0.9rem;
        }
        
        .booking-status {
            padding: 0.4rem 0.8rem;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            text-transform: uppercase;
        }
        
        .status-confirmed {
            background: rgba(0, 255, 136, 0.2);
            color: #00ff88;
            border: 1px solid rgba(0, 255, 136, 0.3);
        }
        
        .status-pending {
            background: rgba(253, 203, 110, 0.2);
            color: #fdcb6e;
            border: 1px solid rgba(253, 203, 110, 0.3);
        }
        
        .booking-info {
            color: white;
        }
        
        .info-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 0.8rem;
            padding: 0.5rem 0;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
        }
        
        .info-row:last-child {
            border-bottom: none;
            margin-bottom: 0;
        }
        
        .info-label {
            color: rgba(255, 255, 255, 0.7);
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .info-value {
            font-weight: 600;
            color: white;
        }
        
        .route-info {
            background: rgba(255, 255, 255, 0.05);
            padding: 1rem;
            border-radius: 10px;
            margin: 1rem 0;
        }
        
        .route-text {
            font-size: 1.1rem;
            font-weight: 700;
            color: white;
            text-align: center;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 1rem;
        }
        
        .fare-highlight {
            background: var(--neon-green);
            color: white;
            padding: 0.5rem 1rem;
            border-radius: 10px;
            font-weight: 700;
            font-size: 1.1rem;
        }
        
        .no-bookings {
            text-align: center;
            padding: 4rem 2rem;
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border: 1px solid var(--glass-border);
            border-radius: 20px;
            color: white;
        }
        
        .no-bookings i {
            font-size: 4rem;
            margin-bottom: 1rem;
            opacity: 0.5;
        }
        
        .filter-section {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border: 1px solid var(--glass-border);
            border-radius: 20px;
            padding: 1.5rem;
            margin-bottom: 2rem;
            display: flex;
            gap: 1rem;
            align-items: center;
            flex-wrap: wrap;
        }
        
        .filter-section select,
        .filter-section input {
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid var(--glass-border);
            border-radius: 10px;
            padding: 0.8rem 1rem;
            color: white;
            font-weight: 500;
        }
        
        .filter-section select option {
            background: #333;
            color: white;
        }
        
        @media (max-width: 768px) {
            .bookings-grid {
                grid-template-columns: 1fr;
            }
            
            .stats-overview {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .header h1 {
                font-size: 2rem;
            }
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
                <li><a href="${pageContext.request.contextPath}/jsp/booking-analytics.jsp" class="active"><i class="fas fa-clipboard-list"></i> Booking Analytics</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/reports-insights.jsp"><i class="fas fa-chart-line"></i> Reports & Insights</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/system-settings.jsp"><i class="fas fa-cog"></i> System Settings</a></li>
            </ul>
        </div>
        
        <div class="main-content">
            <div class="analytics-container">
        <div class="header">
            <h1><i class="fas fa-chart-bar"></i> Booking Analytics</h1>
            <p>Comprehensive overview of all booking data and statistics</p>
        </div>
        
        <div class="stats-overview">
            <div class="stat-card">
                <div class="stat-icon bookings">
                    <i class="fas fa-ticket-alt"></i>
                </div>
                <div class="stat-number"><%= totalBookings %></div>
                <div class="stat-label">Total Bookings</div>
            </div>
            
            <div class="stat-card">
                <div class="stat-icon revenue">
                    <i class="fas fa-dollar-sign"></i>
                </div>
                <div class="stat-number">LKR <%= String.format("%.0f", totalRevenue) %></div>
                <div class="stat-label">Total Revenue</div>
            </div>
            
            <div class="stat-card">
                <div class="stat-icon passengers">
                    <i class="fas fa-users"></i>
                </div>
                <div class="stat-number"><%= totalPassengers %></div>
                <div class="stat-label">Total Passengers</div>
            </div>
            
            <div class="stat-card">
                <div class="stat-icon confirmed">
                    <i class="fas fa-check-circle"></i>
                </div>
                <div class="stat-number"><%= confirmedBookings %></div>
                <div class="stat-label">Confirmed Bookings</div>
            </div>
            
            <div class="stat-card">
                <div class="stat-icon" style="background: var(--neon-pink);">
                    <i class="fas fa-route"></i>
                </div>
                <div class="stat-number"><%= routeStats.size() %></div>
                <div class="stat-label">Active Routes</div>
            </div>
            
            <div class="stat-card">
                <div class="stat-icon" style="background: var(--neon-orange);">
                    <i class="fas fa-calculator"></i>
                </div>
                <div class="stat-number">LKR <%= totalBookings > 0 ? String.format("%.0f", totalRevenue / totalBookings) : "0" %></div>
                <div class="stat-label">Average Fare</div>
            </div>
        </div>
        
        <!-- Top Performers Section -->
        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(400px, 1fr)); gap: 2rem; margin-bottom: 2rem;">
            <div style="background: var(--glass-bg); backdrop-filter: blur(30px); border: 1px solid var(--glass-border); border-radius: 20px; padding: 2rem; position: relative; overflow: hidden;">
                <div style="position: absolute; top: 0; left: 0; right: 0; height: 4px; background: var(--neon-blue); border-radius: 20px 20px 0 0;"></div>
                <h3 style="color: white; font-size: 1.5rem; font-weight: 700; margin-bottom: 1.5rem; display: flex; align-items: center; gap: 0.5rem;">
                    <i class="fas fa-trophy"></i> Top Routes
                </h3>
                <% 
                List<Map.Entry<String, Integer>> sortedRoutes = new ArrayList<>(routeStats.entrySet());
                sortedRoutes.sort((a, b) -> b.getValue().compareTo(a.getValue()));
                int routeCount = 0;
                for (Map.Entry<String, Integer> entry : sortedRoutes) {
                    if (routeCount >= 5) break;
                    routeCount++;
                %>
                    <div style="display: flex; justify-content: space-between; align-items: center; padding: 0.8rem 0; border-bottom: 1px solid rgba(255,255,255,0.1);">
                        <span style="color: white; font-weight: 500;"><%= entry.getKey() %></span>
                        <span style="background: var(--neon-blue); color: white; padding: 0.3rem 0.8rem; border-radius: 15px; font-weight: 600; font-size: 0.9rem;"><%= entry.getValue() %> bookings</span>
                    </div>
                <% } %>
            </div>
            
            <div style="background: var(--glass-bg); backdrop-filter: blur(30px); border: 1px solid var(--glass-border); border-radius: 20px; padding: 2rem; position: relative; overflow: hidden;">
                <div style="position: absolute; top: 0; left: 0; right: 0; height: 4px; background: var(--neon-green); border-radius: 20px 20px 0 0;"></div>
                <h3 style="color: white; font-size: 1.5rem; font-weight: 700; margin-bottom: 1.5rem; display: flex; align-items: center; gap: 0.5rem;">
                    <i class="fas fa-bus"></i> Top Buses
                </h3>
                <% 
                List<Map.Entry<String, Integer>> sortedBuses = new ArrayList<>(busStats.entrySet());
                sortedBuses.sort((a, b) -> b.getValue().compareTo(a.getValue()));
                int busCount = 0;
                for (Map.Entry<String, Integer> entry : sortedBuses) {
                    if (busCount >= 5) break;
                    busCount++;
                %>
                    <div style="display: flex; justify-content: space-between; align-items: center; padding: 0.8rem 0; border-bottom: 1px solid rgba(255,255,255,0.1);">
                        <span style="color: white; font-weight: 500;"><%= entry.getKey() %></span>
                        <span style="background: var(--neon-green); color: white; padding: 0.3rem 0.8rem; border-radius: 15px; font-weight: 600; font-size: 0.9rem;"><%= entry.getValue() %> bookings</span>
                    </div>
                <% } %>
            </div>
        </div>
        
        <div class="filter-section">
            <label style="color: white; font-weight: 600;">
                <i class="fas fa-filter"></i> Filter Bookings:
            </label>
            <select id="statusFilter">
                <option value="">All Status</option>
                <option value="CONFIRMED">Confirmed</option>
                <option value="PENDING">Pending</option>
                <option value="CANCELLED">Cancelled</option>
            </select>
            <select id="routeFilter">
                <option value="">All Routes</option>
                <% for (String route : routeStats.keySet()) { %>
                    <option value="<%= route %>"><%= route %></option>
                <% } %>
            </select>
            <input type="date" id="dateFilter" placeholder="Filter by date">
        </div>
        
        <% if (allBookings.isEmpty()) { %>
            <div class="no-bookings">
                <i class="fas fa-inbox"></i>
                <h2>No Bookings Found</h2>
                <p>There are currently no bookings in the system.</p>
            </div>
        <% } else { %>
            <div class="bookings-grid" id="bookingsGrid">
                <% 
                SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
                SimpleDateFormat timeFormat = new SimpleDateFormat("hh:mm a");
                
                for (Booking booking : allBookings) { 
                %>
                    <div class="booking-card" data-status="<%= booking.getStatus() %>" data-route="<%= booking.getRoute() %>" data-date="<%= booking.getTravelDate() %>">
                        <div class="booking-header">
                            <div class="booking-id">
                                <i class="fas fa-hashtag"></i> <%= booking.getBookingId() %>
                            </div>
                            <div class="booking-status status-<%= booking.getStatus().toLowerCase() %>">
                                <%= booking.getStatus() %>
                            </div>
                        </div>
                        
                        <div class="booking-info">
                            <div class="info-row">
                                <span class="info-label">
                                    <i class="fas fa-user"></i> Passenger
                                </span>
                                <span class="info-value"><%= booking.getUsername() %></span>
                            </div>
                            
                            <div class="route-info">
                                <div class="route-text">
                                    <i class="fas fa-map-marker-alt"></i>
                                    <%= booking.getRoute() %>
                                    <i class="fas fa-arrow-right"></i>
                                </div>
                            </div>
                            
                            <div class="info-row">
                                <span class="info-label">
                                    <i class="fas fa-bus"></i> Bus ID
                                </span>
                                <span class="info-value"><%= booking.getBusId() %></span>
                            </div>
                            
                            <div class="info-row">
                                <span class="info-label">
                                    <i class="fas fa-calendar"></i> Travel Date
                                </span>
                                <span class="info-value"><%= dateFormat.format(booking.getTravelDate()) %></span>
                            </div>
                            
                            <div class="info-row">
                                <span class="info-label">
                                    <i class="fas fa-users"></i> Passengers
                                </span>
                                <span class="info-value"><%= booking.getPassengers() %></span>
                            </div>
                            
                            <div class="info-row">
                                <span class="info-label">
                                    <i class="fas fa-chair"></i> Seats
                                </span>
                                <span class="info-value"><%= booking.getSeatNumbers() %></span>
                            </div>
                            
                            <div class="info-row">
                                <span class="info-label">
                                    <i class="fas fa-phone"></i> Contact
                                </span>
                                <span class="info-value"><%= booking.getContact() %></span>
                            </div>
                            
                            <div class="info-row">
                                <span class="info-label">
                                    <i class="fas fa-clock"></i> Booked On
                                </span>
                                <span class="info-value">
                                    <%= dateFormat.format(booking.getBookingDate()) %> 
                                    at <%= timeFormat.format(booking.getBookingDate()) %>
                                </span>
                            </div>
                            
                            <div class="info-row">
                                <span class="info-label">
                                    <i class="fas fa-money-bill-wave"></i> Total Fare
                                </span>
                                <span class="info-value fare-highlight">
                                    LKR <%= String.format("%.2f", booking.getTotalFare()) %>
                                </span>
                            </div>
                        </div>
                    </div>
                <% } %>
            </div>
        <% } %>
    </div>
    
    <script>
        // Filter functionality
        document.getElementById('statusFilter').addEventListener('change', filterBookings);
        document.getElementById('routeFilter').addEventListener('change', filterBookings);
        document.getElementById('dateFilter').addEventListener('change', filterBookings);
        
        function filterBookings() {
            const statusFilter = document.getElementById('statusFilter').value;
            const routeFilter = document.getElementById('routeFilter').value;
            const dateFilter = document.getElementById('dateFilter').value;
            const bookingCards = document.querySelectorAll('.booking-card');
            let visibleCount = 0;
            
            bookingCards.forEach(card => {
                let show = true;
                
                if (statusFilter && card.dataset.status !== statusFilter) {
                    show = false;
                }
                
                if (routeFilter && card.dataset.route !== routeFilter) {
                    show = false;
                }
                
                if (dateFilter && card.dataset.date !== dateFilter) {
                    show = false;
                }
                
                card.style.display = show ? 'block' : 'none';
                if (show) visibleCount++;
            });
            
            // Update visible count
            updateVisibleCount(visibleCount);
        }
        
        function updateVisibleCount(count) {
            let countElement = document.getElementById('visibleCount');
            if (!countElement) {
                countElement = document.createElement('div');
                countElement.id = 'visibleCount';
                countElement.style.cssText = 'color: white; font-weight: 600; margin-left: auto; padding: 0.8rem 1rem; background: rgba(255,255,255,0.1); border-radius: 10px;';
                document.querySelector('.filter-section').appendChild(countElement);
            }
            countElement.innerHTML = '<i class="fas fa-eye"></i> Showing ' + count + ' booking' + (count !== 1 ? 's' : '');
        }
        
        // Initialize count
        document.addEventListener('DOMContentLoaded', function() {
            const totalCards = document.querySelectorAll('.booking-card').length;
            updateVisibleCount(totalCards);
            
            // Add search functionality
            const searchInput = document.createElement('input');
            searchInput.type = 'text';
            searchInput.placeholder = 'Search bookings...';
            searchInput.style.cssText = 'background: rgba(255,255,255,0.1); border: 1px solid rgba(255,255,255,0.12); border-radius: 10px; padding: 0.8rem 1rem; color: white; font-weight: 500; flex: 1; max-width: 300px;';
            searchInput.addEventListener('input', function() {
                const searchTerm = this.value.toLowerCase();
                const bookingCards = document.querySelectorAll('.booking-card');
                let visibleCount = 0;
                
                bookingCards.forEach(card => {
                    const text = card.textContent.toLowerCase();
                    const shouldShow = text.includes(searchTerm);
                    card.style.display = shouldShow ? 'block' : 'none';
                    if (shouldShow) visibleCount++;
                });
                
                updateVisibleCount(visibleCount);
            });
            
            document.querySelector('.filter-section').insertBefore(searchInput, document.getElementById('statusFilter'));
        });
    </script>
            </div>
        </div>
    </div>
</body>
</html>