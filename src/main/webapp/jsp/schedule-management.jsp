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
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Schedule Management</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin-dashboard.css">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        * { box-sizing: border-box; }
        
        .container { 
            padding: 2rem;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
        }
        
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
        
        .modal-overlay {
            background: rgba(0, 0, 0, 0.7);
            backdrop-filter: blur(10px);
        }
        
        .modal-content {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            border-radius: 24px;
            box-shadow: 0 50px 100px rgba(0,0,0,0.3);
            border: 1px solid rgba(255,255,255,0.3);
            animation: modalSlideIn 0.4s cubic-bezier(0.4, 0, 0.2, 1);
        }
        
        @keyframes modalSlideIn {
            from { opacity: 0; transform: scale(0.9) translateY(-20px); }
            to { opacity: 1; transform: scale(1) translateY(0); }
        }
        
        .status-indicator {
            display: inline-block;
            width: 8px;
            height: 8px;
            border-radius: 50%;
            background: #4caf50;
            margin-right: 8px;
            animation: pulse 2s infinite;
        }
        
        @keyframes pulse {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.5; }
        }
    </style>
</head>
<body>
    <div class="dashboard">
        <div class="sidebar">
            <h2>Bus Booking System</h2>
            <ul>
                <li><a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp"><i class="fas fa-home"></i> Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/user-management.jsp"><i class="fas fa-users"></i> User Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/bus-info.jsp"><i class="fas fa-bus"></i> Bus Management</a></li>
                <li><a href="${pageContext.request.contextPath}/schedule-management" class="active"><i class="fas fa-calendar"></i> Schedule Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/booking.jsp"><i class="fas fa-chart-bar"></i> Bookings</a></li>
                <li><a href="${pageContext.request.contextPath}/logout"><i class="fas fa-sign-out-alt"></i> Logout</a></li>
            </ul>
        </div>
        
        <div class="main-content">
            <div class="header">
                <h1><i class="fas fa-calendar"></i> Schedule Management</h1>
                <div class="user-info">
                    <i class="fas fa-user"></i> <%= session.getAttribute("userFullName") %> 
                    <span class="role-badge admin">Admin</span>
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
                                                <option value="<%= bus.getBusId() %>"><%= bus.getBusId() %> - <%= bus.getModel() %></option>
                                    <%      }
                                        }
                                    } %>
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
                            <% if (schedules != null && schedules.size() > 0) {
                                for (Schedule schedule : schedules) { %>
                            <tr>
                                <td><%= schedule.getId() %></td>
                                <td><%= schedule.getRoute() != null ? schedule.getRoute() : "N/A" %></td>
                                <td><%= schedule.getDepartureTime() != null ? schedule.getDepartureTime().toString() : "N/A" %></td>
                                <td><%= schedule.getArrivalTime() != null ? schedule.getArrivalTime().toString() : "N/A" %></td>
                                <td><%= schedule.getBusId() != null ? schedule.getBusId() : "N/A" %></td>
                                <td>
                                    <span class="frequency-badge">
                                        <span class="status-indicator"></span>
                                        <%= schedule.getFrequency() != null ? schedule.getFrequency() : "N/A" %>
                                    </span>
                                </td>
                                <td>
                                    <button class="btn btn-secondary" onclick="editSchedule(<%= schedule.getId() %>, '<%= schedule.getRoute() %>', '<%= schedule.getDepartureTime() != null ? schedule.getDepartureTime().toString().substring(0,5) : "" %>', '<%= schedule.getArrivalTime() != null ? schedule.getArrivalTime().toString().substring(0,5) : "" %>', '<%= schedule.getBusId() %>', '<%= schedule.getFrequency() %>')">
                                        <i class="fas fa-edit"></i> Edit
                                    </button>
                                    <form style="display: inline;" action="${pageContext.request.contextPath}/schedule-management" method="post" 
                                          onsubmit="return confirm('Are you sure you want to delete this schedule?')">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="id" value="<%= schedule.getId() %>">
                                        <button type="submit" class="btn btn-danger">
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

    <!-- Edit Schedule Modal -->
    <div id="editModal" class="modal-overlay" style="display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; z-index: 1000;">
        <div class="modal-content" style="margin: 2% auto; padding: 3rem; width: 95%; max-width: 800px; min-height: 70vh;">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 2rem;">
                <h3 style="color: #2c3e50; margin: 0; font-size: 1.75rem; font-weight: 700;">
                    <i class="fas fa-edit" style="background: linear-gradient(135deg, #667eea, #764ba2); -webkit-background-clip: text; -webkit-text-fill-color: transparent;"></i> 
                    Edit Schedule
                </h3>
                <span onclick="closeModal()" style="font-size: 2rem; cursor: pointer; color: #7f8c8d; transition: all 0.3s ease; padding: 8px;" onmouseover="this.style.color='#e74c3c'; this.style.transform='scale(1.1)'" onmouseout="this.style.color='#7f8c8d'; this.style.transform='scale(1)'">&times;</span>
            </div>
            <form action="${pageContext.request.contextPath}/schedule-management" method="post">
                <input type="hidden" name="action" value="update">
                <input type="hidden" id="editId" name="id">
                <div class="form-grid">
                    <div class="form-group">
                        <label>Route</label>
                        <select id="editRoute" name="route" required>
                            <option value="Colombo - Kandy">Colombo - Kandy</option>
                            <option value="Colombo - Galle">Colombo - Galle</option>
                            <option value="Colombo - Jaffna">Colombo - Jaffna</option>
                            <option value="Colombo - Trincomalee">Colombo - Trincomalee</option>
                            <option value="Colombo - Anuradhapura">Colombo - Anuradhapura</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Departure Time</label>
                        <input type="time" id="editDepartureTime" name="departureTime" required>
                    </div>
                    <div class="form-group">
                        <label>Arrival Time</label>
                        <input type="time" id="editArrivalTime" name="arrivalTime" required>
                    </div>
                    <div class="form-group">
                        <label>Bus</label>
                        <select id="editBusId" name="busId" required>
                            <% if (buses != null) {
                                for (Bus bus : buses) {
                                    if ("available".equals(bus.getStatus())) { %>
                                        <option value="<%= bus.getBusId() %>"><%= bus.getBusId() %> - <%= bus.getModel() %></option>
                            <%      }
                                }
                            } %>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Frequency</label>
                        <select id="editFrequency" name="frequency" required>
                            <option value="Daily">Daily</option>
                            <option value="Weekdays">Weekdays</option>
                            <option value="Weekends">Weekends</option>
                            <option value="Weekly">Weekly</option>
                        </select>
                    </div>
                </div>
                <div style="margin-top: 1.5rem;">
                    <button type="submit" class="btn btn-primary">
                        <i class="fas fa-save"></i> Update Schedule
                    </button>
                    <button type="button" class="btn btn-secondary" onclick="closeModal()">
                        <i class="fas fa-times"></i> Cancel
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function editSchedule(id, route, departureTime, arrivalTime, busId, frequency) {
            document.getElementById('editId').value = id;
            document.getElementById('editRoute').value = route;
            document.getElementById('editDepartureTime').value = departureTime;
            document.getElementById('editArrivalTime').value = arrivalTime;
            document.getElementById('editBusId').value = busId;
            document.getElementById('editFrequency').value = frequency;
            document.getElementById('editModal').style.display = 'block';
        }

        function closeModal() {
            document.getElementById('editModal').style.display = 'none';
        }

        // Close modal when clicking outside
        window.onclick = function(event) {
            const modal = document.getElementById('editModal');
            if (event.target == modal) {
                modal.style.display = 'none';
            }
        }
    </script>
</body>
</html>