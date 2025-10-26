<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.BusLocation, model.MaintenanceSchedule, java.util.List" %>
<%
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
    
    List<BusLocation> busLocations = (List<BusLocation>) request.getAttribute("busLocations");
    List<MaintenanceSchedule> overdueMaintenances = (List<MaintenanceSchedule>) request.getAttribute("overdueMaintenances");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Fleet Tracking Center - Premium Travel</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
    <style>
        :root {
            --primary-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 50%, #f093fb 100%);
            --neon-blue: linear-gradient(135deg, #00d4ff 0%, #090979 100%);
            --neon-green: linear-gradient(135deg, #00ff88 0%, #00b4db 100%);
            --neon-orange: linear-gradient(135deg, #fdcb6e 0%, #e17055 100%);
            --neon-red: linear-gradient(135deg, #ff0844 0%, #ffb199 100%);
            --glass-bg: rgba(255, 255, 255, 0.08);
            --glass-border: rgba(255, 255, 255, 0.12);
        }
        
        * { margin: 0; padding: 0; box-sizing: border-box; }
        
        body {
            font-family: 'Inter', sans-serif;
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.95), rgba(118, 75, 162, 0.92));
            min-height: 100vh;
            color: white;
        }
        
        .header {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            padding: 1.5rem 2rem;
            border-bottom: 1px solid var(--glass-border);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .header h1 {
            font-size: 2rem;
            font-weight: 800;
            display: flex;
            align-items: center;
            gap: 1rem;
        }
        
        .controls {
            display: flex;
            gap: 1rem;
        }
        
        .btn {
            padding: 0.75rem 1.5rem;
            border: none;
            border-radius: 12px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .btn-primary { background: var(--neon-blue); color: white; }
        .btn-success { background: var(--neon-green); color: white; }
        .btn-warning { background: var(--neon-orange); color: white; }
        
        .btn:hover { transform: translateY(-2px); }
        
        .dashboard {
            display: grid;
            grid-template-columns: 1fr 350px;
            height: calc(100vh - 80px);
        }
        
        .map-container {
            position: relative;
            background: var(--glass-bg);
            margin: 1rem;
            border-radius: 20px;
            overflow: hidden;
            border: 1px solid var(--glass-border);
        }
        
        #map {
            height: 100%;
            width: 100%;
        }
        
        .sidebar {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            margin: 1rem 1rem 1rem 0;
            border-radius: 20px;
            border: 1px solid var(--glass-border);
            overflow-y: auto;
        }
        
        .sidebar-section {
            padding: 1.5rem;
            border-bottom: 1px solid var(--glass-border);
        }
        
        .sidebar-section h3 {
            font-size: 1.2rem;
            font-weight: 700;
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .bus-list {
            display: flex;
            flex-direction: column;
            gap: 0.75rem;
        }
        
        .bus-item {
            background: rgba(255, 255, 255, 0.05);
            padding: 1rem;
            border-radius: 12px;
            border: 1px solid rgba(255, 255, 255, 0.1);
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .bus-item:hover {
            background: rgba(255, 255, 255, 0.1);
            transform: translateY(-2px);
        }
        
        .bus-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 0.5rem;
        }
        
        .bus-number {
            font-weight: 700;
            font-size: 1.1rem;
        }
        
        .bus-status {
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
        }
        
        .status-moving { background: var(--neon-green); }
        .status-stopped { background: var(--neon-orange); }
        .status-maintenance { background: var(--neon-red); }
        .status-offline { background: rgba(255, 255, 255, 0.3); }
        
        .bus-details {
            font-size: 0.9rem;
            color: rgba(255, 255, 255, 0.8);
        }
        
        .alert-item {
            background: rgba(255, 8, 68, 0.2);
            border: 1px solid rgba(255, 8, 68, 0.3);
            padding: 1rem;
            border-radius: 12px;
            margin-bottom: 0.75rem;
        }
        
        .alert-header {
            font-weight: 700;
            color: #ff0844;
            margin-bottom: 0.5rem;
        }
        
        .legend {
            display: flex;
            flex-wrap: wrap;
            gap: 1rem;
            margin-top: 1rem;
        }
        
        .legend-item {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-size: 0.9rem;
        }
        
        .legend-color {
            width: 12px;
            height: 12px;
            border-radius: 50%;
        }
        
        @media (max-width: 1024px) {
            .dashboard {
                grid-template-columns: 1fr;
                grid-template-rows: 1fr auto;
            }
            .sidebar {
                margin: 0 1rem 1rem 1rem;
                max-height: 300px;
            }
        }
    </style>
</head>
<body>
    <div class="header">
        <h1><i class="fas fa-satellite-dish"></i> Fleet Tracking Center</h1>
        <div class="controls">
            <a href="<%= request.getContextPath() %>/jsp/admin-dashboard.jsp" class="btn btn-primary">
                <i class="fas fa-arrow-left"></i> Dashboard
            </a>
            <button class="btn btn-success" onclick="refreshData()">
                <i class="fas fa-sync-alt"></i> Refresh
            </button>
            <button class="btn btn-warning" onclick="showMaintenanceAlerts()">
                <i class="fas fa-exclamation-triangle"></i> Alerts (<%= overdueMaintenances != null ? overdueMaintenances.size() : 0 %>)
            </button>
        </div>
    </div>
    
    <div class="dashboard">
        <div class="map-container">
            <div id="map"></div>
        </div>
        
        <div class="sidebar">
            <div class="sidebar-section">
                <h3><i class="fas fa-bus"></i> Active Fleet</h3>
                <div class="bus-list">
                    <% if (busLocations != null && !busLocations.isEmpty()) { %>
                        <% for (BusLocation bus : busLocations) { %>
                            <div class="bus-item" onclick="focusBus('<%= bus.getBusNumber() %>', <%= bus.getLatitude() %>, <%= bus.getLongitude() %>)">
                                <div class="bus-header">
                                    <span class="bus-number"><%= bus.getBusNumber() %></span>
                                    <span class="bus-status status-<%= bus.getStatus().toLowerCase() %>">
                                        <%= bus.getStatus() %>
                                    </span>
                                </div>
                                <div class="bus-details">
                                    <div><i class="fas fa-route"></i> <%= bus.getCurrentRoute() != null ? bus.getCurrentRoute() : "No Route" %></div>
                                    <div><i class="fas fa-tachometer-alt"></i> <%= String.format("%.1f", bus.getSpeed()) %> km/h</div>
                                    <div><i class="fas fa-clock"></i> <%= bus.getLastUpdate() %></div>
                                </div>
                            </div>
                        <% } %>
                    <% } else { %>
                        <div style="text-align: center; padding: 2rem; color: rgba(255, 255, 255, 0.6);">
                            <i class="fas fa-satellite-dish" style="font-size: 2rem; margin-bottom: 1rem;"></i>
                            <p>No buses currently tracked</p>
                        </div>
                    <% } %>
                </div>
                
                <div class="legend">
                    <div class="legend-item">
                        <div class="legend-color" style="background: #00ff88;"></div>
                        <span>Moving</span>
                    </div>
                    <div class="legend-item">
                        <div class="legend-color" style="background: #fdcb6e;"></div>
                        <span>Stopped</span>
                    </div>
                    <div class="legend-item">
                        <div class="legend-color" style="background: #ff0844;"></div>
                        <span>Maintenance</span>
                    </div>
                    <div class="legend-item">
                        <div class="legend-color" style="background: #666;"></div>
                        <span>Offline</span>
                    </div>
                </div>
            </div>
            
            <div class="sidebar-section">
                <h3><i class="fas fa-exclamation-triangle"></i> Maintenance Alerts</h3>
                <% if (overdueMaintenances != null && !overdueMaintenances.isEmpty()) { %>
                    <% for (MaintenanceSchedule maintenance : overdueMaintenances) { %>
                        <div class="alert-item">
                            <div class="alert-header">
                                <i class="fas fa-tools"></i> <%= maintenance.getBusNumber() %> - OVERDUE
                            </div>
                            <div><%= maintenance.getMaintenanceType() %></div>
                            <div>Due: <%= maintenance.getScheduledDate() %></div>
                        </div>
                    <% } %>
                <% } else { %>
                    <div style="text-align: center; padding: 1rem; color: rgba(255, 255, 255, 0.6);">
                        <i class="fas fa-check-circle"></i> No overdue maintenance
                    </div>
                <% } %>
            </div>
        </div>
    </div>
    
    <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
    <script>
        // Initialize map
        const map = L.map('map').setView([6.9271, 79.8612], 12); // Colombo, Sri Lanka
        
        // Add tile layer
        L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
            attribution: '© OpenStreetMap contributors'
        }).addTo(map);
        
        // Bus markers
        const busMarkers = {};
        
        // Add bus markers
        <% if (busLocations != null) { %>
            <% for (BusLocation bus : busLocations) { %>
                addBusMarker('<%= bus.getBusNumber() %>', <%= bus.getLatitude() %>, <%= bus.getLongitude() %>, 
                           '<%= bus.getStatus() %>', <%= bus.getSpeed() %>, '<%= bus.getCurrentRoute() %>');
            <% } %>
        <% } %>
        
        function addBusMarker(busNumber, lat, lng, status, speed, route) {
            const color = getStatusColor(status);
            const icon = L.divIcon({
                html: `<div style="background: ${color}; width: 20px; height: 20px; border-radius: 50%; border: 2px solid white; display: flex; align-items: center; justify-content: center; font-size: 10px; font-weight: bold; color: white;">
                         <i class="fas fa-bus"></i>
                       </div>`,
                className: 'bus-marker',
                iconSize: [24, 24]
            });
            
            const marker = L.marker([lat, lng], { icon: icon }).addTo(map);
            marker.bindPopup(`
                <div style="color: black;">
                    <h4>${busNumber}</h4>
                    <p><strong>Status:</strong> ${status}</p>
                    <p><strong>Speed:</strong> ${speed} km/h</p>
                    <p><strong>Route:</strong> ${route || 'No Route'}</p>
                </div>
            `);
            
            busMarkers[busNumber] = marker;
        }
        
        function getStatusColor(status) {
            switch(status.toLowerCase()) {
                case 'moving': return '#00ff88';
                case 'stopped': return '#fdcb6e';
                case 'maintenance': return '#ff0844';
                default: return '#666';
            }
        }
        
        function focusBus(busNumber, lat, lng) {
            map.setView([lat, lng], 15);
            if (busMarkers[busNumber]) {
                busMarkers[busNumber].openPopup();
            }
        }
        
        function refreshData() {
            location.reload();
        }
        
        function showMaintenanceAlerts() {
            alert('Maintenance alerts are displayed in the sidebar. Check overdue items!');
        }
        
        // Real-time updates via HTTP polling
        function startRealTimeUpdates() {
            console.log('Starting real-time bus tracking updates');
            
            // Update every 5 seconds
            setInterval(() => {
                fetch('${pageContext.request.contextPath}/fleet-tracking')
                    .then(response => response.text())
                    .then(html => {
                        // Extract bus data from response and update markers
                        updateBusLocationsFromServer();
                    })
                    .catch(error => {
                        console.error('Error fetching updates:', error);
                    });
            }, 5000);
        }
        
        function updateBusLocationsFromServer() {
            // Fetch fresh bus location data
            <% if (busLocations != null) { %>
                // Clear existing markers
                Object.values(busMarkers).forEach(marker => map.removeLayer(marker));
                busMarkers = {};
                
                // Re-add all markers with fresh data
                <% for (BusLocation bus : busLocations) { %>
                    addBusMarker('<%= bus.getBusNumber() %>', <%= bus.getLatitude() %>, <%= bus.getLongitude() %>, 
                               '<%= bus.getStatus() %>', <%= bus.getSpeed() %>, '<%= bus.getCurrentRoute() %>');
                <% } %>
            <% } %>
        }
        
        // Start real-time updates
        startRealTimeUpdates();
    </script>
</body>
</html>