<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.BusDAO, model.Bus, java.util.List, java.util.ArrayList" %>
<%
    String userRole = (String) session.getAttribute("userRole");
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }

    // Load buses directly from DAO
    BusDAO busDAO = new BusDAO();
    List<Bus> buses = new ArrayList<>();
    try {
        buses = busDAO.getAllBuses();
        System.out.println("✅ Loaded " + buses.size() + " buses from database");
    } catch (Exception e) {
        System.err.println("❌ Error loading buses: " + e.getMessage());
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Fleet Management - Bus System</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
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
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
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
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: linear-gradient(45deg, rgba(30, 64, 175, 0.1) 0%, rgba(5, 150, 105, 0.1) 100%);
            pointer-events: none;
            z-index: 1;
        }
        
        /* Navbar Styles */
        .navbar {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-bottom: 1px solid var(--gray-200);
            padding: 1rem 0;
            position: sticky;
            top: 0;
            z-index: 1000;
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
            color: var(--primary);
            text-decoration: none;
        }
        
        .nav-menu {
            display: flex;
            list-style: none;
            gap: 1.5rem;
            align-items: center;
        }
        
        .nav-link {
            color: var(--gray-600);
            text-decoration: none;
            font-weight: 500;
            padding: 0.5rem 1rem;
            border-radius: 6px;
            transition: all 0.2s;
            font-size: 0.9rem;
        }
        
        .nav-link:hover, .nav-link.active {
            color: var(--primary);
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
            background: var(--primary);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--white);
            font-weight: 600;
        }
        
        .user-info {
            display: flex;
            flex-direction: column;
        }
        
        .user-name {
            font-weight: 600;
            color: var(--gray-800);
        }
        
        .user-role {
            font-size: 0.75rem;
            color: var(--gray-600);
            text-transform: uppercase;
        }
        
        .btn {
            padding: 0.5rem 1rem;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-weight: 500;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.2s;
            font-size: 0.875rem;
        }
        
        .btn-sm {
            padding: 0.375rem 0.75rem;
            font-size: 0.75rem;
        }
        
        .btn-danger {
            background: var(--danger);
            color: white;
        }
        
        .btn-danger:hover {
            background: #dc2626;
        }
        
        .admin-content {
            position: relative;
            z-index: 2;
            padding: 2rem;
            max-width: 1400px;
            margin: 0 auto;
        }
        
        .page-header {
            margin-bottom: 2rem;
        }
        
        .page-header h1 {
            font-size: 2rem;
            font-weight: 700;
            color: var(--white);
            margin-bottom: 0.5rem;
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }
        
        .page-header p {
            color: rgba(255, 255, 255, 0.8);
            font-size: 1.1rem;
        }
        .stats-section {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-radius: 15px;
            padding: 2rem;
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
            border: 1px solid rgba(255, 255, 255, 0.3);
            text-align: center;
            transition: all 0.3s ease;
        }
        
        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 12px 35px rgba(0, 0, 0, 0.2);
        }

        .stat-number {
            font-size: 2.5rem;
            font-weight: 700;
            margin: 1rem 0;
        }
        
        .stat-card.total .stat-number { color: var(--success); }
        .stat-card.active .stat-number { color: var(--primary); }
        .stat-card.maintenance .stat-number { color: var(--warning); }
        .stat-card.routes .stat-number { color: var(--danger); }

        .stat-label {
            color: var(--gray-600);
            font-weight: 600;
            font-size: 0.9rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .actions-section {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-radius: 15px;
            padding: 2rem;
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
            border: 1px solid rgba(255, 255, 255, 0.3);
            margin-bottom: 2rem;
        }

        .actions-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
        }

        .actions-header h2 {
            color: var(--gray-800);
            font-size: 1.5rem;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }
        
        .actions-header h2 i {
            color: var(--primary);
        }

        .add-bus-btn {
            background: var(--primary);
            color: white;
            border: none;
            padding: 1rem 2rem;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 0.75rem;
            font-size: 1rem;
        }

        .add-bus-btn:hover {
            background: var(--primary-dark);
            transform: translateY(-2px);
        }

        .search-filter {
            display: flex;
            gap: 1.5rem;
            margin-bottom: 2rem;
            flex-wrap: wrap;
        }

        .search-box {
            flex: 1;
            min-width: 300px;
            position: relative;
        }

        .search-box input {
            width: 100%;
            padding: 1rem 1.5rem 1rem 3.5rem;
            border: 2px solid var(--gray-300);
            border-radius: 8px;
            font-size: 1rem;
            background: var(--white);
            color: var(--gray-800);
            transition: all 0.3s ease;
        }
        
        .search-box input::placeholder {
            color: var(--gray-500);
        }

        .search-box input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(30, 64, 175, 0.1);
        }

        .search-box i {
            position: absolute;
            left: 1.25rem;
            top: 50%;
            transform: translateY(-50%);
            color: var(--gray-500);
            font-size: 1.1rem;
        }

        .filter-select {
            padding: 1rem 1.5rem;
            border: 2px solid var(--gray-300);
            border-radius: 8px;
            font-size: 1rem;
            background: var(--white);
            color: var(--gray-800);
            cursor: pointer;
            transition: all 0.3s ease;
            min-width: 180px;
        }
        
        .filter-select option {
            background: var(--white);
            color: var(--gray-800);
        }

        .filter-select:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(30, 64, 175, 0.1);
        }

        .buses-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
            gap: 1rem;
            padding: 0;
        }
        
        .bus-card {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-radius: 12px;
            padding: 1rem;
            border: 1px solid rgba(255, 255, 255, 0.3);
            transition: all 0.3s ease;
            cursor: pointer;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
        }
        
        .bus-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
        }
        
        .bus-icon {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.3rem;
            color: white;
            margin: 0 auto 1rem;
            transition: all 0.3s ease;
        }
        
        .bus-icon.active {
            background: var(--success);
        }
        
        .bus-icon.maintenance {
            background: var(--warning);
        }
        
        .bus-icon.inactive {
            background: var(--danger);
        }
        
        .bus-card:hover .bus-icon {
            transform: scale(1.1);
        }
        
        .bus-info {
            text-align: center;
            margin-bottom: 1rem;
            position: relative;
        }
        
        .bus-number {
            font-size: 0.95rem;
            font-weight: 700;
            color: var(--gray-800);
            margin-bottom: 0.4rem;
            letter-spacing: 0.2px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .bus-route {
            font-size: 0.75rem;
            color: var(--gray-600);
            margin-bottom: 0.75rem;
            font-weight: 500;
            letter-spacing: 0.1px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .status-tag {
            padding: 0.3rem 0.75rem;
            border-radius: 15px;
            font-size: 0.6rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            display: inline-block;
            margin-bottom: 0.75rem;
        }
        
        .bus-details {
            background: var(--gray-50);
            padding: 1rem;
            border-radius: 8px;
            margin: 1rem 0;
            font-size: 0.875rem;
            color: var(--gray-700);
        }
        
        .bus-details div {
            margin-bottom: 0.5rem;
        }
        
        .bus-details div:last-child {
            margin-bottom: 0;
        }

        .status-active { 
            background: rgba(5, 150, 105, 0.1);
            color: var(--success);
        }
        .status-maintenance { 
            background: rgba(217, 119, 6, 0.1);
            color: var(--warning);
        }
        .status-inactive { 
            background: rgba(220, 38, 38, 0.1);
            color: var(--danger);
        }

        .card-actions {
            display: flex;
            gap: 0.5rem;
            justify-content: center;
            margin-top: 0.5rem;
        }

        .btn-edit, .btn-delete {
            flex: 1;
            padding: 0.5rem 0.75rem;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 0.65rem;
            font-weight: 600;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.4rem;
            text-transform: uppercase;
            letter-spacing: 0.2px;
        }

        .btn-edit {
            background: var(--primary);
            color: white;
        }

        .btn-edit:hover {
            background: var(--primary-dark);
            transform: translateY(-2px);
        }

        .btn-delete {
            background: var(--danger);
            color: white;
        }

        .btn-delete:hover {
            background: #dc2626;
            transform: translateY(-2px);
        }

        /* Responsive Design */
        @media (max-width: 768px) {
            .admin-content {
                padding: 1rem;
            }
            
            .stats-section {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .search-filter {
                flex-direction: column;
            }
        }
        
        @media (max-width: 480px) {
            .stats-section {
                grid-template-columns: 1fr;
            }
        }
        
        /* Modal Styles */
        .modal {
            display: none;
            position: fixed;
            z-index: 2000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.5);
            backdrop-filter: blur(5px);
        }
        
        .modal-content {
            background: var(--white);
            margin: 2% auto;
            padding: 1.5rem;
            border-radius: 12px;
            width: 95%;
            max-width: 400px;
            max-height: 90vh;
            overflow-y: auto;
            position: relative;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.3);
        }
        
        @keyframes modalSlideIn {
            from {
                opacity: 0;
                transform: translateY(-50px) scale(0.9);
            }
            to {
                opacity: 1;
                transform: translateY(0) scale(1);
            }
        }
        
        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            padding-bottom: 1rem;
            border-bottom: 1px solid var(--glass-border);
        }
        
        .modal-title {
            color: var(--gray-800);
            font-size: 1.5rem;
            font-weight: 700;
        }
        
        .close-btn {
            background: none;
            border: none;
            color: var(--gray-500);
            font-size: 1.5rem;
            cursor: pointer;
            padding: 0.5rem;
            border-radius: 50%;
            transition: all 0.3s ease;
        }
        
        .close-btn:hover {
            background: var(--gray-100);
            color: var(--gray-800);
        }
        
        .form-group {
            margin-bottom: 1rem;
        }
        
        .form-group label {
            display: block;
            color: var(--gray-800);
            font-weight: 600;
            margin-bottom: 0.5rem;
        }
        
        .form-group input,
        .form-group select {
            width: 100%;
            padding: 0.75rem;
            border: 2px solid var(--gray-300);
            border-radius: 6px;
            background: var(--white);
            color: var(--gray-800);
            font-size: 0.9rem;
            transition: all 0.3s ease;
        }
        
        .form-group input:focus,
        .form-group select:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(30, 64, 175, 0.1);
        }
        
        .form-group select option {
            background: var(--white);
            color: var(--gray-800);
        }
        
        .modal-actions {
            display: flex;
            gap: 0.75rem;
            justify-content: flex-end;
            margin-top: 1.5rem;
        }
        
        .btn-save, .btn-cancel {
            padding: 0.75rem 1.5rem;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-weight: 600;
            font-size: 0.9rem;
            transition: all 0.3s ease;
        }
        
        .btn-save {
            background: var(--primary);
            color: white;
        }
        
        .btn-save:hover {
            background: var(--primary-dark);
        }
        
        .btn-cancel {
            background: var(--gray-200);
            color: var(--gray-800);
            border: 1px solid var(--gray-300);
        }
        
        .btn-cancel:hover {
            background: var(--gray-300);
        }
    </style>
</head>
<body>
    <%@ include file="includes/admin-navbar.jsp" %>
    
    <div class="admin-content">
        <div class="page-header">
            <h1><i class="fas fa-bus"></i> Fleet Management</h1>
            <p>Manage your bus fleet operations and vehicle information</p>
        </div>

            <div class="stats-section">
                <div class="stat-card total">
                    <div class="stat-number"><%= buses.size() %></div>
                    <div class="stat-label">Total Fleet</div>
                </div>
                <div class="stat-card active">
                    <div class="stat-number"><%= buses.stream().mapToInt(b -> "available".equalsIgnoreCase(b.getStatus()) ? 1 : 0).sum() %></div>
                    <div class="stat-label">Available Buses</div>
                </div>
                <div class="stat-card maintenance">
                    <div class="stat-number"><%= buses.stream().mapToInt(b -> "maintenance".equalsIgnoreCase(b.getStatus()) ? 1 : 0).sum() %></div>
                    <div class="stat-label">In Maintenance</div>
                </div>
                <div class="stat-card routes">
                    <div class="stat-number"><%= buses.stream().mapToInt(b -> "inactive".equalsIgnoreCase(b.getStatus()) ? 1 : 0).sum() %></div>
                    <div class="stat-label">Inactive Buses</div>
                </div>
            </div>

            <div class="actions-section">
                <div class="actions-header">
                    <h2><i class="fas fa-bus-alt"></i> Fleet Operations</h2>
                    <button class="add-bus-btn" id="addBusBtn">
                        <i class="fas fa-plus"></i> Deploy New Bus
                    </button>
                    <button onclick="testServlet()" style="padding: 1rem; background: #ff6b6b; color: white; border: none; border-radius: 15px; margin-left: 1rem;">
                        Test Servlet
                    </button>
                </div>

                <div class="search-filter">
                    <div class="search-box">
                        <i class="fas fa-search"></i>
                        <input type="text" id="searchInput" placeholder="Search fleet by bus number or route...">
                    </div>
                    <select class="filter-select" id="statusFilter">
                        <option value="">All Status</option>
                        <option value="available">Available</option>
                        <option value="maintenance">Maintenance</option>
                        <option value="inactive">Inactive</option>
                    </select>
                </div>
            </div>

            <div class="buses-grid" id="busesGrid">
                <% if (buses.isEmpty()) { %>
                <div style="grid-column: 1 / -1; text-align: center; padding: 3rem; background: rgba(255,255,255,0.95); border-radius: 12px; color: var(--gray-600);">
                    <i class="fas fa-bus" style="font-size: 3rem; margin-bottom: 1rem; color: var(--gray-400);"></i>
                    <h3>No buses found</h3>
                    <p>Click "Deploy New Bus" to add your first bus to the fleet.</p>
                </div>
                <% } else { %>
                <% for (Bus bus : buses) { %>
                <div class="bus-card <%= bus.getStatus() != null ? bus.getStatus().toLowerCase() : "active" %>" 
                     data-bus-id="<%= bus.getBusId() %>" 
                     data-bus-number="<%= bus.getBusNumber() != null ? bus.getBusNumber() : "Unknown" %>" 
                     data-bus-name="<%= bus.getBusName() != null ? bus.getBusName() : "" %>"
                     data-route="<%= bus.getRoute() != null ? bus.getRoute() : "No Route" %>" 
                     data-status="<%= bus.getStatus() != null ? bus.getStatus() : "available" %>"
                     data-model="<%= bus.getModel() != null ? bus.getModel() : "" %>"
                     data-capacity="<%= bus.getCapacity() %>">
                    
                    <div class="bus-icon <%= bus.getStatus() != null ? bus.getStatus().toLowerCase() : "active" %>">
                        <i class="fas fa-bus"></i>
                    </div>
                    
                    <div class="bus-info">
                        <div class="bus-number"><%= bus.getBusName() != null && !bus.getBusName().isEmpty() ? bus.getBusName() : bus.getBusId() %></div>
                        <div class="bus-route"><%= bus.getBusNumber() != null ? bus.getBusNumber() : "No Number" %></div>
                        
                        <span class="status-tag status-<%= bus.getStatus() != null ? bus.getStatus().toLowerCase() : "active" %>">
                            <%= bus.getStatus() != null ? bus.getStatus() : "Available" %>
                        </span>
                    </div>
                    
                    <div class="bus-details">
                        <div><strong>Model:</strong> <%= bus.getModel() != null ? bus.getModel() : "N/A" %></div>
                        <div><strong>Capacity:</strong> <%= bus.getCapacity() %> seats</div>
                    </div>
                    
                    <div class="card-actions">
                        <button class="btn-edit" data-bus-id="<%= bus.getBusId() %>">
                            <i class="fas fa-edit"></i> Modify
                        </button>
                        <button class="btn-delete" data-bus-id="<%= bus.getBusId() %>">
                            <i class="fas fa-trash"></i> Remove
                        </button>
                    </div>
                </div>
                <% } %>
                <% } %>
            </div>
        </div>
            
            <!-- Add Bus Modal -->
            <div id="addModal" class="modal">
                <div class="modal-content">
                    <div class="modal-header">
                        <h2 class="modal-title"><i class="fas fa-plus"></i> Deploy New Bus</h2>
                        <button class="close-btn" onclick="closeModal('addModal')">&times;</button>
                    </div>
                    
                    <form id="addBusForm">
                        <div class="form-group">
                            <label for="addBusId">Bus ID *</label>
                            <input type="text" id="addBusId" name="busId" placeholder="e.g., BUS-001" required readonly>
                        </div>
                        
                        <div class="form-group">
                            <label for="addBusName">Bus Name *</label>
                            <input type="text" id="addBusName" name="busName" placeholder="e.g., Express Deluxe" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="addBusNumber">Bus Number *</label>
                            <input type="text" id="addBusNumber" name="busNumber" placeholder="e.g., SL-AB-1234" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="addModel">Model *</label>
                            <input type="text" id="addModel" name="model" placeholder="e.g., Volvo B7R Premium" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="addCapacity">Capacity *</label>
                            <input type="number" id="addCapacity" name="capacity" min="1" max="100" value="40" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="addRoute">Route</label>
                            <input type="text" id="addRoute" name="route" placeholder="e.g., Colombo - Kandy">
                        </div>
                        
                        <div class="form-group">
                            <label for="addStatus">Status *</label>
                            <select id="addStatus" name="status" required>
                                <option value="available" selected>Available</option>
                                <option value="maintenance">Maintenance</option>
                                <option value="inactive">Inactive</option>
                            </select>
                        </div>
                        
                        <div class="modal-actions">
                            <button type="button" class="btn-cancel" onclick="closeModal('addModal')">Cancel</button>
                            <button type="submit" class="btn-save">Deploy Bus</button>
                        </div>
                    </form>
                </div>
            </div>
            
            <!-- Edit Bus Modal -->
            <div id="editModal" class="modal">
                <div class="modal-content">
                    <div class="modal-header">
                        <h2 class="modal-title"><i class="fas fa-bus"></i> Modify Bus Details</h2>
                        <button class="close-btn" onclick="closeModal('editModal')">&times;</button>
                    </div>
                    
                    <form id="editBusForm">
                        <input type="hidden" id="editBusId" name="busId">
                        
                        <div class="form-group">
                            <label for="editBusNumber">Bus Number *</label>
                            <input type="text" id="editBusNumber" name="busNumber" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="editBusName">Bus Name *</label>
                            <input type="text" id="editBusName" name="busName" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="editModel">Model *</label>
                            <input type="text" id="editModel" name="model" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="editCapacity">Capacity *</label>
                            <input type="number" id="editCapacity" name="capacity" min="1" max="100" required>
                        </div>
                        
                        <div class="form-group">
                            <label for="editRoute">Route</label>
                            <input type="text" id="editRoute" name="route">
                        </div>
                        
                        <div class="form-group">
                            <label for="editStatus">Status *</label>
                            <select id="editStatus" name="status" required>
                                <option value="available">Available</option>
                                <option value="maintenance">Maintenance</option>
                                <option value="inactive">Inactive</option>
                            </select>
                        </div>
                        
                        <div class="modal-actions">
                            <button type="button" class="btn-cancel" onclick="closeModal('editModal')">Cancel</button>
                            <button type="submit" class="btn-save">Save Changes</button>
                        </div>
                    </form>
                </div>
            </div>
    </div>

    <%@ include file="includes/footer.jsp" %>

    <script>
        // Search and filter functionality
        document.getElementById('searchInput').addEventListener('input', filterBuses);
        document.getElementById('statusFilter').addEventListener('change', filterBuses);

        function filterBuses() {
            const searchTerm = document.getElementById('searchInput').value.toLowerCase();
            const statusFilter = document.getElementById('statusFilter').value;
            const cards = document.querySelectorAll('.bus-card');

            cards.forEach(card => {
                const busNumber = card.dataset.busNumber.toLowerCase();
                const route = card.dataset.route.toLowerCase();
                const status = card.dataset.status.toLowerCase();

                const matchesSearch = !searchTerm ||
                    busNumber.includes(searchTerm) ||
                    route.includes(searchTerm);

                const matchesStatus = !statusFilter || status === statusFilter.toLowerCase();

                card.style.display = matchesSearch && matchesStatus ? 'block' : 'none';
            });
        }

        // Add bus functionality
        document.getElementById('addBusBtn').addEventListener('click', function() {
            // Generate a new bus ID
            const busCards = document.querySelectorAll('.bus-card');
            let maxId = 0;
            busCards.forEach(card => {
                const busId = card.dataset.busId;
                if (busId && busId.startsWith('BUS-')) {
                    const idNum = parseInt(busId.split('-')[1], 10);
                    if (!isNaN(idNum) && idNum > maxId) {
                        maxId = idNum;
                    }
                }
            });
            const newIdNum = maxId + 1;
            const newBusId = 'BUS-' + String(newIdNum).padStart(3, '0');
            
            document.getElementById('addBusId').value = newBusId;
            document.getElementById('addModal').style.display = 'block';
        });
        
        // Handle add form submission
        document.getElementById('addBusForm').addEventListener('submit', function(e) {
            e.preventDefault();
            console.log('📤 Add bus form submitted');
            
            const formData = new FormData(this);
            const params = new URLSearchParams();
            
            for (let [key, value] of formData.entries()) {
                params.append(key, value);
                console.log(`   ${key}: ${value}`);
            }
            
            console.log('🌐 Sending request to: ${pageContext.request.contextPath}/add-bus');
            
            // Add debug logging
            console.log('Sending data:', Object.fromEntries(params));
            
            fetch('${pageContext.request.contextPath}/add-bus', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: params.toString()
            })
            .then(response => {
                console.log('📥 Response status:', response.status);
                return response.json();
            })
            .then(data => {
                console.log('📋 Response data:', data);
                if (data.success) {
                    alert('✅ Bus deployed successfully!');
                    closeModal('addModal');
                    window.location.reload();
                } else {
                    alert('❌ Error: ' + (data.message || data.error || 'Failed to deploy bus'));
                }
            })
            .catch(error => {
                console.error('❌ Fetch error:', error);
                alert('❌ System error: Failed to deploy bus');
            });
        });
        
        // Debug function to test servlet connectivity
        function testServlet() {
            console.log('Testing servlet connectivity...');
            fetch('${pageContext.request.contextPath}/update-bus', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: 'busId=1&busNumber=TEST&status=Active'
            })
            .then(response => {
                console.log('Response status:', response.status);
                return response.text();
            })
            .then(data => {
                console.log('Response data:', data);
                alert('Servlet test result: ' + data);
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Error: ' + error.message);
            });
        }

        // Edit and delete functionality
        document.addEventListener('DOMContentLoaded', function() {
            document.querySelectorAll('.btn-edit').forEach(button => {
                button.addEventListener('click', function(e) {
                    // Pass the button element directly to the editBus function
                    editBus(this);
                });
            });

            document.querySelectorAll('.btn-delete').forEach(button => {
                button.addEventListener('click', function() {
                    const busId = this.getAttribute('data-bus-id');
                    if (confirm('⚠️ Are you sure you want to remove this bus from the fleet?')) {
                        deleteBus(busId);
                    }
                });
            });
        });
        
        function editBus(editButton) {
            const busId = editButton.getAttribute('data-bus-id');
            console.log('🔧 Edit bus function called for bus ID:', busId);

            const busCard = editButton.closest('.bus-card');
            if (!busCard) {
                console.error('❌ Bus card not found for ID:', busId);
                alert('Error: Bus card component not found. Please refresh the page.');
                return;
            }

            const busData = {
                busId: busCard.getAttribute('data-bus-id'), // string bus_id
                busNumber: busCard.getAttribute('data-bus-number'),
                busName: busCard.getAttribute('data-bus-name') || busCard.getAttribute('data-bus-number'), // Fallback
                route: busCard.getAttribute('data-route'),
                status: busCard.getAttribute('data-status'),
                model: busCard.getAttribute('data-model'),
                capacity: busCard.getAttribute('data-capacity')
            };

            console.log('📋 Bus data for edit:', busData);

            // Populate the form
            document.getElementById('editBusId').value = busData.busId;
            document.getElementById('editBusNumber').value = busData.busNumber || '';
            document.getElementById('editBusName').value = busData.busName || '';
            document.getElementById('editModel').value = busData.model || '';
            document.getElementById('editCapacity').value = busData.capacity || '';
            document.getElementById('editRoute').value = busData.route || '';
            document.getElementById('editStatus').value = busData.status || 'available';

            document.getElementById('editModal').style.display = 'block';
            console.log('✅ Edit modal opened');
        }
        
        function deleteBus(id) {
            console.log('🗑️ Delete bus function called with ID:', id);
            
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
                    const busCard = document.querySelector(`[data-bus-id="${id}"]`);
                    if (busCard) {
                        busCard.remove();
                    }
                    alert('✅ Bus removed successfully');
                } else {
                    alert('❌ Error: ' + (data.message || 'Failed to remove bus'));
                }
            })
            .catch(error => {
                console.error('❌ Delete error:', error);
                alert('❌ System error: Failed to remove bus');
            });
        }
        
        function closeModal(modalId) {
            document.getElementById(modalId).style.display = 'none';
        }
        
        // Handle edit form submission
        document.getElementById('editBusForm').addEventListener('submit', function(e) {
            e.preventDefault();
            console.log('📤 Edit form submitted');
            
            const formData = new FormData(this);
            const params = new URLSearchParams();
            
            for (let [key, value] of formData.entries()) {
                params.append(key, value);
                console.log(`   ${key}: ${value}`);
            }
            
            console.log('🌐 Sending request to: ${pageContext.request.contextPath}/update-bus');
            
            // Log the data being sent
            console.log('📤 Sending data:', Object.fromEntries(params));
            
            fetch('${pageContext.request.contextPath}/update-bus', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: params.toString()
            })
            .then(response => {
                console.log('📥 Response status:', response.status);
                if (!response.ok) {
                    throw new Error('Server returned ' + response.status + ' ' + response.statusText);
                }
                return response.json();
            })
            .then(data => {
                console.log('📋 Response data:', data);
                if (data.success) {
                    alert('✅ Bus updated successfully');
                    closeModal('editModal');
                    window.location.reload();
                } else {
                    alert('❌ Error: ' + (data.message || data.error || 'Failed to update bus'));
                }
            })
            .catch(error => {
                console.error('❌ Fetch error:', error);
                alert('❌ System error: ' + error.message);
            });
        });
        
        // Close modal when clicking outside
        window.onclick = function(event) {
            const addModal = document.getElementById('addModal');
            const editModal = document.getElementById('editModal');
            if (event.target === addModal) {
                closeModal('addModal');
            }
            if (event.target === editModal) {
                closeModal('editModal');
            }
        }
    </script>
</body>
</html>