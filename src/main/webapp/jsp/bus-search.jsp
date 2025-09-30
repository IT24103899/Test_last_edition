<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bus Search</title>
    <link rel="stylesheet" href="../css/bus-search.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body>
    <div class="container">
        <div class="search-card">
            <h2><i class="fas fa-search"></i> Search Buses</h2>
            
            <form id="searchForm" class="search-form">
                <div class="form-row">
                    <div class="form-group">
                        <label>From</label>
                        <input type="text" id="fromCity" name="fromCity" placeholder="Departure City" required>
                    </div>
                    <div class="form-group">
                        <label>To</label>
                        <input type="text" id="toCity" name="toCity" placeholder="Destination City" required>
                    </div>
                </div>
                
                <div class="form-row">
                    <div class="form-group">
                        <label>Travel Date</label>
                        <input type="date" id="travelDate" name="travelDate" required>
                    </div>
                    <div class="form-group">
                        <label>Passengers</label>
                        <select id="passengers" name="passengers">
                            <option value="1">1 Passenger</option>
                            <option value="2">2 Passengers</option>
                            <option value="3">3 Passengers</option>
                            <option value="4">4 Passengers</option>
                            <option value="5">5+ Passengers</option>
                        </select>
                    </div>
                </div>
                
                <button type="submit" class="search-btn">
                    <i class="fas fa-search"></i> Search Buses
                </button>
            </form>
        </div>

        <div id="searchResults" class="results-section hidden">
            <h3>Available Buses</h3>
            <div id="busResults"></div>
        </div>
    </div>

    <script>
        // Set minimum date to today
        document.getElementById('travelDate').min = new Date().toISOString().split('T')[0];

        document.getElementById('searchForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const formData = new FormData(this);
            const searchData = Object.fromEntries(formData.entries());
            
            console.log('Searching buses:', searchData);
            
            fetch('/Test/search-buses', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify(searchData)
            })
            .then(response => response.json())
            .then(data => {
                displayResults(data.buses || []);
            })
            .catch(error => {
                console.error('Search error:', error);
                alert('Failed to search buses: ' + error.message);
            });
        });

        function displayResults(buses) {
            const resultsSection = document.getElementById('searchResults');
            const busResults = document.getElementById('busResults');
            
            if (buses.length === 0) {
                busResults.innerHTML = '<div class="no-results">No buses found for your search criteria.</div>';
            } else {
                busResults.innerHTML = buses.map(bus => `
                    <div class="bus-card">
                        <div class="bus-info">
                            <h4>${bus.busName}</h4>
                            <p><i class="fas fa-route"></i> ${bus.route}</p>
                            <p><i class="fas fa-clock"></i> ${bus.departureTime} - ${bus.arrivalTime}</p>
                        </div>
                        <div class="bus-details">
                            <p><i class="fas fa-chair"></i> ${bus.availableSeats} seats available</p>
                            <p class="price"><i class="fas fa-rupee-sign"></i> ${bus.price}</p>
                        </div>
                        <div class="bus-actions">
                            <button class="book-btn" onclick="selectBus(${bus.id})">
                                <i class="fas fa-ticket-alt"></i> Book Now
                            </button>
                        </div>
                    </div>
                `).join('');
            }
            
            resultsSection.classList.remove('hidden');
        }

        function selectBus(busId) {
            // Redirect to booking page
            window.location.href = `/Test/booking?busId=${busId}`;
        }
    </script>
</body>
</html>