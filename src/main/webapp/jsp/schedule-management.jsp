<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Schedule" %>
<%@ page import="model.Bus" %>
<%@ page import="dao.ScheduleDAO" %>
<%@ page import="dao.BusDAO" %>
<%
    String userRole = (String) session.getAttribute("userRole");
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }

    List<Schedule> schedules = null;
    List<Bus> buses = null;
    String error = null;
    
    try {
        ScheduleDAO scheduleDAO = new ScheduleDAO();
        BusDAO busDAO = new BusDAO();
        schedules = scheduleDAO.getAllSchedules();
        buses = busDAO.getAllBuses();
        
        System.out.println("✅ Loaded " + (schedules != null ? schedules.size() : 0) + " schedules");
        System.out.println("✅ Loaded " + (buses != null ? buses.size() : 0) + " buses");
    } catch (Exception e) {
        error = "Error loading data: " + e.getMessage();
        System.err.println("❌ Error in schedule-management.jsp: " + e.getMessage());
        e.printStackTrace();
    }
    
    String success = (String) request.getAttribute("success");
    if (error == null) {
        error = (String) request.getAttribute("error");
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Schedule Management - Bus System</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800;900&display=swap">
    <style>
        :root {
            --cosmic-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 25%, #f093fb 50%, #f5576c 75%, #4facfe 100%);
            --neon-blue: linear-gradient(135deg, #00d4ff 0%, #090979 100%);
            --neon-pink: linear-gradient(135deg, #ff0844 0%, #ffb199 100%);
            --neon-green: linear-gradient(135deg, #00ff88 0%, #00b4db 100%);
            --neon-purple: linear-gradient(135deg, #a855f7 0%, #3b82f6 100%);
        }
        
        * { margin: 0; padding: 0; box-sizing: border-box; }
        
        body {
            font-family: 'Poppins', sans-serif;
            background: var(--cosmic-gradient);
            min-height: 100vh;
            animation: backgroundShift 15s ease-in-out infinite;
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
        
        .sidebar a:hover::before, .sidebar a.active::before { left: 0; }
        .sidebar a:hover, .sidebar a.active {
            color: white;
            transform: translateX(8px) scale(1.02);
            box-shadow: 0 0 25px rgba(0, 212, 255, 0.6);
        }
        
        .sidebar a i { margin-right: 1rem; width: 20px; font-size: 1.1rem; }
        
        .main-content {
            flex: 1;
            margin-left: 280px;
            min-height: 100vh;
            padding: 1rem;
        }
        
        .header {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            padding: 2rem 2.5rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid rgba(255, 255, 255, 0.18);
            border-radius: 2rem;
            margin-bottom: 2rem;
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
        
        .role-badge {
            padding: 0.5rem 1rem;
            border-radius: 25px;
            font-size: 0.75rem;
            font-weight: 700;
            text-transform: uppercase;
            background: var(--neon-pink);
            color: white;
            border: 1px solid rgba(255, 255, 255, 0.3);
        }
        
        .content-section {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            border-radius: 20px;
            padding: 2rem;
            margin-bottom: 2rem;
            border: 1px solid rgba(255, 255, 255, 0.18);
            animation: slideUp 0.6s ease-out;
        }
        
        @keyframes slideUp {
            from { opacity: 0; transform: translateY(30px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        .section-title {
            font-size: 1.8rem;
            font-weight: 800;
            color: white;
            margin-bottom: 2rem;
            display: flex;
            align-items: center;
            gap: 1rem;
        }
        
        .section-title i {
            background: var(--neon-blue);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        
        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }
        
        .form-group {
            position: relative;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: 600;
            color: white;
            font-size: 0.9rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .form-group input, .form-group select {
            width: 100%;
            padding: 1rem 1.5rem;
            border: 2px solid rgba(255, 255, 255, 0.2);
            border-radius: 12px;
            font-size: 1rem;
            background: rgba(255, 255, 255, 0.1);
            color: white;
            backdrop-filter: blur(10px);
            transition: all 0.3s ease;
        }
        
        .form-group input::placeholder {
            color: rgba(255, 255, 255, 0.6);
        }
        
        .form-group input:focus, .form-group select:focus {
            outline: none;
            border-color: rgba(0, 212, 255, 0.8);
            box-shadow: 0 0 20px rgba(0, 212, 255, 0.3);
            transform: translateY(-2px);
        }
        
        .form-group select option {
            background: #2c3e50;
            color: white;
        }
        
        .btn {
            padding: 1rem 2rem;
            border: none;
            border-radius: 12px;
            cursor: pointer;
            font-weight: 600;
            font-size: 0.95rem;
            transition: all 0.3s ease;
            display: inline-flex;
            align-items: center;
            gap: 0.75rem;
            position: relative;
            overflow: hidden;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin: 0.5rem;
        }
        
        .btn::before {
            content: '';
            position: absolute;
            top: 0; left: -100%;
            width: 100%; height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255,255,255,0.3), transparent);
            transition: left 0.6s;
        }
        
        .btn:hover::before { left: 100%; }
        .btn:hover {
            transform: translateY(-3px) scale(1.05);
            box-shadow: 0 15px 35px rgba(0,0,0,0.3);
        }
        
        .btn-primary {
            background: var(--neon-blue);
            color: white;
        }
        
        .btn-success {
            background: var(--neon-green);
            color: white;
        }
        
        .btn-danger {
            background: var(--neon-pink);
            color: white;
        }
        
        .btn-edit {
            background: var(--neon-purple);
            color: white;
            padding: 0.5rem 1rem;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-size: 0.8rem;
            margin: 0.25rem;
            transition: all 0.3s ease;
        }
        
        .btn-delete {
            background: var(--neon-pink);
            color: white;
            padding: 0.5rem 1rem;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-size: 0.8rem;
            margin: 0.25rem;
            transition: all 0.3s ease;
        }
        
        .table-container {
            background: rgba(255, 255, 255, 0.05);
            border-radius: 16px;
            overflow: hidden;
            border: 1px solid rgba(255, 255, 255, 0.1);
        }
        
        .table {
            width: 100%;
            border-collapse: collapse;
            color: white;
        }
        
        .table th {
            background: rgba(0, 0, 0, 0.3);
            padding: 1.5rem 1rem;
            text-align: left;
            font-weight: 700;
            text-transform: uppercase;
            font-size: 0.8rem;
            letter-spacing: 1px;
            border-bottom: 2px solid rgba(255, 255, 255, 0.1);
        }
        
        .table td {
            padding: 1.5rem 1rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
            vertical-align: middle;
        }
        
        .table tbody tr {
            transition: all 0.3s ease;
            position: relative;
        }
        
        .table tbody tr:hover {
            background: rgba(255, 255, 255, 0.1);
            transform: scale(1.01);
        }
        
        .frequency-badge {
            padding: 0.5rem 1rem;
            border-radius: 25px;
            font-size: 0.8rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            display: inline-block;
        }
        
        .frequency-badge.daily { background: var(--neon-green); color: white; }
        .frequency-badge.weekdays { background: var(--neon-blue); color: white; }
        .frequency-badge.weekends { background: var(--neon-pink); color: white; }
        .frequency-badge.weekly { background: var(--neon-purple); color: white; }
        
        .alert {
            padding: 1.5rem 2rem;
            margin: 1rem 0;
            border-radius: 12px;
            font-weight: 600;
            animation: slideUp 0.6s ease-out;
            border: 1px solid rgba(255, 255, 255, 0.2);
        }
        
        .alert-success {
            background: rgba(0, 255, 136, 0.2);
            color: #00ff88;
            border-left: 4px solid #00ff88;
        }
        
        .alert-error {
            background: rgba(255, 8, 68, 0.2);
            color: #ff0844;
            border-left: 4px solid #ff0844;
        }
        
        .modal {
            display: none;
            position: fixed;
            z-index: 1000;
            left: 0; top: 0;
            width: 100%; height: 100%;
            background: rgba(0, 0, 0, 0.8);
            backdrop-filter: blur(10px);
        }
        
        .modal-content {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            margin: 5% auto;
            padding: 0;
            border-radius: 20px;
            width: 90%;
            max-width: 600px;
            border: 1px solid rgba(255, 255, 255, 0.2);
            animation: modalSlide 0.3s ease-out;
        }
        
        @keyframes modalSlide {
            from { opacity: 0; transform: translateY(-50px) scale(0.9); }
            to { opacity: 1; transform: translateY(0) scale(1); }
        }
        
        .modal-header {
            padding: 2rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .modal-header h3 {
            color: white;
            font-size: 1.5rem;
            font-weight: 700;
        }
        
        .close {
            font-size: 2rem;
            font-weight: bold;
            cursor: pointer;
            color: rgba(255, 255, 255, 0.8);
            transition: all 0.3s ease;
        }
        
        .close:hover {
            color: #ff0844;
            transform: scale(1.2);
        }
        
        .modal-body {
            padding: 2rem;
        }
        
        .no-data {
            text-align: center;
            padding: 3rem;
            color: rgba(255, 255, 255, 0.6);
            font-size: 1.1rem;
        }
        
        .no-data i {
            font-size: 3rem;
            margin-bottom: 1rem;
            display: block;
        }
        
        @media (max-width: 768px) {
            .sidebar { width: 100%; position: relative; height: auto; }
            .main-content { margin-left: 0; }
            .header { flex-direction: column; gap: 1rem; }
            .form-grid { grid-template-columns: 1fr; }
            .table-container { overflow-x: auto; }
        }
    </style>
</head>
<body>
    <div class="dashboard">
        <div class="sidebar">
            <h2><i class="fas fa-rocket"></i> Bus System</h2>
            <ul>
                <li><a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp"><i class="fas fa-home"></i> Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/user-management.jsp"><i class="fas fa-users"></i> User Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/bus-info.jsp"><i class="fas fa-bus"></i> Bus Management</a></li>
                <li><a href="${pageContext.request.contextPath}/schedule-management" class="active"><i class="fas fa-calendar-alt"></i> Schedule Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/booking.jsp"><i class="fas fa-ticket-alt"></i> Bookings</a></li>
                <li><a href="${pageContext.request.contextPath}/logout"><i class="fas fa-sign-out-alt"></i> Logout</a></li>
            </ul>
        </div>

        <div class="main-content">
            <div class="header">
                <h1><i class="fas fa-calendar-alt"></i> Schedule Command Center</h1>
                <div class="user-info">
                    <div class="avatar"><%= session.getAttribute("userFullName") != null ? session.getAttribute("userFullName").toString().charAt(0) : "A" %></div>
                    <span><%= session.getAttribute("userFullName") %></span>
                    <span class="role-badge">Admin</span>
                </div>
            </div>

            <!-- Messages -->
            <% if (success != null) { %>
            <div class="alert alert-success">
                <i class="fas fa-check-circle"></i> <%= success %>
            </div>
            <% } %>
            <% if (error != null) { %>
            <div class="alert alert-error">
                <i class="fas fa-exclamation-triangle"></i> <%= error %>
            </div>
            <% } %>

            <!-- Add Schedule Form -->
            <div class="content-section">
                <h2 class="section-title">
                    <i class="fas fa-plus-circle"></i> Create New Schedule
                </h2>
                <form action="${pageContext.request.contextPath}/schedule-management" method="post">
                    <input type="hidden" name="action" value="add">
                    <div class="form-grid">
                        <div class="form-group">
                            <label><i class="fas fa-route"></i> Route</label>
                            <select name="route" required>
                                <option value="">Select Route</option>
                                <option value="Colombo - Kandy">Colombo ↔ Kandy</option>
                                <option value="Colombo - Galle">Colombo ↔ Galle</option>
                                <option value="Colombo - Jaffna">Colombo ↔ Jaffna</option>
                                <option value="Colombo - Trincomalee">Colombo ↔ Trincomalee</option>
                                <option value="Colombo - Anuradhapura">Colombo ↔ Anuradhapura</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label><i class="fas fa-clock"></i> Departure Time</label>
                            <input type="time" name="departureTime" required>
                        </div>
                        <div class="form-group">
                            <label><i class="fas fa-flag-checkered"></i> Arrival Time</label>
                            <input type="time" name="arrivalTime" required>
                        </div>
                        <div class="form-group">
                            <label><i class="fas fa-bus"></i> Bus</label>
                            <select name="busId" required>
                                <option value="">Select Bus</option>
                                <% if (buses != null) {
                                    for (Bus bus : buses) {
                                        if ("available".equals(bus.getStatus())) { %>
                                <option value="<%= bus.getBusId() %>">🚌 <%= bus.getBusId() %> - <%= bus.getModel() != null ? bus.getModel() : "Unknown Model" %></option>
                                <%      }
                                }
                                } else { %>
                                <option value="">No available buses</option>
                                <% } %>
                            </select>
                        </div>
                        <div class="form-group">
                            <label><i class="fas fa-calendar"></i> Frequency</label>
                            <select name="frequency" required>
                                <option value="">Select Frequency</option>
                                <option value="Daily">🌅 Daily</option>
                                <option value="Weekdays">💼 Weekdays</option>
                                <option value="Weekends">🎉 Weekends</option>
                                <option value="Weekly">📅 Weekly</option>
                            </select>
                        </div>
                    </div>
                    <button type="submit" class="btn btn-primary">
                        <i class="fas fa-rocket"></i> Launch Schedule
                    </button>
                </form>
            </div>

            <!-- Schedules Table -->
            <div class="content-section">
                <h2 class="section-title">
                    <i class="fas fa-list-alt"></i> Active Schedules
                </h2>
                <div class="table-container">
                    <table class="table">
                        <thead>
                            <tr>
                                <th><i class="fas fa-hashtag"></i> ID</th>
                                <th><i class="fas fa-route"></i> Route</th>
                                <th><i class="fas fa-play"></i> Departure</th>
                                <th><i class="fas fa-stop"></i> Arrival</th>
                                <th><i class="fas fa-bus"></i> Bus</th>
                                <th><i class="fas fa-calendar"></i> Frequency</th>
                                <th><i class="fas fa-cogs"></i> Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (schedules != null && !schedules.isEmpty()) {
                            for (Schedule schedule : schedules) {
                                String depTime = "N/A";
                                String arrTime = "N/A";
                                if (schedule.getDepartureTime() != null) {
                                    try {
                                        depTime = schedule.getDepartureTime().toString().substring(0, 5);
                                    } catch (Exception e) {
                                        depTime = "Invalid Time";
                                    }
                                }
                                if (schedule.getArrivalTime() != null) {
                                    try {
                                        arrTime = schedule.getArrivalTime().toString().substring(0, 5);
                                    } catch (Exception e) {
                                        arrTime = "Invalid Time";
                                    }
                                }
                                String frequency = schedule.getFrequency() != null ? schedule.getFrequency().toLowerCase() : "daily";
                        %>
                        <tr>
                            <td><strong>#<%= schedule.getId() %></strong></td>
                            <td>🛣️ <%= schedule.getRoute() != null ? schedule.getRoute() : "N/A" %></td>
                            <td>🚀 <%= depTime %></td>
                            <td>🏁 <%= arrTime %></td>
                            <td>🚌 <%= schedule.getBusId() != null ? schedule.getBusId() : "N/A" %></td>
                            <td>
                                <span class="frequency-badge <%= frequency %>">
                                    <%= schedule.getFrequency() != null ? schedule.getFrequency() : "N/A" %>
                                </span>
                            </td>
                            <td>
                                <button class="btn-edit" onclick="editSchedule(<%= schedule.getId() %>, '<%= schedule.getRoute() != null ? schedule.getRoute().replace("'", "\\'") : "" %>', '<%= depTime %>', '<%= arrTime %>', '<%= schedule.getBusId() != null ? schedule.getBusId().replace("'", "\\'") : "" %>', '<%= schedule.getFrequency() != null ? schedule.getFrequency().replace("'", "\\'") : "" %>')">
                                    <i class="fas fa-edit"></i> Edit
                                </button>
                                <form style="display: inline;" action="${pageContext.request.contextPath}/schedule-management" method="post"
                                      onsubmit="return confirm('⚠️ Are you sure you want to delete this schedule?')">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="id" value="<%= schedule.getId() %>">
                                    <button type="submit" class="btn-delete">
                                        <i class="fas fa-trash"></i> Delete
                                    </button>
                                </form>
                            </td>
                        </tr>
                        <% }
                        } else { %>
                        <tr>
                            <td colspan="7" class="no-data">
                                <i class="fas fa-calendar-times"></i>
                                No schedules found. Create your first schedule above!
                            </td>
                        </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <!-- Edit Schedule Modal -->
    <div id="scheduleModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3 id="modalTitle">✨ Edit Schedule</h3>
                <span class="close">&times;</span>
            </div>
            <div class="modal-body">
                <form id="scheduleForm">
                    <input type="hidden" id="editScheduleId" name="editScheduleId">
                    <div class="form-grid">
                        <div class="form-group">
                            <label><i class="fas fa-route"></i> Route</label>
                            <select id="route" name="route" required>
                                <option value="">Select Route</option>
                                <option value="Colombo - Kandy">Colombo ↔ Kandy</option>
                                <option value="Colombo - Galle">Colombo ↔ Galle</option>
                                <option value="Colombo - Jaffna">Colombo ↔ Jaffna</option>
                                <option value="Colombo - Trincomalee">Colombo ↔ Trincomalee</option>
                                <option value="Colombo - Anuradhapura">Colombo ↔ Anuradhapura</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label><i class="fas fa-clock"></i> Departure Time</label>
                            <input type="time" id="departureTime" name="departureTime" required>
                        </div>
                        <div class="form-group">
                            <label><i class="fas fa-flag-checkered"></i> Arrival Time</label>
                            <input type="time" id="arrivalTime" name="arrivalTime" required>
                        </div>
                        <div class="form-group">
                            <label><i class="fas fa-bus"></i> Bus</label>
                            <select id="busId" name="busId" required>
                                <option value="">Select Bus</option>
                                <% if (buses != null) {
                                    for (Bus bus : buses) {
                                        if ("available".equals(bus.getStatus())) { %>
                                <option value="<%= bus.getBusId() %>">🚌 <%= bus.getBusId() %> - <%= bus.getModel() != null ? bus.getModel() : "Unknown Model" %></option>
                                <%      }
                                }
                                } %>
                            </select>
                        </div>
                        <div class="form-group">
                            <label><i class="fas fa-calendar"></i> Frequency</label>
                            <select id="frequency" name="frequency" required>
                                <option value="">Select Frequency</option>
                                <option value="Daily">🌅 Daily</option>
                                <option value="Weekdays">💼 Weekdays</option>
                                <option value="Weekends">🎉 Weekends</option>
                                <option value="Weekly">📅 Weekly</option>
                            </select>
                        </div>
                    </div>
                    <button type="submit" class="btn btn-success" id="saveBtn">
                        <i class="fas fa-save"></i> Update Schedule
                    </button>
                </form>
            </div>
        </div>
    </div>

    <script>
        let isEditMode = false;

        document.addEventListener('DOMContentLoaded', function() {
            const modal = document.getElementById('scheduleModal');
            const closeBtn = document.querySelector('.close');

            closeBtn.onclick = () => {
                modal.style.display = 'none';
                resetForm();
            };

            window.onclick = (event) => {
                if (event.target == modal) {
                    modal.style.display = 'none';
                    resetForm();
                }
            };

            document.getElementById('scheduleForm').addEventListener('submit', function(e) {
                e.preventDefault();
                
                const formData = new FormData(this);
                const params = new URLSearchParams();
                
                params.append('action', 'update');
                params.append('id', document.getElementById('editScheduleId').value);
                params.append('route', formData.get('route'));
                params.append('departureTime', formData.get('departureTime'));
                params.append('arrivalTime', formData.get('arrivalTime'));
                params.append('busId', formData.get('busId'));
                params.append('frequency', formData.get('frequency'));

                fetch('${pageContext.request.contextPath}/schedule-management', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded'
                    },
                    body: params.toString()
                })
                .then(() => {
                    alert('✅ Schedule updated successfully!');
                    modal.style.display = 'none';
                    resetForm();
                    location.reload();
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('❌ Failed to update schedule. Please try again.');
                });
            });
        });

        function resetForm() {
            document.getElementById('scheduleForm').reset();
            document.getElementById('editScheduleId').value = '';
            isEditMode = false;
        }

        function editSchedule(id, route, departureTime, arrivalTime, busId, frequency) {
            isEditMode = true;
            
            document.getElementById('editScheduleId').value = id;
            document.getElementById('route').value = route || '';
            document.getElementById('departureTime').value = departureTime || '';
            document.getElementById('arrivalTime').value = arrivalTime || '';
            document.getElementById('busId').value = busId || '';
            document.getElementById('frequency').value = frequency || '';

            document.getElementById('scheduleModal').style.display = 'block';
        }
    </script>
</body>
</html>