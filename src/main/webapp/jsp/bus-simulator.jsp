<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Bus Location Simulator - Premium Travel</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 50%, #f093fb 100%);
            --neon-blue: linear-gradient(135deg, #00d4ff 0%, #090979 100%);
            --neon-green: linear-gradient(135deg, #00ff88 0%, #00b4db 100%);
            --neon-orange: linear-gradient(135deg, #fdcb6e 0%, #e17055 100%);
            --glass-bg: rgba(255, 255, 255, 0.08);
            --glass-border: rgba(255, 255, 255, 0.12);
        }
        
        * { margin: 0; padding: 0; box-sizing: border-box; }
        
        body {
            font-family: 'Inter', sans-serif;
            background: var(--primary-gradient);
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
        
        .back-btn {
            padding: 0.75rem 1.5rem;
            background: var(--neon-blue);
            color: white;
            text-decoration: none;
            border-radius: 12px;
            font-weight: 600;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .back-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 30px rgba(0, 212, 255, 0.4);
        }
        
        .simulator {
            max-width: 1200px;
            margin: 2rem auto;
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border-radius: 25px;
            padding: 2.5rem;
            border: 1px solid var(--glass-border);
            box-shadow: 0 25px 80px rgba(0, 0, 0, 0.2);
        }
        
        .simulator h2 {
            font-size: 1.8rem;
            font-weight: 800;
            margin-bottom: 1rem;
            text-align: center;
            background: var(--primary-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        
        .simulator p {
            text-align: center;
            margin-bottom: 2rem;
            color: rgba(255, 255, 255, 0.8);
        }
        
        .controls-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(350px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }
        
        .bus-control {
            background: rgba(255, 255, 255, 0.05);
            border: 1px solid var(--glass-border);
            border-radius: 20px;
            padding: 1.5rem;
            backdrop-filter: blur(15px);
        }
        
        .bus-control h3 {
            font-size: 1.2rem;
            font-weight: 700;
            margin-bottom: 1rem;
            color: white;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .btn {
            padding: 0.75rem 1rem;
            margin: 0.25rem;
            border: none;
            border-radius: 12px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            color: white;
            font-size: 0.9rem;
        }
        
        .btn-start { background: var(--neon-green); }
        .btn-move { background: var(--neon-blue); }
        .btn-stop { background: var(--neon-orange); }
        
        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.3);
        }
        
        .global-controls {
            display: flex;
            justify-content: center;
            gap: 1rem;
            margin-bottom: 2rem;
        }
        
        .btn-auto {
            padding: 1rem 2rem;
            font-size: 1rem;
            border-radius: 15px;
        }
        
        .btn-auto.start { background: var(--neon-green); }
        .btn-auto.stop { background: var(--neon-orange); }
        
        .status {
            background: rgba(255, 255, 255, 0.1);
            border: 1px solid var(--glass-border);
            border-radius: 15px;
            padding: 1.5rem;
            text-align: center;
            font-weight: 600;
            backdrop-filter: blur(15px);
            transition: all 0.3s ease;
        }
        
        .status.success {
            background: rgba(0, 255, 136, 0.2);
            border-color: rgba(0, 255, 136, 0.3);
        }
        
        .status.error {
            background: rgba(255, 8, 68, 0.2);
            border-color: rgba(255, 8, 68, 0.3);
        }
        
        .status.info {
            background: rgba(0, 212, 255, 0.2);
            border-color: rgba(0, 212, 255, 0.3);
        }
        
        @media (max-width: 768px) {
            .controls-grid {
                grid-template-columns: 1fr;
            }
            .global-controls {
                flex-direction: column;
            }
            .simulator {
                margin: 1rem;
                padding: 1.5rem;
            }
        }
    </style>
</head>
<body>
    <div class="header">
        <h1><i class="fas fa-satellite-dish"></i> Bus Location Simulator</h1>
        <a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp" class="back-btn">
            <i class="fas fa-arrow-left"></i> Back to Dashboard
        </a>
    </div>
    
    <div class="simulator">
        <h2>🚌 Real-Time Bus Movement Simulator</h2>
        <p>Simulate GPS tracking for testing the fleet management system</p>
        
        <div class="controls-grid">
            <div class="bus-control">
                <h3><i class="fas fa-bus"></i> SL-001 - Colombo to Kandy</h3>
                <button class="btn btn-start" onclick="moveBus('SL-001', 6.9271, 79.8612, 'Colombo - Kandy')">
                    <i class="fas fa-play"></i> Start at Colombo
                </button>
                <button class="btn btn-move" onclick="moveBus('SL-001', 7.2906, 80.6337, 'Colombo - Kandy')">
                    <i class="fas fa-route"></i> Move to Kandy
                </button>
                <button class="btn btn-stop" onclick="stopBus('SL-001')">
                    <i class="fas fa-stop"></i> Stop Bus
                </button>
            </div>
            
            <div class="bus-control">
                <h3><i class="fas fa-bus"></i> SL-002 - Colombo to Galle</h3>
                <button class="btn btn-start" onclick="moveBus('SL-002', 6.9271, 79.8612, 'Colombo - Galle')">
                    <i class="fas fa-play"></i> Start at Colombo
                </button>
                <button class="btn btn-move" onclick="moveBus('SL-002', 6.0535, 80.2210, 'Colombo - Galle')">
                    <i class="fas fa-route"></i> Move to Galle
                </button>
                <button class="btn btn-stop" onclick="stopBus('SL-002')">
                    <i class="fas fa-stop"></i> Stop Bus
                </button>
            </div>
            
            <div class="bus-control">
                <h3><i class="fas fa-bus"></i> SL-003 - Colombo to Jaffna</h3>
                <button class="btn btn-start" onclick="moveBus('SL-003', 6.9271, 79.8612, 'Colombo - Jaffna')">
                    <i class="fas fa-play"></i> Start at Colombo
                </button>
                <button class="btn btn-move" onclick="moveBus('SL-003', 9.6615, 80.0255, 'Colombo - Jaffna')">
                    <i class="fas fa-route"></i> Move to Jaffna
                </button>
                <button class="btn btn-stop" onclick="stopBus('SL-003')">
                    <i class="fas fa-stop"></i> Stop Bus
                </button>
            </div>
        </div>
        
        <div class="global-controls">
            <button class="btn btn-auto start" onclick="startAutoSimulation()">
                <i class="fas fa-sync-alt"></i> Start Auto Simulation
            </button>
            <button class="btn btn-auto stop" onclick="stopAutoSimulation()">
                <i class="fas fa-pause"></i> Stop Auto Simulation
            </button>
        </div>
        
        <div class="status" id="status">
            <i class="fas fa-info-circle"></i> Ready to simulate bus movements...
        </div>
    </div>
    
    <script>
        let simulationInterval;
        let busPositions = {
            'SL-001': { lat: 6.9271, lng: 79.8612, route: 'Colombo - Kandy' },
            'SL-002': { lat: 6.9271, lng: 79.8612, route: 'Colombo - Galle' },
            'SL-003': { lat: 6.9271, lng: 79.8612, route: 'Colombo - Jaffna' }
        };
        
        function moveBus(busNumber, lat, lng, route) {
            const speed = Math.random() * 60 + 20; // Random speed 20-80 km/h
            const directions = ['North', 'South', 'East', 'West', 'Northeast', 'Northwest'];
            const direction = directions[Math.floor(Math.random() * directions.length)];
            
            updateBusLocation(busNumber, lat, lng, speed, direction, 'Active', route);
            busPositions[busNumber] = { lat, lng, route };
        }
        
        function stopBus(busNumber) {
            const pos = busPositions[busNumber];
            updateBusLocation(busNumber, pos.lat, pos.lng, 0, 'Stationary', 'Inactive', pos.route);
        }
        
        function updateBusLocation(busNumber, lat, lng, speed, direction, status, route) {
            const formData = new FormData();
            formData.append('busNumber', busNumber);
            formData.append('latitude', lat);
            formData.append('longitude', lng);
            formData.append('speed', speed);
            formData.append('direction', direction);
            formData.append('status', status);
            formData.append('route', route);
            
            fetch('${pageContext.request.contextPath}/update-bus-location', {
                method: 'POST',
                body: formData
            })
            .then(response => response.json())
            .then(data => {
                const statusDiv = document.getElementById('status');
                if (data.success) {
                    statusDiv.innerHTML = `<i class="fas fa-check-circle"></i> ${busNumber} updated: ${lat.toFixed(4)}, ${lng.toFixed(4)} - Speed: ${speed.toFixed(1)} km/h`;
                    statusDiv.className = 'status success';
                } else {
                    statusDiv.innerHTML = `<i class="fas fa-exclamation-triangle"></i> Failed to update ${busNumber}: ${data.message}`;
                    statusDiv.className = 'status error';
                }
            })
            .catch(error => {
                console.error('Error:', error);
                const statusDiv = document.getElementById('status');
                statusDiv.innerHTML = `<i class="fas fa-times-circle"></i> Network error: ${error.message}`;
                statusDiv.className = 'status error';
            });
        }
        
        function startAutoSimulation() {
            stopAutoSimulation(); // Stop any existing simulation
            
            simulationInterval = setInterval(() => {
                Object.keys(busPositions).forEach(busNumber => {
                    const pos = busPositions[busNumber];
                    // Simulate small movements
                    const newLat = pos.lat + (Math.random() - 0.5) * 0.01;
                    const newLng = pos.lng + (Math.random() - 0.5) * 0.01;
                    const speed = Math.random() * 60 + 20;
                    
                    moveBus(busNumber, newLat, newLng, pos.route);
                });
            }, 3000); // Update every 3 seconds
            
            const statusDiv = document.getElementById('status');
            statusDiv.innerHTML = '<i class="fas fa-sync-alt fa-spin"></i> Auto simulation started - buses moving every 3 seconds';
            statusDiv.className = 'status info';
        }
        
        function stopAutoSimulation() {
            if (simulationInterval) {
                clearInterval(simulationInterval);
                simulationInterval = null;
                const statusDiv = document.getElementById('status');
                statusDiv.innerHTML = '<i class="fas fa-pause"></i> Auto simulation stopped';
                statusDiv.className = 'status';
            }
        }
    </script>
</body>
</html>