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
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/bus-search.css">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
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
                            <label for="fromCity"><i class="fas fa-map-marker-alt departure"></i> From</label>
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
                            <label for="toCity"><i class="fas fa-map-marker-alt arrival"></i> To</label>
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