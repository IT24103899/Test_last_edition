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
    <title>Bus Management</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin-dashboard.css">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        /* Navigation Bar Styles */
        .user-info {
            display: flex;
            align-items: center;
            gap: 15px;
            color: #2c3e50;
            font-weight: 600;
        }

        .user-info i {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            padding: 10px;
            border-radius: 50%;
            font-size: 1.2rem;
        }

        .role-badge {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            padding: 8px 16px;
            border-radius: 25px;
            font-size: 0.85rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .logout-btn {
            background: linear-gradient(135deg, #f093fb, #f5576c);
            color: white;
            padding: 10px 20px;
            border-radius: 25px;
            text-decoration: none;
            font-weight: 600;
            transition: all 0.3s ease;
        }

        .logout-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 25px rgba(245, 87, 108, 0.3);
        }

        .add-new-section {
            text-align: center;
            padding: 40px 20px;
            background: linear-gradient(135deg, #007bff, #0056b3);
            border-radius: 15px;
            margin: 30px 0;
            color: white;
        }

        .add-bus-btn {
            background: rgba(255, 255, 255, 0.2);
            color: white;
            border: 2px solid white;
            padding: 15px 30px;
            border-radius: 10px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
            display: inline-flex;
            align-items: center;
            gap: 10px;
        }

        .add-bus-btn:hover {
            background: white;
            color: #007bff;
            transform: translateY(-2px);
        }

        .filter-bar {
            display: flex;
            gap: 10px;
            margin: 20px 0;
            padding: 15px;
            background: white;
            border-radius: 10px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }

        .filter-btn {
            padding: 10px 15px;
            border: 2px solid #e9ecef;
            background: white;
            border-radius: 8px;
            cursor: pointer;
            font-size: 14px;
            font-weight: 600;
            color: #666;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .filter-btn:hover {
            border-color: #007bff;
            color: #007bff;
        }

        .filter-btn.active {
            background: #007bff;
            border-color: #007bff;
            color: white;
        }

        .bus-grid-container {
            max-height: 600px;
            overflow-y: auto;
            padding-right: 10px;
        }

        .bus-grid-container::-webkit-scrollbar {
            width: 8px;
        }

        .bus-grid-container::-webkit-scrollbar-track {
            background: #f1f1f1;
            border-radius: 10px;
        }

        .bus-grid-container::-webkit-scrollbar-thumb {
            background: #007bff;
            border-radius: 10px;
        }

        .bus-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 20px;
            padding: 10px 0;
        }

        .bus-card {
            background: white;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            overflow: hidden;
            transition: transform 0.3s;
            border-left: 4px solid #007bff;
        }

        .bus-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 25px rgba(0,0,0,0.15);
        }

        .bus-card.available { border-left-color: #28a745; }
        .bus-card.maintenance { border-left-color: #ffc107; }
        .bus-card.inactive { border-left-color: #dc3545; }

        .bus-header {
            padding: 15px 20px;
            background: #f8f9fa;
            border-bottom: 1px solid #eee;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .bus-header h4 {
            margin: 0;
            color: #333;
            font-size: 16px;
        }

        .bus-status {
            padding: 4px 10px;
            border-radius: 15px;
            font-size: 11px;
            font-weight: 600;
            text-transform: uppercase;
        }

        .status-available { background: #d4edda; color: #155724; }
        .status-maintenance { background: #fff3cd; color: #856404; }
        .status-inactive { background: #f8d7da; color: #721c24; }

        .bus-body {
            padding: 20px;
        }

        .bus-detail {
            display: flex;
            align-items: center;
            margin-bottom: 8px;
            color: #666;
            font-size: 14px;
        }

        .bus-detail i {
            width: 18px;
            color: #007bff;
            margin-right: 8px;
        }

        .bus-actions {
            padding: 15px 20px;
            background: #f8f9fa;
            display: flex;
            gap: 8px;
        }

        .btn-edit, .btn-delete {
            flex: 1;
            padding: 8px 12px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-size: 12px;
            font-weight: 600;
            transition: all 0.2s;
        }

        .btn-edit {
            background: #007bff;
            color: white;
        }

        .btn-edit:hover { background: #0056b3; }

        .btn-delete {
            background: #dc3545;
            color: white;
        }

        .btn-delete:hover { background: #c82333; }

        .modal {
            display: none;
            position: fixed;
            z-index: 1000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0,0,0,0.5);
        }

        .modal-content {
            background-color: white;
            margin: 5% auto;
            padding: 0;
            border-radius: 10px;
            width: 90%;
            max-width: 600px;
        }

        .modal-header {
            padding: 20px;
            background: #f8f9fa;
            border-bottom: 1px solid #eee;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .close {
            font-size: 24px;
            font-weight: bold;
            cursor: pointer;
            color: #666;
        }

        .modal-body {
            padding: 20px;
        }

        .form-row {
            display: flex;
            gap: 15px;
            margin-bottom: 15px;
        }

        .form-group {
            flex: 1;
        }

        .form-group label {
            display: block;
            margin-bottom: 5px;
            font-weight: 600;
            color: #333;
        }

        .form-group input, .form-group select {
            width: calc(100% - 22px);
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 14px;
            box-sizing: border-box;
        }

        .btn-save {
            background: #28a745;
            color: white;
            padding: 12px 25px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-weight: 600;
        }

        .btn-save:hover {
            background: #218838;
        }

        /* Additional styles from User Management */
        * { margin: 0; padding: 0; box-sizing: border-box; }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
        }

        .dashboard {
            display: flex;
            min-height: 100vh;
        }

        .sidebar {
            width: 280px;
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            box-shadow: 0 25px 50px rgba(0,0,0,0.1);
            border-right: 1px solid rgba(255,255,255,0.3);
        }

        .sidebar h2 {
            padding: 30px 25px;
            color: #2c3e50;
            font-size: 1.5rem;
            font-weight: 700;
            border-bottom: 1px solid rgba(102, 126, 234, 0.1);
            background: linear-gradient(135deg, #667eea, #764ba2);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .sidebar ul {
            list-style: none;
            padding: 20px 0;
        }

        .sidebar li {
            margin: 5px 15px;
        }

        .sidebar a {
            display: flex;
            align-items: center;
            padding: 15px 20px;
            color: #2c3e50;
            text-decoration: none;
            border-radius: 12px;
            transition: all 0.3s ease;
            font-weight: 500;
        }

        .sidebar a:hover, .sidebar a.active {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            transform: translateX(5px);
            box-shadow: 0 8px 25px rgba(102, 126, 234, 0.3);
        }

        .sidebar i {
            margin-right: 12px;
            width: 20px;
            text-align: center;
        }

        .main-content {
            flex: 1;
            padding: 30px;
            overflow-y: auto;
        }

        .header {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            padding: 25px 30px;
            border-radius: 20px;
            box-shadow: 0 25px 50px rgba(0,0,0,0.1);
            border: 1px solid rgba(255,255,255,0.3);
            margin-bottom: 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .header h1 {
            color: #2c3e50;
            font-size: 2rem;
            font-weight: 700;
            background: linear-gradient(135deg, #667eea, #764ba2);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }
    </style>
</head>
<body>
<div class="dashboard">
    <div class="sidebar">
        <h2><i class="fas fa-bus"></i> Bus System</h2>
        <ul>
            <li><a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp"><i class="fas fa-home"></i> Dashboard</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/user-management.jsp"><i class="fas fa-users"></i> User Management</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/bus-info.jsp" class="active"><i class="fas fa-bus"></i> Bus Management</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/schedule-management"><i class="fas fa-calendar"></i> Schedule Management</a></li>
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

        <!-- Add New Bus Section -->
        <div class="add-new-section">
            <h2><i class="fas fa-bus"></i> Manage Your Bus Fleet</h2>
            <p>Add new buses and manage your existing fleet</p>
            <button class="add-bus-btn" id="addBusBtn">
                <i class="fas fa-plus"></i>
                Add New Bus
            </button>
        </div>

        <!-- Filter Bar -->
        <div class="filter-bar">
            <button class="filter-btn active" data-status="all">
                <i class="fas fa-list"></i> All (<span id="count-all">0</span>)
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

        <!-- Bus Grid Container -->
        <div class="bus-grid-container">
            <div class="bus-grid" id="busGrid">
                <div style="text-align: center; padding: 40px; color: #666; grid-column: 1 / -1;">
                    <i class="fas fa-spinner fa-spin" style="font-size: 24px;"></i>
                    <p>Loading buses...</p>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Add/Edit Bus Modal -->
<div id="busModal" class="modal">
    <div class="modal-content">
        <div class="modal-header">
            <h3 id="modalTitle">Add New Bus</h3>
            <span class="close">&times;</span>
        </div>
        <div class="modal-body">
            <form id="busForm">
                <input type="hidden" id="editBusId" name="editBusId">
                <div class="form-row">
                    <div class="form-group">
                        <label>Bus Number</label>
                        <input type="text" id="busNumber" name="busNumber" placeholder="SL-011" required>
                    </div>
                    <div class="form-group">
                        <label>Model</label>
                        <input type="text" id="model" name="model" placeholder="Volvo B9R" required>
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Capacity</label>
                        <input type="number" id="capacity" name="capacity" placeholder="45" required>
                    </div>
                    <div class="form-group">
                        <label>Status</label>
                        <select id="status" name="status" required>
                            <option value="">Select Status</option>
                            <option value="available">Available</option>
                            <option value="maintenance">Maintenance</option>
                            <option value="inactive">Inactive</option>
                        </select>
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Route</label>
                        <input type="text" id="route" name="route" placeholder="Colombo - Kandy">
                    </div>
                </div>
                <button type="submit" class="btn-save" id="saveBtn">Save Bus</button>
            </form>
        </div>
    </div>
</div>

<script>
    let allBuses = [];
    let currentFilter = 'all';
    let isEditMode = false;

    document.addEventListener('DOMContentLoaded', function() {
        loadBuses();

        // Modal functionality
        const modal = document.getElementById('busModal');
        const addBtn = document.getElementById('addBusBtn');
        const closeBtn = document.querySelector('.close');

        addBtn.onclick = () => {
            openAddModal();
        };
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

        // Filter functionality
        document.querySelectorAll('.filter-btn').forEach(btn => {
            btn.addEventListener('click', function() {
                document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
                this.classList.add('active');
                currentFilter = this.dataset.status;
                filterBuses();
            });
        });

        // Form submission
        document.getElementById('busForm').addEventListener('submit', function(e) {
            e.preventDefault();

            const formData = new FormData(this);
            const params = new URLSearchParams();

            if (isEditMode) {
                params.append('busId', document.getElementById('editBusId').value);
                params.append('busNumber', formData.get('busNumber'));
                params.append('model', formData.get('model'));
                params.append('capacity', formData.get('capacity'));
                params.append('status', formData.get('status'));
                params.append('route', formData.get('route'));

                fetch('${pageContext.request.contextPath}/update-bus', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded'
                    },
                    body: params.toString()
                })
                    .then(response => response.json())
                    .then(data => {
                        if (data.success) {
                            alert('Bus updated successfully!');
                            modal.style.display = 'none';
                            resetForm();
                            loadBuses();
                        } else {
                            alert('Error: ' + (data.error || data.message));
                        }
                    })
                    .catch(error => {
                        console.error('Error:', error);
                        alert('Failed to update bus. Please try again.');
                    });
            } else {
                for (let [key, value] of formData.entries()) {
                    if (key !== 'editBusId') {
                        params.append(key, value);
                    }
                }

                fetch('${pageContext.request.contextPath}/add-bus', {
                    method: 'POST',
                    headers: {
                        'Content-Type': 'application/x-www-form-urlencoded'
                    },
                    body: params.toString()
                })
                    .then(response => response.json())
                    .then(data => {
                        if (data.success) {
                            alert('Bus added successfully!');
                            modal.style.display = 'none';
                            resetForm();
                            loadBuses();
                        } else {
                            alert('Error: ' + data.message);
                        }
                    })
                    .catch(error => {
                        console.error('Error:', error);
                        alert('Failed to add bus. Please try again.');
                    });
            }
        });
    });

    function loadBuses() {
        fetch('/Test/bus-data')
            .then(response => response.json())
            .then(data => {
                console.log('Received data:', data);
                allBuses = data.buses || [];
                updateCounts();
                filterBuses();
            })
            .catch(error => {
                console.error('Error:', error);
                document.getElementById('busGrid').innerHTML =
                    '<div style="text-align: center; padding: 40px; color: #dc3545; grid-column: 1 / -1;">Failed to load buses</div>';
            });
    }

    function updateCounts() {
        const counts = {
            all: allBuses.length,
            available: allBuses.filter(bus => bus.status === 'available').length,
            maintenance: allBuses.filter(bus => bus.status === 'maintenance').length,
            inactive: allBuses.filter(bus => bus.status === 'inactive').length
        };

        document.getElementById('count-all').textContent = counts.all;
        document.getElementById('count-available').textContent = counts.available;
        document.getElementById('count-maintenance').textContent = counts.maintenance;
        document.getElementById('count-inactive').textContent = counts.inactive;
    }

    function filterBuses() {
        let filteredBuses = allBuses;
        if (currentFilter !== 'all') {
            filteredBuses = allBuses.filter(bus => bus.status === currentFilter);
        }
        displayBuses(filteredBuses);
    }

    function displayBuses(buses) {
        const busGrid = document.getElementById('busGrid');
        console.log('Displaying buses:', buses);

        if (!buses || buses.length === 0) {
            busGrid.innerHTML = '<div style="text-align: center; padding: 40px; color: #666; grid-column: 1 / -1;">No buses found. Add your first bus!</div>';
            return;
        }

        let html = '';
        buses.forEach((bus, index) => {
            console.log('Processing bus', index, ':', bus);

            const status = (bus.status || 'available').toLowerCase();
            const busNumber = bus.busNumber || bus.busId || 'N/A';
            const model = bus.model || 'Unknown Model';
            const capacity = bus.capacity || 'N/A';
            const route = bus.route || 'No route assigned';

            html += '<div class="bus-card ' + status + '">';
            html += '<div class="bus-header">';
            html += '<h4>' + busNumber + '</h4>';
            html += '<span class="bus-status status-' + status + '">' + (bus.status || 'Available') + '</span>';
            html += '</div>';
            html += '<div class="bus-body">';
            html += '<div class="bus-detail"><i class="fas fa-bus"></i><strong>' + model + '</strong></div>';
            html += '<div class="bus-detail"><i class="fas fa-users"></i>' + capacity + ' seats</div>';
            html += '<div class="bus-detail"><i class="fas fa-route"></i>' + route + '</div>';
            html += '<div class="bus-detail"><i class="fas fa-calendar"></i>ID: ' + (bus.id || 'N/A') + '</div>';
            html += '</div>';
            html += '<div class="bus-actions">';
            html += '<button class="btn-edit" onclick="editBus(' + bus.id + ')"><i class="fas fa-edit"></i> Edit</button>';
            html += '<button class="btn-delete" onclick="deleteBus(' + bus.id + ')"><i class="fas fa-trash"></i> Delete</button>';
            html += '</div>';
            html += '</div>';
        });

        busGrid.innerHTML = html;
    }

    function openAddModal() {
        isEditMode = false;
        document.getElementById('modalTitle').textContent = 'Add New Bus';
        document.getElementById('saveBtn').textContent = 'Save Bus';
        document.getElementById('busModal').style.display = 'block';
        resetForm();
    }

    function resetForm() {
        document.getElementById('busForm').reset();
        document.getElementById('editBusId').value = '';
        isEditMode = false;
    }

    function editBus(id) {
        const bus = allBuses.find(b => b.id === id);
        if (bus) {
            isEditMode = true;
            document.getElementById('modalTitle').textContent = 'Edit Bus';
            document.getElementById('saveBtn').textContent = 'Update Bus';

            document.getElementById('editBusId').value = bus.id;
            document.getElementById('busNumber').value = bus.busNumber || bus.busId || '';
            document.getElementById('model').value = bus.model || '';
            document.getElementById('capacity').value = bus.capacity || '';
            document.getElementById('status').value = bus.status || '';
            document.getElementById('route').value = bus.route || '';

            document.getElementById('busModal').style.display = 'block';
        }
    }

    function deleteBus(id) {
        if (confirm('Are you sure you want to delete this bus?')) {
            fetch('${pageContext.request.contextPath}/delete-bus', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: 'busId=' + id
            })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        alert('Bus deleted successfully!');
                        loadBuses();
                    } else {
                        alert('Error: ' + (data.error || data.message));
                    }
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('Failed to delete bus. Please try again.');
                });
        }
    }
</script>
</body>
</html>