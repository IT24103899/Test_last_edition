<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String userRole = (String) session.getAttribute("userRole");
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Bus Fleet Management</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link href="../css/bus-info.css" rel="stylesheet">
</head>
<body>
    <div class="dashboard">
        <div class="sidebar">
            <h2><i class="fas fa-bus"></i> Bus System</h2>
            <ul>
                <li><a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp"><i class="fas fa-home"></i> Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/user-management.jsp"><i class="fas fa-users"></i> User Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/bus-info.jsp" class="active"><i class="fas fa-bus"></i> Bus Management</a></li>
                <li><a href="${pageContext.request.contextPath}/schedule-management"><i class="fas fa-calendar"></i> Schedule Management</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/booking.jsp"><i class="fas fa-ticket-alt"></i> Bookings</a></li>
            </ul>
        </div>
        
        <div class="main-content">
            <div class="header">
                <h1><i class="fas fa-bus-alt"></i> Bus Fleet Management</h1>
                <div class="user-info">
                    <i class="fas fa-user-shield"></i>
                    <span>Welcome, <%= session.getAttribute("userFullName") %></span>
                    <span class="role-badge">Admin</span>
                    <a href="${pageContext.request.contextPath}/logout" class="logout-btn">
                        <i class="fas fa-sign-out-alt"></i> Logout
                    </a>
                </div>
            </div>
            
            <div class="add-bus-section">
                <h2><i class="fas fa-plus-circle"></i> Fleet Management Center</h2>
                <p>Manage your bus fleet efficiently with our comprehensive management system</p>
                <button class="add-bus-btn" id="addBusBtn">
                    <i class="fas fa-plus"></i>
                    Add New Bus
                </button>
            </div>
            
            <div class="filter-section">
                <div class="filter-buttons">
                    <button class="filter-btn active" data-status="all">
                        <i class="fas fa-list"></i> All Buses (<span id="count-all">0</span>)
                    </button>
                    <button class="filter-btn" data-status="available">
                        <i class="fas fa-check-circle"></i> Available (<span id="count-available">0</span>)
                    </button>
                    <button class="filter-btn" data-status="maintenance">
                        <i class="fas fa-wrench"></i> Maintenance (<span id="count-maintenance">0</span>)
                    </button>
                    <button class="filter-btn" data-status="inactive">
                        <i class="fas fa-times-circle"></i> Inactive (<span id="count-inactive">0</span>)
                    </button>
                </div>
            </div>
            
            <div class="bus-grid" id="busGrid">
                <div class="loading">
                    <i class="fas fa-spinner fa-spin"></i>
                    <p>Loading bus fleet...</p>
                </div>
            </div>
        </div>
    </div>

    <script>
        let allBuses = [];
        let currentFilter = 'all';
        
        document.addEventListener('DOMContentLoaded', function() {
            loadBuses();
        });
        
        function loadBuses() {
            fetch('${pageContext.request.contextPath}/bus-data')
                .then(response => response.json())
                .then(data => {
                    if (data.error) {
                        console.error('Error loading buses:', data.error);
                        allBuses = [];
                    } else {
                        allBuses = data.buses || [];
                        if (data.counts) {
                            document.getElementById('count-all').textContent = data.counts.total || 0;
                            document.getElementById('count-available').textContent = data.counts.available || 0;
                            document.getElementById('count-maintenance').textContent = data.counts.maintenance || 0;
                            document.getElementById('count-inactive').textContent = data.counts.inactive || 0;
                        }
                    }
                    filterBuses();
                })
                .catch(error => {
                    console.error('Failed to load buses:', error);
                    allBuses = [];
                    filterBuses();
                });
        }
        
        function filterBuses() {
            let filteredBuses = currentFilter === 'all' ? allBuses : allBuses.filter(bus => bus.status === currentFilter);
            displayBuses(filteredBuses);
        }
        
        function displayBuses(buses) {
            const busGrid = document.getElementById('busGrid');
            
            if (!buses || buses.length === 0) {
                busGrid.innerHTML = '<div class="loading"><i class="fas fa-bus"></i><p>No buses found. Add your first bus!</p></div>';
                return;
            }
            
            busGrid.innerHTML = buses.map(bus => {
                const busNumber = (bus.busNumber && bus.busNumber !== 'null' && bus.busNumber !== '') ? bus.busNumber : 
                                 (bus.busId && bus.busId !== 'null' && bus.busId !== '') ? bus.busId : 'BUS-' + bus.id;
                
                const model = (bus.model && bus.model !== 'null' && bus.model !== '') ? bus.model : 'Standard Bus';
                const capacity = (bus.capacity && bus.capacity > 0 && bus.capacity !== 'null') ? bus.capacity : 40;
                const status = (bus.status && bus.status !== 'null' && bus.status !== '') ? bus.status : 'available';
                const route = (bus.route && bus.route !== 'null' && bus.route.trim() !== '') ? bus.route : 'Route not assigned';
                
                return `
                    <div class="bus-card ${status}">
                        <div class="bus-header">
                            <div class="bus-number">${busNumber}</div>
                            <span class="bus-status status-${status}">${status.charAt(0).toUpperCase() + status.slice(1)}</span>
                        </div>
                        <div class="bus-details">
                            <div class="bus-detail">
                                <i class="fas fa-bus"></i>
                                <strong>${model}</strong>
                            </div>
                            <div class="bus-detail">
                                <i class="fas fa-users"></i>
                                ${capacity} seats
                            </div>
                            <div class="bus-detail">
                                <i class="fas fa-route"></i>
                                ${route}
                            </div>
                            <div class="bus-detail">
                                <i class="fas fa-id-card"></i>
                                ID: ${bus.id || 'N/A'}
                            </div>
                        </div>
                        <div class="bus-actions">
                            <button class="btn-edit" onclick="editBus(${bus.id})">
                                <i class="fas fa-edit"></i> Edit
                            </button>
                            <button class="btn-delete" onclick="deleteBus(${bus.id})">
                                <i class="fas fa-trash"></i> Delete
                            </button>
                        </div>
                    </div>
                `;
            }).join('');
        }
    </script>
</body>
</html>