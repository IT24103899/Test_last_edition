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

<!-- Add/Edit Bus Modal -->
<div id="busModal" class="modal">
    <div class="modal-content">
        <div class="modal-header">
            <h3 id="modalTitle"><i class="fas fa-plus"></i> Add New Bus</h3>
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
                <button type="submit" class="btn-save" id="saveBtn">
                    <i class="fas fa-save"></i> Save Bus
                </button>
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
        setupEventListeners();
    });

    function setupEventListeners() {
        const modal = document.getElementById('busModal');
        const addBtn = document.getElementById('addBusBtn');
        const closeBtn = document.querySelector('.close');

        addBtn.onclick = () => openAddModal();
        closeBtn.onclick = () => closeModal();
        window.onclick = (event) => {
            if (event.target == modal) closeModal();
        };

        document.querySelectorAll('.filter-btn').forEach(btn => {
            btn.addEventListener('click', function() {
                document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
                this.classList.add('active');
                currentFilter = this.dataset.status;
                filterBuses();
            });
        });

        document.getElementById('busForm').addEventListener('submit', handleFormSubmit);
    }

    function loadBuses() {
        console.log('Loading buses from server...');
        fetch('/Test/bus-data')
            .then(response => response.json())
            .then(data => {
                console.log('Received data:', data);
                if (data.error) {
                    console.error('Error loading buses:', data.error);
                    allBuses = [];
                } else {
                    allBuses = data.buses || [];
                    updateCounts(data.counts);
                }
                filterBuses();
            })
            .catch(error => {
                console.error('Failed to load buses:', error);
                allBuses = [];
                filterBuses();
            });
    }

    function updateCounts(counts) {
        if (counts) {
            document.getElementById('count-all').textContent = counts.total || 0;
            document.getElementById('count-available').textContent = counts.available || 0;
            document.getElementById('count-maintenance').textContent = counts.maintenance || 0;
            document.getElementById('count-inactive').textContent = counts.inactive || 0;
        }
    }

    function filterBuses() {
        let filteredBuses = currentFilter === 'all' ? allBuses : allBuses.filter(bus => bus.status === currentFilter);
        displayBuses(filteredBuses);
    }

    function displayBuses(buses) {
        const busGrid = document.getElementById('busGrid');
        console.log('displayBuses called with:', buses);

        if (!buses || buses.length === 0) {
            busGrid.innerHTML = '<div class="loading"><i class="fas fa-bus"></i><p>No buses found. Add your first bus!</p></div>';
            return;
        }

        busGrid.innerHTML = buses.map(bus => {
            console.log('Processing bus:', bus);
            const busNumber = bus.busNumber || bus.busId || 'BUS-' + bus.id;
            const model = bus.model || 'Standard Bus';
            const capacity = bus.capacity || 40;
            const status = bus.status || 'available';
            const route = bus.route || 'Route not assigned';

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

    function openAddModal() {
        isEditMode = false;
        document.getElementById('modalTitle').innerHTML = '<i class="fas fa-plus"></i> Add New Bus';
        document.getElementById('saveBtn').innerHTML = '<i class="fas fa-save"></i> Save Bus';
        document.getElementById('busModal').style.display = 'block';
        resetForm();
    }

    function closeModal() {
        document.getElementById('busModal').style.display = 'none';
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
            document.getElementById('modalTitle').innerHTML = '<i class="fas fa-edit"></i> Edit Bus';
            document.getElementById('saveBtn').innerHTML = '<i class="fas fa-save"></i> Update Bus';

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
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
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

    function handleFormSubmit(e) {
        e.preventDefault();
        const formData = new FormData(e.target);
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
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: params.toString()
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Bus updated successfully!');
                    closeModal();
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
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: params.toString()
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Bus added successfully!');
                    closeModal();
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
    }
</script>
</body>
</html>