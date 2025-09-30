<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Check if user is logged in
    if (session.getAttribute("loggedInUser") == null) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Search Buses - Premium Travel</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 50%, #f093fb 100%);
            --neon-blue: linear-gradient(135deg, #00d4ff 0%, #090979 100%);
            --neon-pink: linear-gradient(135deg, #ff0844 0%, #ffb199 100%);
            --neon-green: linear-gradient(135deg, #00ff88 0%, #00b4db 100%);
            --cosmic-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 25%, #f093fb 50%, #f5576c 75%, #4facfe 100%);
        }
        
        * { margin: 0; padding: 0; box-sizing: border-box; }
        
        body {
            font-family: 'Poppins', sans-serif;
            background-image: url('https://images.unsplash.com/photo-1570125909232-eb263c188f7e?ixlib=rb-4.0.3&auto=format&fit=crop&w=2070&q=80');
            background-size: cover;
            background-position: center;
            background-attachment: fixed;
            min-height: 100vh;
            position: relative;
        }
        
        body::before {
            content: '';
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.9), rgba(118, 75, 162, 0.8), rgba(240, 147, 251, 0.7));
            z-index: -1;
            animation: gradientShift 8s ease-in-out infinite;
        }
        
        @keyframes gradientShift {
            0%, 100% { background: linear-gradient(135deg, rgba(102, 126, 234, 0.9), rgba(118, 75, 162, 0.8)); }
            50% { background: linear-gradient(135deg, rgba(240, 147, 251, 0.8), rgba(245, 87, 108, 0.9)); }
        }
        
        .search-wrapper { min-height: 100vh; }
        
        .search-header {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            border-bottom: 1px solid rgba(255, 255, 255, 0.2);
            padding: 1.5rem 0;
            position: sticky;
            top: 0;
            z-index: 100;
        }
        
        .header-content {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 2rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        
        .back-btn {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            color: white;
            text-decoration: none;
            background: rgba(255, 255, 255, 0.1);
            padding: 0.75rem 1.5rem;
            border-radius: 50px;
            border: 1px solid rgba(255, 255, 255, 0.2);
            transition: all 0.3s ease;
            backdrop-filter: blur(10px);
        }
        
        .back-btn:hover {
            background: rgba(255, 255, 255, 0.2);
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.2);
        }
        
        .search-header h1 {
            font-size: 2rem;
            font-weight: 800;
            color: white;
            text-shadow: 0 2px 10px rgba(0, 0, 0, 0.3);
        }
        
        .search-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 2rem;
        }
        
        .search-form-card {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            border-radius: 25px;
            padding: 3rem;
            margin-bottom: 2rem;
            border: 1px solid rgba(255, 255, 255, 0.2);
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.2);
        }
        
        .search-form-card h2 {
            font-size: 1.8rem;
            font-weight: 700;
            color: white;
            text-align: center;
            margin-bottom: 2rem;
            text-shadow: 0 2px 10px rgba(0, 0, 0, 0.3);
        }
        
        .form-row {
            display: grid;
            grid-template-columns: 1fr auto 1fr;
            gap: 1.5rem;
            align-items: end;
            margin-bottom: 1.5rem;
        }
        
        .form-row:last-of-type {
            grid-template-columns: 1fr 1fr;
        }
        
        .form-group {
            display: flex;
            flex-direction: column;
        }
        
        .form-group label {
            color: white;
            font-weight: 600;
            margin-bottom: 0.5rem;
            font-size: 0.9rem;
            text-shadow: 0 1px 3px rgba(0, 0, 0, 0.3);
        }
        
        .form-group select,
        .form-group input {
            padding: 1rem 1.5rem;
            border: 2px solid rgba(255, 255, 255, 0.3);
            border-radius: 15px;
            background: rgba(255, 255, 255, 0.9);
            backdrop-filter: blur(10px);
            font-size: 1rem;
            font-weight: 500;
            transition: all 0.3s ease;
            color: #333;
        }
        
        .form-group select:focus,
        .form-group input:focus {
            outline: none;
            border-color: #00d4ff;
            background: rgba(255, 255, 255, 1);
            box-shadow: 0 0 25px rgba(0, 212, 255, 0.4);
            transform: translateY(-2px);
        }
        
        .swap-btn {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background: var(--neon-blue);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            cursor: pointer;
            transition: all 0.3s ease;
            border: 2px solid rgba(255, 255, 255, 0.3);
            box-shadow: 0 8px 25px rgba(0, 212, 255, 0.3);
        }
        
        .swap-btn:hover {
            transform: rotate(180deg) scale(1.1);
            box-shadow: 0 12px 35px rgba(0, 212, 255, 0.5);
        }
        
        .search-btn {
            width: 100%;
            padding: 1.2rem 2rem;
            background: var(--cosmic-gradient);
            color: white;
            border: none;
            border-radius: 15px;
            font-size: 1.1rem;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-top: 1rem;
            box-shadow: 0 15px 40px rgba(102, 126, 234, 0.4);
            position: relative;
            overflow: hidden;
        }
        
        .search-btn::before {
            content: '';
            position: absolute;
            top: 0; left: -100%; width: 100%; height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.3), transparent);
            transition: all 0.5s ease;
        }
        
        .search-btn:hover::before { left: 100%; }
        
        .search-btn:hover {
            transform: translateY(-3px) scale(1.02);
            box-shadow: 0 20px 50px rgba(102, 126, 234, 0.6);
        }
        
        .search-results {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            border-radius: 25px;
            padding: 2rem;
            border: 1px solid rgba(255, 255, 255, 0.2);
        }
        
        .search-results h2 {
            color: white;
            font-size: 1.5rem;
            font-weight: 700;
            margin-bottom: 1.5rem;
            text-shadow: 0 2px 10px rgba(0, 0, 0, 0.3);
        }
        
        .bus-card {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(15px);
            border-radius: 20px;
            padding: 2rem;
            margin-bottom: 1.5rem;
            border: 1px solid rgba(255, 255, 255, 0.3);
            display: grid;
            grid-template-columns: 1fr auto;
            gap: 2rem;
            align-items: center;
            transition: all 0.3s ease;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.1);
        }
        
        .bus-card:hover {
            transform: translateY(-5px) scale(1.02);
            box-shadow: 0 20px 50px rgba(0, 0, 0, 0.2);
            background: rgba(255, 255, 255, 1);
        }
        
        .bus-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1rem;
        }
        
        .bus-header h3 {
            font-size: 1.3rem;
            font-weight: 700;
            color: #333;
        }
        
        .bus-id {
            background: var(--neon-blue);
            color: white;
            padding: 0.3rem 0.8rem;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
        }
        
        .route-details {
            margin-bottom: 1rem;
        }
        
        .time-info {
            display: grid;
            grid-template-columns: 1fr auto 1fr;
            gap: 1rem;
            align-items: center;
            margin-bottom: 0.5rem;
        }
        
        .departure, .arrival {
            font-size: 1.1rem;
            font-weight: 600;
            color: #333;
        }
        
        .duration {
            background: rgba(102, 126, 234, 0.1);
            color: #667eea;
            padding: 0.3rem 0.8rem;
            border-radius: 15px;
            font-size: 0.9rem;
            font-weight: 600;
            text-align: center;
        }
        
        .route-line {
            display: grid;
            grid-template-columns: auto 1fr auto;
            gap: 0.5rem;
            align-items: center;
        }
        
        .route-dot {
            width: 12px;
            height: 12px;
            border-radius: 50%;
        }
        
        .route-dot.departure { background: #00ff88; }
        .route-dot.arrival { background: #ff0844; }
        
        .route-path {
            height: 2px;
            background: linear-gradient(90deg, #00ff88, #ff0844);
            border-radius: 1px;
        }
        
        .bus-features {
            display: flex;
            gap: 0.5rem;
            flex-wrap: wrap;
        }
        
        .feature {
            background: rgba(0, 255, 136, 0.1);
            color: #00b894;
            padding: 0.3rem 0.8rem;
            border-radius: 15px;
            font-size: 0.8rem;
            font-weight: 500;
        }
        
        .bus-booking {
            text-align: center;
        }
        
        .price-info {
            margin-bottom: 0.5rem;
        }
        
        .price {
            font-size: 1.8rem;
            font-weight: 800;
            color: #333;
            display: block;
        }
        
        .per-seat {
            font-size: 0.8rem;
            color: #666;
        }
        
        .seats-info {
            color: #666;
            font-size: 0.9rem;
            margin-bottom: 1rem;
        }
        
        .book-btn {
            background: var(--neon-green);
            color: white;
            border: none;
            padding: 0.8rem 2rem;
            border-radius: 25px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 8px 25px rgba(0, 255, 136, 0.3);
        }
        
        .book-btn:hover {
            transform: translateY(-2px) scale(1.05);
            box-shadow: 0 12px 35px rgba(0, 255, 136, 0.5);
        }
        
        @media (max-width: 768px) {
            .form-row {
                grid-template-columns: 1fr;
                gap: 1rem;
            }
            
            .swap-btn { display: none; }
            
            .bus-card {
                grid-template-columns: 1fr;
                text-align: center;
            }
            
            .header-content {
                flex-direction: column;
                gap: 1rem;
            }
        }
    </style>
</head>
<body>
    <div class="search-wrapper">
        <!-- Header -->
        <header class="search-header">
            <div class="header-content">
                <a href="${pageContext.request.contextPath}/jsp/passenger-dashboard.jsp" class="back-btn">
                    <i class="fas fa-arrow-left"></i>
                    <span>Back to Dashboard</span>
                </a>
                <h1><i class="fas fa-search"></i> Search Buses</h1>
            </div>
        </header>

        <div class="search-container">
            <!-- Search Form -->
            <div class="search-form-card">
                <h2><i class="fas fa-route"></i> Find Your Perfect Journey</h2>
                <form id="searchForm" class="search-form">
                    <div class="form-row">
                        <div class="form-group">
                            <label for="fromCity"><i class="fas fa-map-marker-alt" style="color: #00ff88;"></i> From</label>
                            <select id="fromCity" name="fromCity" required>
                                <option value="">Select departure city</option>
                                <option value="Colombo">Colombo</option>
                                <option value="Kandy">Kandy</option>
                                <option value="Galle">Galle</option>
                                <option value="Jaffna">Jaffna</option>
                                <option value="Negombo">Negombo</option>
                                <option value="Anuradhapura">Anuradhapura</option>
                                <option value="Trincomalee">Trincomalee</option>
                                <option value="Batticaloa">Batticaloa</option>
                                <option value="Matara">Matara</option>
                                <option value="Kurunegala">Kurunegala</option>
                            </select>
                        </div>
                        <div class="swap-btn" id="swapBtn">
                            <i class="fas fa-exchange-alt"></i>
                        </div>
                        <div class="form-group">
                            <label for="toCity"><i class="fas fa-map-marker-alt" style="color: #ff0844;"></i> To</label>
                            <select id="toCity" name="toCity" required>
                                <option value="">Select destination city</option>
                                <option value="Colombo">Colombo</option>
                                <option value="Kandy">Kandy</option>
                                <option value="Galle">Galle</option>
                                <option value="Jaffna">Jaffna</option>
                                <option value="Negombo">Negombo</option>
                                <option value="Anuradhapura">Anuradhapura</option>
                                <option value="Trincomalee">Trincomalee</option>
                                <option value="Batticaloa">Batticaloa</option>
                                <option value="Matara">Matara</option>
                                <option value="Kurunegala">Kurunegala</option>
                            </select>
                        </div>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label for="travelDate"><i class="fas fa-calendar-alt"></i> Travel Date</label>
                            <input type="date" id="travelDate" name="travelDate" required>
                        </div>
                        <div class="form-group">
                            <label for="passengers"><i class="fas fa-users"></i> Passengers</label>
                            <select id="passengers" name="passengers">
                                <option value="1">1 Passenger</option>
                                <option value="2">2 Passengers</option>
                                <option value="3">3 Passengers</option>
                                <option value="4">4 Passengers</option>
                                <option value="5">5 Passengers</option>
                                <option value="6">6 Passengers</option>
                            </select>
                        </div>
                    </div>
                    <button type="submit" class="search-btn" id="searchBtn">
                        <i class="fas fa-search"></i>
                        Search Buses
                    </button>
                </form>
            </div>

            <!-- Search Results -->
            <div class="search-results" id="searchResults" style="display: none;">
                <h2><i class="fas fa-bus"></i> Available Buses</h2>
                <div class="results-list" id="resultsList">
                    <!-- Results will be populated by JavaScript -->
                </div>
            </div>
        </div>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Set minimum date to today
            const today = new Date().toISOString().split('T')[0];
            document.getElementById('travelDate').min = today;
            document.getElementById('travelDate').value = today;

            // Swap cities functionality
            document.getElementById('swapBtn').addEventListener('click', function() {
                const fromCity = document.getElementById('fromCity');
                const toCity = document.getElementById('toCity');
                const temp = fromCity.value;
                fromCity.value = toCity.value;
                toCity.value = temp;
            });

            // Search form submission
            document.getElementById('searchForm').addEventListener('submit', function(e) {
                e.preventDefault();
                
                const fromCity = document.getElementById('fromCity').value;
                const toCity = document.getElementById('toCity').value;
                const travelDate = document.getElementById('travelDate').value;
                const passengers = document.getElementById('passengers').value;

                if (fromCity === toCity) {
                    alert('Please select different departure and destination cities');
                    return;
                }

                searchBuses(fromCity, toCity, travelDate, passengers);
            });

            function searchBuses(from, to, date, passengers) {
                const searchBtn = document.getElementById('searchBtn');
                const resultsDiv = document.getElementById('searchResults');
                const resultsList = document.getElementById('resultsList');

                // Show loading
                searchBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Searching...';
                searchBtn.disabled = true;

                // Mock search results with correct pricing
                setTimeout(function() {
                    const mockResults = [
                        {
                            busId: 'SL-006',
                            name: 'Premium Express',
                            route: from + ' - ' + to,
                            departure: '08:00 AM',
                            arrival: '06:00 PM',
                            duration: '10h 00m',
                            price: 1750,
                            busType: 'Premium',
                            seats: 25,
                            features: ['WiFi', 'AC', 'Recliner']
                        },
                        {
                            busId: 'SL-010',
                            name: 'Luxury Coach',
                            route: from + ' - ' + to,
                            departure: '10:30 PM',
                            arrival: '08:30 AM',
                            duration: '10h 00m',
                            price: 2000,
                            busType: 'Luxury',
                            seats: 18,
                            features: ['WiFi', 'AC', 'Sleeper']
                        },
                        {
                            busId: 'SL-009',
                            name: 'Economy Express',
                            route: from + ' - ' + to,
                            departure: '02:00 PM',
                            arrival: '12:00 AM',
                            duration: '10h 00m',
                            price: 800,
                            busType: 'Economy',
                            seats: 32,
                            features: ['AC', 'Recliner']
                        }
                    ];

                    displayResults(mockResults, date);
                    
                    // Reset search button
                    searchBtn.innerHTML = '<i class="fas fa-search"></i> Search Buses';
                    searchBtn.disabled = false;
                }, 1500);
            }

            function displayResults(results, date) {
                const resultsList = document.getElementById('resultsList');
                const resultsDiv = document.getElementById('searchResults');

                resultsList.innerHTML = '';

                results.forEach(bus => {
                    const busCard = document.createElement('div');
                    busCard.className = 'bus-card';
                    
                    // Build features HTML
                    let featuresHtml = '';
                    bus.features.forEach(feature => {
                        featuresHtml += '<span class="feature"><i class="fas fa-check"></i> ' + feature + '</span>';
                    });
                    
                    busCard.innerHTML = 
                        '<div class="bus-info">' +
                            '<div class="bus-header">' +
                                '<h3>' + bus.name + '</h3>' +
                                '<div class="bus-id">' + bus.busId + '</div>' +
                            '</div>' +
                            '<div class="route-details">' +
                                '<div class="time-info">' +
                                    '<span class="departure">' + bus.departure + '</span>' +
                                    '<span class="duration">' + bus.duration + '</span>' +
                                    '<span class="arrival">' + bus.arrival + '</span>' +
                                '</div>' +
                                '<div class="route-line">' +
                                    '<div class="route-dot departure"></div>' +
                                    '<div class="route-path"></div>' +
                                    '<div class="route-dot arrival"></div>' +
                                '</div>' +
                            '</div>' +
                            '<div class="bus-features">' +
                                featuresHtml +
                            '</div>' +
                        '</div>' +
                        '<div class="bus-booking">' +
                            '<div class="price-info">' +
                                '<span class="price">LKR ' + bus.price.toLocaleString() + '</span>' +
                                '<span class="per-seat">per seat</span>' +
                            '</div>' +
                            '<div class="seats-info">' +
                                '<i class="fas fa-chair"></i>' +
                                '<span>' + bus.seats + ' seats available</span>' +
                            '</div>' +
                            '<button class="book-btn" onclick="bookBus(\'' + bus.busId + '\', \'' + bus.route + '\', \'' + date + '\', \'' + (bus.busType || 'Standard') + '\')">' +
                                '<i class="fas fa-ticket-alt"></i>' +
                                'Book Now' +
                            '</button>' +
                        '</div>';
                    resultsList.appendChild(busCard);
                });

                resultsDiv.style.display = 'block';
                resultsDiv.scrollIntoView({ behavior: 'smooth' });
            }

            // Global function for booking
            window.bookBus = function(busId, route, date, busType) {
                const bookingUrl = '${pageContext.request.contextPath}/jsp/booking.jsp?busId=' + 
                    encodeURIComponent(busId) + '&route=' + encodeURIComponent(route) + 
                    '&date=' + encodeURIComponent(date) + '&busType=' + encodeURIComponent(busType || 'Standard');
                window.location.href = bookingUrl;
            };
        });
    </script>
</body>
</html>