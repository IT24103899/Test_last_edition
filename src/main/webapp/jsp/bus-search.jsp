<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bus Search</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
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
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Inter', sans-serif;
            background: linear-gradient(rgba(0,0,0,0.5), rgba(0,0,0,0.7)), 
                        url('https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?ixlib=rb-4.0.3&auto=format&fit=crop&w=2070&q=80') center/cover fixed;
            min-height: 100vh;
            color: var(--gray-800);
            position: relative;
        }
        body::before {
            content: '';
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            background: linear-gradient(45deg, rgba(30, 64, 175, 0.1) 0%, rgba(5, 150, 105, 0.1) 100%);
            pointer-events: none; z-index: 1;
        }
        .navbar {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-bottom: 1px solid var(--gray-200);
            padding: 1rem 0;
            position: sticky; top: 0; z-index: 1000;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
        }
        .nav-container {
            max-width: 1200px; margin: 0 auto; padding: 0 2rem;
            display: flex; justify-content: space-between; align-items: center;
        }
        .nav-brand {
            display: flex; align-items: center; gap: 0.75rem;
            font-size: 1.5rem; font-weight: 700; color: var(--primary); text-decoration: none;
        }
        .nav-menu { display: flex; list-style: none; gap: 2rem; align-items: center; }
        .nav-link {
            color: var(--gray-600); text-decoration: none; font-weight: 500;
            padding: 0.5rem 1rem; border-radius: 6px; transition: all 0.2s;
        }
        .nav-link:hover, .nav-link.active { color: var(--primary); background: rgba(30, 64, 175, 0.1); }
        .user-menu { display: flex; align-items: center; gap: 1rem; }
        .user-avatar {
            width: 40px; height: 40px; border-radius: 50%; background: var(--primary);
            display: flex; align-items: center; justify-content: center;
            color: var(--white); font-weight: 600;
        }
        .user-info { display: flex; flex-direction: column; }
        .user-name { font-weight: 600; color: var(--gray-800); }
        .user-role { font-size: 0.75rem; color: var(--gray-600); text-transform: uppercase; }
        .container {
            max-width: 1200px; margin: 0 auto; padding: 2rem;
            position: relative; z-index: 2;
        }
        .search-card {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-radius: 15px; padding: 2rem;
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
            border: 1px solid rgba(255, 255, 255, 0.3);
            margin-bottom: 2rem;
        }
        .search-card h2 {
            color: var(--primary); font-size: 1.5rem; font-weight: 700;
            margin-bottom: 1.5rem; display: flex; align-items: center; gap: 0.75rem;
        }
        .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 1rem; margin-bottom: 1rem; }
        .form-group label {
            display: block; color: var(--gray-800); font-weight: 600; margin-bottom: 0.5rem;
        }
        .form-group input, .form-group select {
            width: 100%; padding: 0.75rem; border: 2px solid var(--gray-300);
            border-radius: 6px; background: var(--white); color: var(--gray-800);
            font-size: 0.9rem; transition: all 0.3s ease;
        }
        .form-group input:focus, .form-group select:focus {
            outline: none; border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(30, 64, 175, 0.1);
        }
        .search-btn {
            background: var(--primary); color: white; border: none;
            padding: 1rem 2rem; border-radius: 8px; font-weight: 600;
            cursor: pointer; transition: all 0.3s ease;
            display: flex; align-items: center; gap: 0.75rem;
            font-size: 1rem; width: 100%; justify-content: center;
        }
        .search-btn:hover { background: var(--primary-dark); transform: translateY(-2px); }
        .results-section {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-radius: 15px; padding: 2rem;
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
            border: 1px solid rgba(255, 255, 255, 0.3);
        }
        .results-section h3 {
            color: var(--primary); font-size: 1.25rem; font-weight: 700; margin-bottom: 1.5rem;
        }
        .bus-card {
            background: var(--white); border-radius: 12px; padding: 1.5rem;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
            border: 1px solid var(--gray-200);
            margin-bottom: 1rem; display: grid;
            grid-template-columns: 1fr auto auto; gap: 1rem; align-items: center;
        }
        .bus-info h4 { color: var(--gray-900); font-weight: 600; margin-bottom: 0.5rem; }
        .bus-info p { color: var(--gray-600); font-size: 0.875rem; margin-bottom: 0.25rem; }
        .bus-details p { color: var(--gray-700); font-size: 0.875rem; margin-bottom: 0.25rem; }
        .price { color: var(--success); font-weight: 700; font-size: 1.1rem; }
        .book-btn {
            background: var(--success); color: white; border: none;
            padding: 0.75rem 1.5rem; border-radius: 6px; font-weight: 600;
            cursor: pointer; transition: all 0.3s ease;
            display: flex; align-items: center; gap: 0.5rem;
        }
        .book-btn:hover { background: #047857; transform: translateY(-2px); }
        .hidden { display: none; }
        .no-results {
            text-align: center; padding: 2rem; color: var(--gray-600);
            font-size: 1.1rem;
        }
        @media (max-width: 768px) {
            .form-row { grid-template-columns: 1fr; }
            .bus-card { grid-template-columns: 1fr; text-align: center; }
            .nav-menu { display: none; }
        }
    </style>
</head>
<body>
    <%@ include file="includes/passenger-navbar.jsp" %>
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
    
    <%@ include file="includes/footer.jsp" %>

</body>
</html>