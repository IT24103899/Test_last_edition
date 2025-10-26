<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String userRole = (String) session.getAttribute("userRole");
    if (session.getAttribute("loggedInUser") == null || !"passenger".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Search Buses</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: #f8f9fa;
            min-height: 100vh;
        }
        
        .search-wrapper { min-height: 100vh; padding-top: 2rem; }
        
        .back-btn {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            color: white;
            text-decoration: none;
            background: #3498db;
            padding: 0.75rem 1.5rem;
            border-radius: 10px;
            font-weight: 600;
            transition: all 0.3s ease;
            margin-bottom: 2rem;
        }
        
        .back-btn:hover {
            background: #2980b9;
            transform: translateY(-2px);
        }
        
        .search-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 2rem;
        }
        
        .search-form-card {
            background: white;
            border-radius: 15px;
            padding: 2rem;
            margin-bottom: 2rem;
            border: 1px solid #e9ecef;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
        }
        
        .search-form-card h2 {
            font-size: 1.8rem;
            font-weight: 600;
            color: #2c3e50;
            text-align: center;
            margin-bottom: 2rem;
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
            color: #2c3e50;
            font-weight: 600;
            margin-bottom: 0.5rem;
            font-size: 0.9rem;
        }
        
        .form-group select,
        .form-group input {
            padding: 0.875rem 1rem;
            border: 2px solid #e9ecef;
            border-radius: 10px;
            background: #f8f9fa;
            font-size: 1rem;
            font-weight: 500;
            transition: all 0.3s ease;
            color: #2c3e50;
        }
        
        .form-group select:focus,
        .form-group input:focus {
            outline: none;
            border-color: #3498db;
            background: white;
            box-shadow: 0 0 0 3px rgba(52, 152, 219, 0.1);
        }
        
        .swap-btn {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background: #3498db;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            cursor: pointer;
            transition: all 0.3s ease;
            border: none;
        }
        
        .swap-btn:hover {
            background: #2980b9;
            transform: rotate(180deg);
        }
        
        .search-btn {
            width: 100%;
            padding: 1rem 2rem;
            background: #3498db;
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 1.1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-top: 1rem;
        }
        
        .search-btn:hover {
            background: #2980b9;
            transform: translateY(-2px);
        }
        
        .search-results {
            background: white;
            border-radius: 15px;
            padding: 2rem;
            border: 1px solid #e9ecef;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
        }
        
        .search-results h2 {
            color: #2c3e50;
            font-size: 1.5rem;
            font-weight: 600;
            margin-bottom: 1.5rem;
        }
        
        .bus-card {
            background: #f8f9fa;
            border-radius: 15px;
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            border: 1px solid #e9ecef;
            display: grid;
            grid-template-columns: 1fr auto;
            gap: 2rem;
            align-items: center;
            transition: all 0.3s ease;
        }
        
        .bus-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.1);
            background: white;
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
            background: #3498db;
            color: white;
            padding: 0.3rem 0.8rem;
            border-radius: 15px;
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
            background: #e3f2fd;
            color: #1976d2;
            padding: 0.3rem 0.8rem;
            border-radius: 10px;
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
        
        .route-dot.departure { background: #27ae60; }
        .route-dot.arrival { background: #e74c3c; }
        
        .route-path {
            height: 2px;
            background: linear-gradient(90deg, #27ae60, #e74c3c);
            border-radius: 1px;
        }
        
        .bus-features {
            display: flex;
            gap: 0.5rem;
            flex-wrap: wrap;
        }
        
        .feature {
            background: #e8f5e8;
            color: #27ae60;
            padding: 0.3rem 0.8rem;
            border-radius: 10px;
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
            background: #27ae60;
            color: white;
            border: none;
            padding: 0.8rem 1.5rem;
            border-radius: 10px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .book-btn:hover {
            background: #219a52;
            transform: translateY(-2px);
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
    <%@ include file="includes/passenger-navbar.jsp" %>
    
    <div class="search-wrapper">
        <div class="search-container">
            <a href="${pageContext.request.contextPath}/jsp/passenger-dashboard.jsp" class="back-btn">
                <i class="fas fa-arrow-left"></i>
                <span>Back to Dashboard</span>
            </a>
            <!-- Search Form -->
            <div class="search-form-card">
                <h2><i class="fas fa-route"></i> Find Your Perfect Journey</h2>
                <form id="searchForm" class="search-form" action="${pageContext.request.contextPath}/searchBuses" method="post">
                    <div class="form-row">
                        <div class="form-group">
                            <label for="fromCity"><i class="fas fa-map-marker-alt" style="color: #00ff88;"></i> From</label>
                            <input id="fromCity" name="fromCity" list="citySuggestions" required placeholder="Select departure city">
                            <datalist id="citySuggestions">
                                <option value="Colombo" />
                                <option value="Kandy" />
                                <option value="Galle" />
                                <option value="Jaffna" />
                                <option value="Negombo" />
                                <option value="Anuradhapura" />
                                <option value="Trincomalee" />
                                <option value="Batticaloa" />
                                <option value="Matara" />
                                <option value="Kurunegala" />
                            </datalist>
                        </div>
                        <div class="swap-btn" id="swapBtn">
                            <i class="fas fa-exchange-alt"></i>
                        </div>
                        <div class="form-group">
                            <label for="toCity"><i class="fas fa-map-marker-alt" style="color: #ff0844;"></i> To</label>
                            <input id="toCity" name="toCity" list="citySuggestions" required placeholder="Select destination city">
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
            <div class="search-results" id="searchResults" <% if (session.getAttribute("searchResults") != null) { %>style="display: block;"<% } else { %>style="display: none;"<% } %>>
                <h2><i class="fas fa-bus"></i> Available Buses</h2>
                <div class="results-list" id="resultsList">
                    <%@ page import="java.util.List" %>
                    <% 
                        String errorMessage = (String) session.getAttribute("errorMessage");
                        if (errorMessage != null) {
                    %>
                        <div style="color: red; font-weight: bold; margin-bottom: 1rem;">
                            <%= errorMessage %>
                        </div>
                    <% }
                        List buses = (List) session.getAttribute("searchResults");
                        if (buses != null && !buses.isEmpty()) {
                            for (Object obj : buses) {
                                model.Bus bus = (model.Bus) obj;
                    %>
                        <div class="bus-card">
                            <div class="bus-info">
                                <div class="bus-header">
                                    <h3><%= bus.getBusName() %></h3>
                                    <div class="bus-id"><%= bus.getBusId() %></div>
                                </div>
                                <div class="route-details">
                                    <div class="time-info">
                                        <span class="departure">-</span>
                                        <span class="duration">-</span>
                                        <span class="arrival">-</span>
                                    </div>
                                    <div class="route-line">
                                        <div class="route-dot departure"></div>
                                        <div class="route-path"></div>
                                        <div class="route-dot arrival"></div>
                                    </div>
                                </div>
                                <div class="bus-features">
                                    <span class="feature">Type: <%= bus.getBusType() %></span>
                                    <span class="feature">Capacity: <%= bus.getCapacity() %></span>
                                </div>
                            </div>
                            <div class="bus-booking">
                                <div class="price-info">
                                    <span class="price">LKR <%= bus.getFarePerKm() %></span>
                                    <span class="per-seat">per km</span>
                                </div>
                                <div class="seats-info">
                                    <i class="fas fa-chair"></i>
                                    <span><%= bus.getCapacity() %> seats</span>
                                </div>
                                <form action="${pageContext.request.contextPath}/jsp/booking.jsp" method="post">
                                    <input type="hidden" name="busId" value="<%= bus.getBusId() %>" />
                                    <input type="hidden" name="route" value="<%= bus.getRoute() %>" />
                                    <input type="hidden" name="date" value="<%= session.getAttribute("travelDate") %>" />
                                    <input type="hidden" name="fromCity" value="<%= session.getAttribute("fromCity") %>" />
                                    <input type="hidden" name="toCity" value="<%= session.getAttribute("toCity") %>" />
                                    <input type="hidden" name="passengers" value="<%= session.getAttribute("passengers") %>" />
                                    <input type="hidden" name="totalPrice" value="<%= session.getAttribute("totalPrice") %>" />
                                    <input type="hidden" name="basePrice" value="<%= session.getAttribute("basePrice") %>" />
                                    <input type="hidden" name="busType" value="<%= bus.getBusType() %>" />
                                    <button class="book-btn" type="submit">
                                        <i class="fas fa-ticket-alt"></i> Book Now (LKR <%= String.format("%,.2f", (Double)session.getAttribute("basePrice")) %>)
                                    </button>
                                </form>
                            </div>
                        </div>
                    <%         }
                        } else if (buses != null && buses.isEmpty()) { %>
                        <div style="color: #333; font-weight: bold; margin-bottom: 1rem;">No buses found for this route.</div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>
    
    <%@ include file="includes/footer.jsp" %>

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
                const fromCity = document.getElementById('fromCity').value;
                const toCity = document.getElementById('toCity').value;

                if (fromCity === toCity) {
                    e.preventDefault();
                    alert('Please select different departure and destination cities');
                    return;
                }
                
                // Show loading
                const searchBtn = document.getElementById('searchBtn');
                searchBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Searching...';
                searchBtn.disabled = true;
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