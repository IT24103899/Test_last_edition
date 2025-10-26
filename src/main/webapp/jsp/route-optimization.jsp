<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Route Optimization - Bus Management</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        body {
            background: linear-gradient(rgba(0,0,0,0.7), rgba(0,0,0,0.7)), 
                        url('https://images.unsplash.com/photo-1449824913935-59a10b8d2000?ixlib=rb-4.0.3') center/cover;
            min-height: 100vh;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        .navbar {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            padding: 1rem 0;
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
            color: #1e40af;
            text-decoration: none;
        }
        .nav-menu {
            display: flex;
            list-style: none;
            gap: 1.5rem;
            align-items: center;
            margin: 0;
            padding: 0;
        }
        .nav-link {
            color: #4b5563;
            text-decoration: none;
            font-weight: 500;
            padding: 0.5rem 1rem;
            border-radius: 6px;
            transition: all 0.2s;
            font-size: 0.9rem;
        }
        .nav-link:hover, .nav-link.active {
            color: #1e40af;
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
            background: #1e40af;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: 600;
        }
        .user-info {
            display: flex;
            flex-direction: column;
        }
        .user-name {
            font-weight: 600;
            color: #1f2937;
        }
        .user-role {
            font-size: 0.75rem;
            color: #4b5563;
            text-transform: uppercase;
        }
        .btn-danger {
            background-color: #dc2626;
            border-color: #dc2626;
            color: white;
            padding: 0.375rem 0.75rem;
            border-radius: 0.375rem;
            text-decoration: none;
            font-size: 0.875rem;
        }
        .btn-danger:hover {
            background-color: #b91c1c;
            border-color: #b91c1c;
        }
        .optimization-container {
            background: rgba(255, 255, 255, 0.95);
            border-radius: 15px;
            padding: 30px;
            margin: 20px 0;
            box-shadow: 0 10px 30px rgba(0,0,0,0.3);
        }
        .weather-card {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 10px;
            padding: 20px;
            margin: 10px 0;
        }
        .weather-info-box {
            background: rgba(255, 255, 255, 0.1);
            border-radius: 8px;
            padding: 15px;
            margin: 10px 0;
            backdrop-filter: blur(10px);
        }
        .weather-icon {
            font-size: 2rem;
            margin-right: 10px;
        }
        .delay-badge {
            background: rgba(255, 193, 7, 0.9);
            color: #000;
            padding: 5px 15px;
            border-radius: 20px;
            font-weight: bold;
            display: inline-block;
            margin: 5px 0;
        }
        .route-result {
            background: #f8f9fa;
            border-left: 4px solid #28a745;
            padding: 15px;
            margin: 15px 0;
            border-radius: 5px;
        }
        .btn-optimize {
            background: linear-gradient(45deg, #28a745, #20c997);
            border: none;
            padding: 12px 30px;
            border-radius: 25px;
            color: white;
            font-weight: bold;
        }
    </style>
</head>
<body>
    <!-- Admin Navigation Bar -->
    <nav class="navbar">
        <div class="nav-container">
            <a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp" class="nav-brand">
                <i class="fas fa-bus"></i>
                Bus Management System
            </a>
            
            <ul class="nav-menu">
                <li><a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp" class="nav-link">Dashboard</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/user-management.jsp" class="nav-link">Users</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/bus-info.jsp" class="nav-link">Fleet</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/schedule-management.jsp" class="nav-link">Routes</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/booking-manager.jsp" class="nav-link">Bookings</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/admin-feedback.jsp" class="nav-link">Feedback</a></li>
                <li><a href="${pageContext.request.contextPath}/jsp/route-optimization.jsp" class="nav-link active">Optimization</a></li>
                <li><a href="${pageContext.request.contextPath}/fleet-tracking" class="nav-link">Tracking</a></li>
                <li><a href="${pageContext.request.contextPath}/activity-logs" class="nav-link">Logs</a></li>
            </ul>
            
            <div class="user-menu">
                <div class="user-avatar">
                    <%= session.getAttribute("userFullName") != null ? session.getAttribute("userFullName").toString().charAt(0) : "A" %>
                </div>
                <div class="user-info">
                    <div class="user-name"><%= session.getAttribute("userFullName") != null ? session.getAttribute("userFullName") : "Administrator" %></div>
                    <div class="user-role">Administrator</div>
                </div>
                <a href="${pageContext.request.contextPath}/logout" class="btn btn-danger btn-sm">
                    Logout
                </a>
            </div>
        </div>
    </nav>
    
    <div class="container-fluid mt-4">
        <div class="row">
            <div class="col-md-6">
                <div class="optimization-container">
                    <h3><i class="fas fa-route text-primary"></i> Route Optimization</h3>
                    <form id="routeForm">
                        <div class="mb-3">
                            <label class="form-label">Start City</label>
                            <select class="form-select" id="startCity" required>
                                <option value="">Select Start City</option>
                                <option value="Colombo">Colombo</option>
                                <option value="Kandy">Kandy</option>
                                <option value="Galle">Galle</option>
                                <option value="Negombo">Negombo</option>
                                <option value="Matara">Matara</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Destination</label>
                            <select class="form-select" id="destination" required>
                                <option value="">Select Destination</option>
                                <option value="Colombo">Colombo</option>
                                <option value="Kandy">Kandy</option>
                                <option value="Galle">Galle</option>
                                <option value="Negombo">Negombo</option>
                                <option value="Matara">Matara</option>
                            </select>
                        </div>
                        <button type="submit" class="btn btn-optimize">
                            <i class="fas fa-search"></i> Find Optimal Route
                        </button>
                    </form>
                    
                    <div id="routeResult" class="route-result" style="display:none;">
                        <h5><i class="fas fa-map-marked-alt"></i> Optimized Route</h5>
                        <div id="routeDetails"></div>
                    </div>
                </div>
            </div>
            
            <div class="col-md-6">
                <div class="optimization-container">
                    <h3><i class="fas fa-cloud-sun text-warning"></i> Real-Time Weather Impact</h3>
                    
                    <!-- Live Weather Display -->
                    <div id="liveWeather" class="alert alert-info mb-4">
                        <h5><i class="fas fa-cloud-sun"></i> Live Weather Conditions</h5>
                        <div id="weatherInfo">Loading weather data...</div>
                    </div>
                    
                    <form id="weatherForm">
                        <div class="mb-3">
                            <label class="form-label">Route</label>
                            <input type="text" class="form-control" id="route" placeholder="e.g., Colombo-Kandy" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Scheduled Time</label>
                            <input type="datetime-local" class="form-control" id="scheduledTime" required>
                        </div>
                        <button type="submit" class="btn btn-optimize">
                            <i class="fas fa-clock"></i> Check Weather Impact
                        </button>
                    </form>
                    
                    <div id="weatherResult" class="weather-card" style="display:none;">
                        <h5><i class="fas fa-calendar-alt"></i> Schedule Adjustment</h5>
                        <div id="weatherDetails"></div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        // Load weather data on page load
        window.addEventListener('DOMContentLoaded', function() {
            loadWeatherData();
        });
        
        function loadWeatherData() {
            var cities = ['Colombo', 'Kandy', 'Galle', 'Negombo', 'Matara'];
            var route = cities.join('-');
            
            fetch('${pageContext.request.contextPath}/weather-data?route=' + encodeURIComponent(route))
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    displayWeatherInfo(data);
                } else {
                    showFallbackWeather();
                }
            })
            .catch(error => {
                console.error('Weather loading error:', error);
                showFallbackWeather();
            });
        }
        
        function displayWeatherInfo(data) {
            var html = '<div class="row">';
            for (var city in data.weather) {
                var weather = data.weather[city];
                var icon = getWeatherIcon(weather.condition);
                html += '<div class="col-md-6 mb-3">';
                html += '<div class="weather-info-box">';
                html += '<h6><i class="' + icon + ' weather-icon"></i>' + city + '</h6>';
                html += '<p class="mb-1"><strong>Condition:</strong> ' + weather.condition + '</p>';
                html += '<p class="mb-1"><strong>Temperature:</strong> ' + weather.temperature + '°C</p>';
                html += '<p class="mb-1"><strong>Humidity:</strong> ' + weather.humidity + '%</p>';
                html += '<p class="mb-1"><strong>Visibility:</strong> ' + weather.visibility + ' km</p>';
                html += '<span class="delay-badge">Delay: ' + weather.delay + ' min</span>';
                html += '</div></div>';
            }
            html += '</div>';
            html += '<div class="alert alert-warning mt-2">';
            html += '<strong>Total Expected Delay:</strong> ' + data.totalDelay + ' minutes<br>';
            html += '<strong>Recommendation:</strong> ' + data.recommendation;
            html += '</div>';
            document.getElementById('weatherInfo').innerHTML = html;
        }
        
        function showFallbackWeather() {
            var html = '<div class="row">';
            var cities = [
                {name: 'Colombo', condition: 'Rainy', temp: 28, humidity: 85, visibility: 15, delay: 15, icon: 'fas fa-cloud-rain'},
                {name: 'Kandy', condition: 'Foggy', temp: 22, humidity: 90, visibility: 8, delay: 20, icon: 'fas fa-smog'},
                {name: 'Galle', condition: 'Clear', temp: 30, humidity: 70, visibility: 25, delay: 0, icon: 'fas fa-sun'},
                {name: 'Negombo', condition: 'Cloudy', temp: 29, humidity: 75, visibility: 20, delay: 5, icon: 'fas fa-cloud'},
                {name: 'Matara', condition: 'Windy', temp: 31, humidity: 65, visibility: 18, delay: 8, icon: 'fas fa-wind'}
            ];
            
            cities.forEach(function(city) {
                html += '<div class="col-md-6 mb-3">';
                html += '<div class="weather-info-box">';
                html += '<h6><i class="' + city.icon + ' weather-icon"></i>' + city.name + '</h6>';
                html += '<p class="mb-1"><strong>Condition:</strong> ' + city.condition + '</p>';
                html += '<p class="mb-1"><strong>Temperature:</strong> ' + city.temp + '°C</p>';
                html += '<p class="mb-1"><strong>Humidity:</strong> ' + city.humidity + '%</p>';
                html += '<p class="mb-1"><strong>Visibility:</strong> ' + city.visibility + ' km</p>';
                html += '<span class="delay-badge">Delay: ' + city.delay + ' min</span>';
                html += '</div></div>';
            });
            
            html += '</div>';
            html += '<div class="alert alert-warning mt-2">';
            html += '<strong>Total Expected Delay:</strong> 48 minutes<br>';
            html += '<strong>Recommendation:</strong> Severe weather conditions in some areas. Plan for significant delays.';
            html += '</div>';
            document.getElementById('weatherInfo').innerHTML = html;
        }
        
        function getWeatherIcon(condition) {
            var icons = {
                'Rainy': 'fas fa-cloud-rain',
                'Foggy': 'fas fa-smog',
                'Clear': 'fas fa-sun',
                'Cloudy': 'fas fa-cloud',
                'Windy': 'fas fa-wind',
                'Stormy': 'fas fa-bolt'
            };
            return icons[condition] || 'fas fa-cloud';
        }
        
        // Route optimization form
        document.getElementById('routeForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            var start = document.getElementById('startCity').value;
            var destination = document.getElementById('destination').value;
            
            if (!start || !destination) {
                alert('Please select both start city and destination');
                return;
            }
            
            if (start === destination) {
                alert('Start city and destination cannot be the same');
                return;
            }
            
            fetch('${pageContext.request.contextPath}/optimizeRoute', {
                method: 'POST',
                headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                body: 'action=optimize&start=' + encodeURIComponent(start) + '&destination=' + encodeURIComponent(destination)
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    var html = '<p><strong>Route:</strong> ' + data.route + '</p>';
                    html += '<p><strong>Distance:</strong> ' + data.distance + ' km</p>';
                    html += '<p><strong>Estimated Time:</strong> ' + data.estimatedTime + ' minutes</p>';
                    document.getElementById('routeDetails').innerHTML = html;
                    document.getElementById('routeResult').style.display = 'block';
                } else {
                    alert('Error: ' + (data.error || 'Unknown error'));
                }
            })
            .catch(error => {
                console.error('Route optimization error:', error);
                alert('Failed to optimize route: ' + error.message);
            });
        });
        
        // Weather impact form
        document.getElementById('weatherForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            var route = document.getElementById('route').value;
            var scheduledTime = document.getElementById('scheduledTime').value;
            
            if (!route || !scheduledTime) {
                alert('Please fill in both route and scheduled time');
                return;
            }
            
            fetch('${pageContext.request.contextPath}/optimizeRoute', {
                method: 'POST',
                headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                body: 'action=weather&route=' + encodeURIComponent(route) + '&scheduledTime=' + encodeURIComponent(scheduledTime)
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    var reasonsList = '';
                    for (var i = 0; i < data.reasons.length; i++) {
                        reasonsList += '<li>' + data.reasons[i] + '</li>';
                    }
                    
                    var html = '<div class="mb-3">';
                    html += '<h6><i class="fas fa-clock"></i> Schedule Information</h6>';
                    html += '<p class="mb-2"><strong>Original Departure:</strong> ' + data.originalTime + '</p>';
                    html += '<p class="mb-2"><strong>Adjusted Departure:</strong> ' + data.adjustedTime + '</p>';
                    html += '<span class="delay-badge">Total Delay: ' + data.delayMinutes + ' minutes</span>';
                    html += '</div>';
                    html += '<div class="mb-3">';
                    html += '<h6><i class="fas fa-exclamation-triangle"></i> Delay Reasons</h6>';
                    html += '<ul class="mb-0">' + reasonsList + '</ul>';
                    html += '</div>';
                    html += '<div class="alert alert-light">';
                    html += '<strong><i class="fas fa-lightbulb"></i> Recommendation:</strong><br>';
                    html += data.recommendation;
                    html += '</div>';
                    
                    document.getElementById('weatherDetails').innerHTML = html;
                    document.getElementById('weatherResult').style.display = 'block';
                } else {
                    alert('Error: ' + (data.error || 'Unknown error'));
                }
            })
            .catch(error => {
                console.error('Weather impact error:', error);
                alert('Failed to check weather impact: ' + error.message);
            });
        });
    </script>
</body>
</html>