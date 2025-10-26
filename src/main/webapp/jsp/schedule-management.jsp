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
        
        // Debug bus information
        if (buses != null) {
            for (Bus bus : buses) {
                System.out.println("Bus Debug Info:");
                System.out.println("  ID: " + bus.getId());
                System.out.println("  Bus ID: " + bus.getBusId());
                System.out.println("  Bus Name: " + bus.getBusName());
                System.out.println("  Model: " + bus.getModel());
                System.out.println("  Capacity: " + bus.getCapacity());
                System.out.println("  Type: " + bus.getBusType());
                System.out.println("  Status: " + bus.getStatus());
                System.out.println("----------------------------------------");
            }
        }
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
            font-family: 'Poppins', sans-serif;
            background: linear-gradient(rgba(0,0,0,0.6), rgba(0,0,0,0.8)), 
                        url('https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?ixlib=rb-4.0.3&auto=format&fit=crop&w=2070&q=80') center/cover fixed;
            min-height: 100vh;
            color: var(--gray-800);
            position: relative;
            animation: gradientShift 15s ease infinite;
        }
        
        @keyframes gradientShift {
            0% {
                background-color: rgba(0,0,0,0.6);
            }
            50% {
                background-color: rgba(30, 64, 175, 0.4);
            }
            100% {
                background-color: rgba(0,0,0,0.6);
            }
        }
        
        body::before {
            content: '';
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(135deg, 
                rgba(30, 64, 175, 0.15) 0%, 
                rgba(5, 150, 105, 0.15) 50%,
                rgba(217, 119, 6, 0.15) 100%);
            pointer-events: none;
            z-index: 1;
            backdrop-filter: blur(1px);
        }
        
        /* Navbar Styles */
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
        
        .btn {
            padding: 0.5rem 1rem;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-weight: 500;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.2s;
            font-size: 0.875rem;
        }
        
        .btn-sm {
            padding: 0.375rem 0.75rem;
            font-size: 0.75rem;
        }
        
        .btn-danger {
            background: var(--danger);
            color: white;
        }
        
        .btn-danger:hover {
            background: #dc2626;
        }
        
        .admin-content {
            position: relative;
            z-index: 2;
            padding: 2rem;
            max-width: 1400px;
            margin: 0 auto;
        }
        
        .page-header {
            margin-bottom: 2rem;
        }
        
        .page-header h1 {
            font-size: 2rem;
            font-weight: 700;
            color: var(--white);
            margin-bottom: 0.5rem;
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }
        
        .page-header p {
            color: rgba(255, 255, 255, 0.8);
            font-size: 1.1rem;
        }
        
        .alert {
            padding: 1rem 1.5rem;
            border-radius: 8px;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 0.75rem;
            font-weight: 500;
        }
        
        .alert-success {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
            border: 1px solid rgba(5, 150, 105, 0.2);
        }
        
        .alert-error {
            background: rgba(220, 38, 38, 0.1);
            color: var(--danger);
            border: 1px solid rgba(220, 38, 38, 0.2);
        }
        
        .content-card {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-radius: 15px;
            padding: 2rem;
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15),
                        0 0 0 1px rgba(255, 255, 255, 0.2);
            border: none;
            margin-bottom: 2rem;
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }
        
        .content-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 12px 30px rgba(0, 0, 0, 0.2),
                        0 0 0 1px rgba(255, 255, 255, 0.3);
        }
        
        .card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
            padding-bottom: 1rem;
            border-bottom: 1px solid var(--gray-200);
        }
        
        .card-header h2 {
            font-size: 1.25rem;
            font-weight: 600;
            color: var(--gray-900);
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }
        
        .form-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }
        
        .form-group {
            display: flex;
            flex-direction: column;
        }
        
        .form-group label {
            font-weight: 600;
            color: var(--gray-800);
            margin-bottom: 0.5rem;
            font-size: 0.875rem;
        }
        
        .form-group input,
        .form-group select {
            padding: 0.75rem 1rem;
            border: 2px solid var(--gray-300);
            border-radius: 8px;
            background: var(--white);
            color: var(--gray-800);
            font-size: 1rem;
            transition: all 0.3s ease;
        }
        
        .form-group input:focus,
        .form-group select:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(30, 64, 175, 0.1);
        }
        
        .btn {
            padding: 0.75rem 1.5rem;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.2s;
            font-size: 0.875rem;
        }
        
        .btn-primary {
            background: var(--primary);
            color: white;
        }
        
        .btn-primary:hover {
            background: var(--primary-dark);
            transform: translateY(-1px);
        }
        
        .btn-sm {
            padding: 0.5rem 1rem;
            font-size: 0.75rem;
        }
        
        .btn-secondary {
            background: var(--gray-600);
            color: white;
        }
        
        .btn-secondary:hover {
            background: var(--gray-700);
        }
        
        .btn-danger {
            background: var(--danger);
            color: white;
        }
        
        .btn-danger:hover {
            background: #dc2626;
        }
        
        .btn-success {
            background: var(--success);
            color: white;
        }
        
        .btn-success:hover {
            background: #047857;
        }
        
        .table-container {
            overflow-x: auto;
            border-radius: 8px;
            border: 1px solid var(--gray-200);
        }
        
        .data-table {
            width: 100%;
            border-collapse: collapse;
            background: var(--white);
        }
        
        .data-table th {
            background: var(--gray-50);
            color: var(--gray-800);
            font-weight: 600;
            padding: 1rem;
            text-align: left;
            border-bottom: 2px solid var(--gray-200);
            font-size: 0.875rem;
        }
        
        .data-table td {
            padding: 1rem;
            border-bottom: 1px solid var(--gray-200);
            color: var(--gray-700);
        }
        
        .data-table tr:hover {
            background: var(--gray-50);
        }
        
        .text-center {
            text-align: center;
            color: var(--gray-500);
            font-style: italic;
        }
        
        .status-badge {
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: capitalize;
        }
        
        .status-daily {
            background: rgba(30, 64, 175, 0.1);
            color: var(--primary);
        }
        
        .status-weekdays {
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        
        .status-weekends {
            background: rgba(217, 119, 6, 0.1);
            color: var(--warning);
        }
        
        .status-weekly {
            background: rgba(100, 116, 139, 0.1);
            color: var(--secondary);
        }
        
        /* Modal Styles */
        .modal {
            display: none;
            position: fixed;
            z-index: 1000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.5);
            backdrop-filter: blur(5px);
        }
        
        .modal-content {
            background: var(--white);
            margin: 5% auto;
            padding: 0;
            border-radius: 15px;
            width: 90%;
            max-width: 600px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
            animation: modalSlideIn 0.3s ease-out;
        }
        
        @keyframes modalSlideIn {
            from {
                opacity: 0;
                transform: translateY(-50px) scale(0.9);
            }
            to {
                opacity: 1;
                transform: translateY(0) scale(1);
            }
        }
        
        .modal-header {
            padding: 1.5rem 2rem;
            border-bottom: 1px solid var(--gray-200);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .modal-header h3 {
            font-size: 1.25rem;
            font-weight: 600;
            color: var(--gray-900);
        }
        
        .close {
            background: none;
            border: none;
            font-size: 1.5rem;
            cursor: pointer;
            color: var(--gray-500);
            padding: 0.5rem;
            border-radius: 50%;
            transition: all 0.2s;
        }
        
        .close:hover {
            background: var(--gray-100);
            color: var(--gray-800);
        }
        
        .modal-body {
            padding: 2rem;
        }
        
        /* Responsive Design */
        @media (max-width: 768px) {
            .admin-content {
                padding: 1rem;
            }
            
            .form-grid {
                grid-template-columns: 1fr;
            }
            
            .modal-content {
                width: 95%;
                margin: 2% auto;
            }
        }
    </style>

</head>
<body>
    <%@ include file="includes/admin-navbar.jsp" %>
    
    <div class="admin-content">
        <div class="page-header">
            <h1><i class="fas fa-calendar-alt"></i> Schedule Management</h1>
            <p>Manage bus schedules and route planning</p>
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

        <div class="content-card">
            <div class="card-header">
                <h2><i class="fas fa-plus-circle"></i> Create New Schedule</h2>
            </div>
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
                                    if (bus.getStatus() != null && bus.getStatus().equalsIgnoreCase("Available")) { %>
                            <option value="<%= bus.getBusId() %>">
                                <%= bus.getBusId() %> - <%= bus.getBusName() != null ? bus.getBusName() : "Unnamed" %>
                                (<%= bus.getModel() != null ? bus.getModel() : "Unknown Model" %>, 
                                <%= bus.getCapacity() %> seats<%= bus.getBusType() != null ? ", " + bus.getBusType() : "" %>)
                            </option>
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
                <button type="submit" class="btn btn-primary">
                    <i class="fas fa-plus"></i> Create Schedule
                </button>
            </form>
        </div>

        <div class="content-card">
            <div class="card-header">
                <h2><i class="fas fa-list-alt"></i> Active Schedules</h2>
            </div>
            <div class="table-container">
                <table class="data-table">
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
                        <td>#<%= schedule.getId() %></td>
                        <td><%= schedule.getRoute() != null ? schedule.getRoute() : "N/A" %></td>
                        <td><%= depTime %></td>
                        <td><%= arrTime %></td>
                        <td><%= schedule.getBusId() != null ? schedule.getBusId() : "N/A" %></td>
                        <td>
                            <span class="status-badge status-<%= frequency %>">
                                <%= schedule.getFrequency() != null ? schedule.getFrequency() : "N/A" %>
                            </span>
                        </td>
                        <td>
                            <button class="btn btn-sm btn-secondary" 
                                data-id="<%= schedule.getId() %>"
                                data-route="<%= schedule.getRoute() != null ? schedule.getRoute() : "" %>"
                                data-departure="<%= depTime %>"
                                data-arrival="<%= arrTime %>"
                                data-bus="<%= schedule.getBusId() != null ? schedule.getBusId() : "" %>"
                                data-frequency="<%= schedule.getFrequency() != null ? schedule.getFrequency() : "" %>"
                                onclick="editScheduleFromButton(this)">
                                <i class="fas fa-edit"></i> Edit
                            </button>
                            <form style="display: inline;" action="${pageContext.request.contextPath}/schedule-management" method="post"
                                  onsubmit="return confirm('Are you sure you want to delete this schedule?')">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="id" value="<%= schedule.getId() %>">
                                <button type="submit" class="btn btn-sm btn-danger">
                                    <i class="fas fa-trash"></i> Delete
                                </button>
                            </form>
                        </td>
                    </tr>
                    <% }
                    } else { %>
                    <tr>
                        <td colspan="7" class="text-center">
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
                                        if (bus.getStatus() != null && bus.getStatus().equalsIgnoreCase("Available")) { %>
                                <option value="<%= bus.getBusId() %>">
                                    🚌 <%= bus.getBusId() %> - <%= bus.getBusName() != null ? bus.getBusName() : "Unnamed" %>
                                    (<%= bus.getModel() != null ? bus.getModel() : "Unknown Model" %>, 
                                    <%= bus.getCapacity() %> seats<%= bus.getBusType() != null ? ", " + bus.getBusType() : "" %>)
                                </option>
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

        function editScheduleFromButton(button) {
            const id = button.getAttribute('data-id');
            const route = button.getAttribute('data-route');
            const departure = button.getAttribute('data-departure');
            const arrival = button.getAttribute('data-arrival');
            const bus = button.getAttribute('data-bus');
            const frequency = button.getAttribute('data-frequency');
            
            editSchedule(id, route, departure, arrival, bus, frequency);
        }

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
    <%@ include file="includes/footer.jsp" %>

</body>
</html>