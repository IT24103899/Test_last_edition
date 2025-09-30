<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Schedule" %>
<%@ page import="model.Bus" %>
<%
    String userRole = (String) session.getAttribute("userRole");
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }

    List<Schedule> schedules = (List<Schedule>) request.getAttribute("schedules");
    List<Bus> buses = (List<Bus>) request.getAttribute("buses");
    String success = (String) request.getAttribute("success");
    String error = (String) request.getAttribute("error");

    // Debug log
    System.out.println("Schedules in JSP: " + (schedules != null ? schedules.size() : "null"));
    if (schedules != null) {
        for (Schedule s : schedules) {
            System.out.println("Schedule ID: " + s.getId() + ", Route: " + s.getRoute() + ", Dep: " + s.getDepartureTime());
        }
    }
    System.out.println("Buses in JSP: " + (buses != null ? buses.size() : "null"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Schedule Management</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
        }

        .dashboard {
            display: flex;
            min-height: 100vh;
        }

        .sidebar {
            width: 280px;
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            box-shadow: 0 25px 50px rgba(0,0,0,0.1);
            border-right: 1px solid rgba(255,255,255,0.3);
        }

        .sidebar h2 {
            padding: 30px 25px;
            color: #2c3e50;
            font-size: 1.5rem;
            font-weight: 700;
            border-bottom: 1px solid rgba(102, 126, 234, 0.1);
            background: linear-gradient(135deg, #667eea, #764ba2);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .sidebar ul {
            list-style: none;
            padding: 20px 0;
        }

        .sidebar li {
            margin: 5px 15px;
        }

        .sidebar a {
            display: flex;
            align-items: center;
            padding: 15px 20px;
            color: #2c3e50;
            text-decoration: none;
            border-radius: 12px;
            transition: all 0.3s ease;
            font-weight: 500;
        }

        .sidebar a:hover, .sidebar a.active {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            transform: translateX(5px);
            box-shadow: 0 8px 25px rgba(102, 126, 234, 0.3);
        }

        .sidebar i {
            margin-right: 12px;
            width: 20px;
            text-align: center;
        }

        .main-content {
            flex: 1;
            padding: 30px;
            overflow-y: auto;
        }

        .header {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            padding: 25px 30px;
            border-radius: 20px;
            box-shadow: 0 25px 50px rgba(0,0,0,0.1);
            border: 1px solid rgba(255,255,255,0.3);
            margin-bottom: 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .header h1 {
            color: #2c3e50;
            font-size: 2rem;
            font-weight: 700;
            background: linear-gradient(135deg, #667eea, #764ba2);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .user-info {
            display: flex;
            align-items: center;
            gap: 15px;
            color: #2c3e50;
            font-weight: 600;
        }

        .user-info i {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            padding: 10px;
            border-radius: 50%;
            font-size: 1.2rem;
        }

        .role-badge {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            padding: 8px 16px;
            border-radius: 25px;
            font-size: 0.85rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .logout-btn {
            background: linear-gradient(135deg, #f093fb, #f5576c);
            color: white;
            padding: 10px 20px;
            border-radius: 25px;
            text-decoration: none;
            font-weight: 600;
            transition: all 0.3s ease;
        }

        .logout-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(245, 87, 108, 0.3);
        }

        .container { padding: 2rem; }

        .form-section {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            padding: 2.5rem;
            margin: 2rem 0;
            border-radius: 24px;
            box-shadow: 0 25px 50px rgba(0,0,0,0.15);
            border: 1px solid rgba(255,255,255,0.3);
            position: relative;
            overflow: hidden;
            animation: slideUp 0.6s ease-out;
        }

        .form-section::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, #667eea, #764ba2, #f093fb, #f5576c);
            background-size: 300% 100%;
            animation: gradientShift 3s ease infinite;
        }

        @keyframes slideUp {
            from { opacity: 0; transform: translateY(30px); }
            to { opacity: 1; transform: translateY(0); }
        }

        @keyframes gradientShift {
            0%, 100% { background-position: 0% 50%; }
            50% { background-position: 100% 50%; }
        }

        .form-section h3 {
            color: #2c3e50;
            font-size: 1.75rem;
            margin-bottom: 2rem;
            display: flex;
            align-items: center;
            gap: 0.75rem;
            font-weight: 700;
            position: relative;
        }

        .form-section h3 i {
            background: linear-gradient(135deg, #667eea, #764ba2);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            font-size: 1.5rem;
        }

        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 2rem;
            margin: 2rem 0;
        }

        .form-group {
            position: relative;
            margin-bottom: 2rem;
        }

        .form-group label {
            display: block;
            margin-bottom: 1rem;
            font-weight: 600;
            color: #2c3e50;
            font-size: 1rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .form-group input, .form-group select {
            width: 100%;
            padding: 20px 24px;
            border: 2px solid rgba(102, 126, 234, 0.1);
            border-radius: 12px;
            font-size: 1.1rem;
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            background: rgba(255, 255, 255, 0.9);
            backdrop-filter: blur(10px);
            min-height: 60px;
        }

        .form-group input:focus, .form-group select:focus {
            outline: none;
            border-color: #667eea;
            box-shadow: 0 0 0 4px rgba(102, 126, 234, 0.15);
            transform: translateY(-2px);
            background: white;
        }

        .btn {
            padding: 14px 28px;
            border: none;
            border-radius: 12px;
            cursor: pointer;
            margin: 6px;
            font-weight: 600;
            font-size: 0.95rem;
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            display: inline-flex;
            align-items: center;
            gap: 0.75rem;
            position: relative;
            overflow: hidden;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .btn::before {
            content: '';
            position: absolute;
            top: 0;
            left: -100%;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255,255,255,0.3), transparent);
            transition: left 0.6s;
        }

        .btn:hover::before {
            left: 100%;
        }

        .btn:hover {
            transform: translateY(-3px) scale(1.02);
            box-shadow: 0 15px 35px rgba(0,0,0,0.2);
        }

        .btn:active {
            transform: translateY(-1px) scale(0.98);
        }

        .btn-primary {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            box-shadow: 0 8px 25px rgba(102, 126, 234, 0.3);
        }

        .btn-danger {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            color: white;
            box-shadow: 0 8px 25px rgba(245, 87, 108, 0.3);
        }

        .btn-secondary {
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
            color: white;
            box-shadow: 0 8px 25px rgba(79, 172, 254, 0.3);
        }

        .table-container {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            overflow: hidden;
            box-shadow: 0 25px 50px rgba(0,0,0,0.15);
            border: 1px solid rgba(255,255,255,0.3);
        }

        .table {
            width: 100%;
            border-collapse: collapse;
            background: transparent;
            color: #2c3e50;
        }

        .table th, .table td {
            padding: 20px 24px;
            text-align: left;
            border-bottom: 1px solid rgba(102, 126, 234, 0.1);
        }

        .table th {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            font-weight: 700;
            text-transform: uppercase;
            font-size: 0.85rem;
            letter-spacing: 1px;
            position: relative;
        }

        .table tbody tr {
            transition: all 0.4s cubic-bezier(0.4, 0, 0.2, 1);
            position: relative;
        }

        .table tbody tr:hover {
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.05), rgba(118, 75, 162, 0.05));
            transform: scale(1.01);
            box-shadow: 0 8px 25px rgba(0,0,0,0.1);
        }

        .table tbody tr:nth-child(even) {
            background: rgba(102, 126, 234, 0.02);
        }

        .alert {
            padding: 1.5rem 2rem;
            margin: 2rem 0;
            border-radius: 16px;
            border: none;
            font-weight: 600;
            position: relative;
            overflow: hidden;
            animation: slideUp 0.6s ease-out;
        }

        .alert::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 4px;
            height: 100%;
            background: currentColor;
        }

        .alert-success {
            background: linear-gradient(135deg, rgba(76, 175, 80, 0.1), rgba(139, 195, 74, 0.1));
            color: #2e7d32;
            border-left: 4px solid #4caf50;
        }

        .alert-error {
            background: linear-gradient(135deg, rgba(244, 67, 54, 0.1), rgba(233, 30, 99, 0.1));
            color: #c62828;
            border-left: 4px solid #f44336;
        }

        .frequency-badge {
            padding: 0.5rem 1rem;
            border-radius: 25px;
            font-size: 0.8rem;
            font-weight: 700;
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            box-shadow: 0 4px 15px rgba(102, 126, 234, 0.3);
        }

        .modal {
            display: none;
            position: fixed;
            z-index: 1000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0,0,0,0.5);
        }

        .modal-content {
            background-color: white;
            margin: 5% auto;
            padding: 0;
            border-radius: 10px;
            width: 90%;
            max-width: 600px;
        }

        .modal-header {
            padding: 20px;
            background: #f8f9fa;
            border-bottom: 1px solid #eee;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .close {
            font-size: 24px;
            font-weight: bold;
            cursor: pointer;
            color: #666;
        }

        .modal-body {
            padding: 20px;
        }

        .form-row {
            display: flex;
            gap: 15px;
            margin-bottom: 15px;
        }

        .form-group {
            flex: 1;
        }

        .form-group label {
            display: block;
            margin-bottom: 5px;
            font-weight: 600;
            color: #333;
        }

        .form-group input, .form-group select {
            width: calc(100% - 22px);
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 14px;
            box-sizing: border-box;
        }

        .btn-save {
            background: #28a745;
            color: white;
            padding: 12px 25px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-weight: 600;
        }

        .btn-save:hover {
            background: #218838;
        }
    </style>
</head>
<body>
<div class="dashboard">
    <div class="sidebar">
        <h2><i class="fas fa-bus"></i> Bus System</h2>
        <ul>
            <li><a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp"><i class="fas fa-home"></i> Dashboard</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/user-management.jsp"><i class="fas fa-users"></i> User Management</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/bus-info.jsp"><i class="fas fa-bus"></i> Bus Management</a></li>
            <li><a href="${pageContext.request.contextPath}/schedule-management" class="active"><i class="fas fa-calendar"></i> Schedule Management</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/booking.jsp"><i class="fas fa-ticket-alt"></i> Bookings</a></li>
        </ul>
    </div>

    <div class="main-content">
        <div class="header">
            <h1><i class="fas fa-calendar"></i> Schedule Management</h1>
            <div class="user-info">
                <i class="fas fa-user-shield"></i>
                <span>Welcome, <%= session.getAttribute("userFullName") %></span>
                <span class="role-badge">Admin</span>
                <a href="${pageContext.request.contextPath}/logout" class="logout-btn">
                    <i class="fas fa-sign-out-alt"></i> Logout
                </a>
            </div>
        </div>

        <div class="container">
            <!-- Messages -->
            <% if (success != null) { %>
            <div class="alert alert-success"><%= success %></div>
            <% } %>
            <% if (error != null) { %>
            <div class="alert alert-error"><%= error %></div>
            <% } %>

            <!-- Add Schedule Form -->
            <div class="form-section">
                <h3>Add New Schedule</h3>
                <form action="${pageContext.request.contextPath}/schedule-management" method="post">
                    <input type="hidden" name="action" value="add">
                    <div class="form-grid">
                        <div class="form-group">
                            <label>Route</label>
                            <select name="route" required>
                                <option value="">Select Route</option>
                                <option value="Colombo - Kandy">Colombo - Kandy</option>
                                <option value="Colombo - Galle">Colombo - Galle</option>
                                <option value="Colombo - Jaffna">Colombo - Jaffna</option>
                                <option value="Colombo - Trincomalee">Colombo - Trincomalee</option>
                                <option value="Colombo - Anuradhapura">Colombo - Anuradhapura</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label>Departure Time</label>
                            <input type="time" name="departureTime" required>
                        </div>
                        <div class="form-group">
                            <label>Arrival Time</label>
                            <input type="time" name="arrivalTime" required>
                        </div>
                        <div class="form-group">
                            <label>Bus</label>
                            <select name="busId" required>
                                <option value="">Select Bus</option>
                                <% if (buses != null) {
                                    for (Bus bus : buses) {
                                        if ("available".equals(bus.getStatus())) { %>
                                <option value="<%= bus.getBusId() %>"><%= bus.getBusId() %> - <%= bus.getModel() != null ? bus.getModel() : "Unknown Model" %></option>
                                <%      }
                                }
                                } else { %>
                                <option value="">No available buses</option>
                                <% } %>
                            </select>
                        </div>
                        <div class="form-group">
                            <label>Frequency</label>
                            <select name="frequency" required>
                                <option value="">Select Frequency</option>
                                <option value="Daily">Daily</option>
                                <option value="Weekdays">Weekdays</option>
                                <option value="Weekends">Weekends</option>
                                <option value="Weekly">Weekly</option>
                            </select>
                        </div>
                    </div>
                    <button type="submit" class="btn btn-primary">Add Schedule</button>
                </form>
            </div>

            <!-- Schedules Table -->
            <div class="form-section">
                <h3><i class="fas fa-calendar-alt"></i> Schedule Management Dashboard</h3>
                <div class="table-container">
                    <table class="table">
                        <thead>
                        <tr>
                            <th>ID</th>
                            <th>Route</th>
                            <th>Departure</th>
                            <th>Arrival</th>
                            <th>Bus ID</th>
                            <th>Frequency</th>
                            <th>Actions</th>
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
                        %>
                        <tr>
                            <td><%= schedule.getId() %></td>
                            <td><%= schedule.getRoute() != null ? schedule.getRoute() : "N/A" %></td>
                            <td><%= depTime %></td>
                            <td><%= arrTime %></td>
                            <td><%= schedule.getBusId() != null ? schedule.getBusId() : "N/A" %></td>
                            <td>
                                        <span class="frequency-badge">
                                            <span class="status-indicator"></span>
                                            <%= schedule.getFrequency() != null ? schedule.getFrequency() : "N/A" %>
                                        </span>
                            </td>
                            <td>
                                <button class="btn-edit" onclick="editSchedule(<%= schedule.getId() %>, '<%= schedule.getRoute() != null ? schedule.getRoute().replace("'", "\\'") : "" %>', '<%= depTime %>', '<%= arrTime %>', '<%= schedule.getBusId() != null ? schedule.getBusId().replace("'", "\\'") : "" %>', '<%= schedule.getFrequency() != null ? schedule.getFrequency().replace("'", "\\'") : "" %>')">
                                    <i class="fas fa-edit"></i> Edit
                                </button>
                                <form style="display: inline;" action="${pageContext.request.contextPath}/schedule-management" method="post"
                                      onsubmit="return confirm('Are you sure you want to delete this schedule?')">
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
                            <td colspan="7" style="text-align: center;">No schedules found</td>
                        </tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Add/Edit Schedule Modal -->
<div id="scheduleModal" class="modal">
    <div class="modal-content">
        <div class="modal-header">
            <h3 id="modalTitle">Add New Schedule</h3>
            <span class="close">&times;</span>
        </div>
        <div class="modal-body">
            <form id="scheduleForm">
                <input type="hidden" id="editScheduleId" name="editScheduleId">
                <div class="form-row">
                    <div class="form-group">
                        <label>Route</label>
                        <select id="route" name="route" required>
                            <option value="">Select Route</option>
                            <option value="Colombo - Kandy">Colombo - Kandy</option>
                            <option value="Colombo - Galle">Colombo - Galle</option>
                            <option value="Colombo - Jaffna">Colombo - Jaffna</option>
                            <option value="Colombo - Trincomalee">Colombo - Trincomalee</option>
                            <option value="Colombo - Anuradhapura">Colombo - Anuradhapura</option>
                        </select>
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Departure Time</label>
                        <input type="time" id="departureTime" name="departureTime" required>
                    </div>
                    <div class="form-group">
                        <label>Arrival Time</label>
                        <input type="time" id="arrivalTime" name="arrivalTime" required>
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Bus</label>
                        <select id="busId" name="busId" required>
                            <option value="">Select Bus</option>
                            <% if (buses != null) {
                                for (Bus bus : buses) {
                                    if ("available".equals(bus.getStatus())) { %>
                            <option value="<%= bus.getBusId() %>"><%= bus.getBusId() %> - <%= bus.getModel() != null ? bus.getModel() : "Unknown Model" %></option>
                            <%      }
                            }
                            } else { %>
                            <option value="">No available buses</option>
                            <% } %>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Frequency</label>
                        <select id="frequency" name="frequency" required>
                            <option value="">Select Frequency</option>
                            <option value="Daily">Daily</option>
                            <option value="Weekdays">Weekdays</option>
                            <option value="Weekends">Weekends</option>
                            <option value="Weekly">Weekly</option>
                        </select>
                    </div>
                </div>
                <button type="submit" class="btn-save" id="saveBtn">Save Schedule</button>
            </form>
        </div>
    </div>
</div>

<script>
    let isEditMode = false;

    document.addEventListener('DOMContentLoaded', function() {
        // Modal functionality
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

        // Form submission
        document.getElementById('scheduleForm').addEventListener('submit', function(e) {
            e.preventDefault();

            const formData = new FormData(this);
            const params = new URLSearchParams();

            if (isEditMode) {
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
                    .then(response => response.json())
                    .then(data => {
                        if (data.success) {
                            alert('Schedule updated successfully!');
                            modal.style.display = 'none';
                            resetForm();
                            location.reload();
                        } else {
                            alert('Error: ' + (data.error || data.message));
                        }
                    })
                    .catch(error => {
                        console.error('Error:', error);
                        alert('Failed to update schedule. Please try again.');
                    });
            } else {
                params.append('action', 'add');
                for (let [key, value] of formData.entries()) {
                    if (key !== 'editScheduleId') {
                        params.append(key, value);
                    }
                }

                fetch('${pageContext.request.contextPath}/schedule-management', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded'
                    },
                    body: params.toString()
                })
                    .then(response => response.json())
                    .then(data => {
                        if (data.success) {
                            alert('Schedule added successfully!');
                            modal.style.display = 'none';
                            resetForm();
                            location.reload();
                        } else {
                            alert('Error: ' + data.message);
                        }
                    })
                    .catch(error => {
                        console.error('Error:', error);
                        alert('Failed to add schedule. Please try again.');
                    });
            }
        });
    });

    function openAddModal() {
        isEditMode = false;
        document.getElementById('modalTitle').textContent = 'Add New Schedule';
        document.getElementById('saveBtn').textContent = 'Save Schedule';
        document.getElementById('scheduleModal').style.display = 'block';
        resetForm();
    }

    function resetForm() {
        document.getElementById('scheduleForm').reset();
        document.getElementById('editScheduleId').value = '';
        isEditMode = false;
    }

    function editSchedule(id, route, departureTime, arrivalTime, busId, frequency) {
        isEditMode = true;
        document.getElementById('modalTitle').textContent = 'Edit Schedule';
        document.getElementById('saveBtn').textContent = 'Update Schedule';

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