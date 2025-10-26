<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="model.ActivityLog, java.util.List, java.text.SimpleDateFormat" %>
<%
    if (session.getAttribute("loggedInUser") == null || !"admin".equals(session.getAttribute("userRole"))) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
    
    List<ActivityLog> logs = (List<ActivityLog>) request.getAttribute("activityLogs");
    SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy HH:mm:ss");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Activity Intelligence Center - Premium Travel</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800;900&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 50%, #f093fb 100%);
            --neon-blue: linear-gradient(135deg, #00d4ff 0%, #090979 100%);
            --neon-pink: linear-gradient(135deg, #ff0844 0%, #ffb199 100%);
            --neon-green: linear-gradient(135deg, #00ff88 0%, #00b4db 100%);
            --neon-purple: linear-gradient(135deg, #a29bfe 0%, #6c5ce7 100%);
            --neon-orange: linear-gradient(135deg, #fdcb6e 0%, #e17055 100%);
            --cosmic-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 25%, #f093fb 50%, #f5576c 75%, #4facfe 100%);
            --glass-bg: rgba(255, 255, 255, 0.08);
            --glass-border: rgba(255, 255, 255, 0.12);
            --dark-glass: rgba(0, 0, 0, 0.1);
        }
        
        * { margin: 0; padding: 0; box-sizing: border-box; }
        
        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
            background-image: url('https://images.unsplash.com/photo-1451187580459-43490279c0fa?ixlib=rb-4.0.3&auto=format&fit=crop&w=2072&q=80');
            background-size: cover;
            background-position: center;
            background-attachment: fixed;
            min-height: 100vh;
            position: relative;
            overflow-x: hidden;
        }
        
        body::before {
            content: '';
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
            background: linear-gradient(135deg, rgba(102, 126, 234, 0.92), rgba(118, 75, 162, 0.88), rgba(240, 147, 251, 0.85));
            z-index: -1;
            animation: cosmicFlow 15s ease-in-out infinite;
        }
        
        @keyframes cosmicFlow {
            0%, 100% { background: linear-gradient(135deg, rgba(102, 126, 234, 0.92), rgba(118, 75, 162, 0.88)); }
            25% { background: linear-gradient(135deg, rgba(240, 147, 251, 0.88), rgba(245, 87, 108, 0.92)); }
            50% { background: linear-gradient(135deg, rgba(79, 172, 254, 0.88), rgba(0, 242, 254, 0.92)); }
            75% { background: linear-gradient(135deg, rgba(0, 255, 136, 0.88), rgba(0, 180, 219, 0.92)); }
        }
        
        .header {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            padding: 2rem 2.5rem;
            border-bottom: 1px solid var(--glass-border);
            position: relative;
            overflow: hidden;
        }
        
        .header::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 4px;
            background: var(--cosmic-gradient);
            animation: headerGlow 4s ease-in-out infinite;
        }
        
        @keyframes headerGlow {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.7; }
        }
        
        .header h1 {
            font-size: 2.5rem;
            font-weight: 900;
            background: var(--cosmic-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            display: flex;
            align-items: center;
            gap: 1rem;
            margin-bottom: 0.5rem;
        }
        
        .header h1 i {
            font-size: 2.2rem;
            animation: iconPulse 3s ease-in-out infinite;
        }
        
        @keyframes iconPulse {
            0%, 100% { transform: scale(1) rotate(0deg); }
            50% { transform: scale(1.1) rotate(10deg); }
        }
        
        .header p {
            color: rgba(255, 255, 255, 0.8);
            font-size: 1.1rem;
            font-weight: 500;
        }
        
        .container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 2rem;
        }
        
        .controls {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            flex-wrap: wrap;
            gap: 1rem;
        }
        
        .control-group {
            display: flex;
            gap: 1rem;
            align-items: center;
        }
        
        .btn {
            padding: 0.75rem 1.5rem;
            border: none;
            border-radius: 12px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            backdrop-filter: blur(15px);
            border: 1px solid var(--glass-border);
        }
        
        .btn-primary {
            background: var(--neon-blue);
            color: white;
        }
        
        .btn-success {
            background: var(--neon-green);
            color: white;
        }
        
        .btn-secondary {
            background: var(--glass-bg);
            color: white;
        }
        
        .btn:hover {
            transform: translateY(-2px) scale(1.05);
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.3);
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }
        
        .stat-card {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border-radius: 15px;
            padding: 1.5rem;
            border: 1px solid var(--glass-border);
            text-align: center;
            position: relative;
            overflow: hidden;
        }
        
        .stat-card::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 3px;
            background: var(--cosmic-gradient);
        }
        
        .stat-number {
            font-size: 2rem;
            font-weight: 900;
            color: white;
            margin-bottom: 0.5rem;
        }
        
        .stat-label {
            color: rgba(255, 255, 255, 0.8);
            font-weight: 600;
            text-transform: uppercase;
            font-size: 0.8rem;
            letter-spacing: 1px;
        }
        
        .logs-container {
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border-radius: 20px;
            overflow: hidden;
            border: 1px solid var(--glass-border);
            box-shadow: 0 25px 80px rgba(0, 0, 0, 0.2);
        }
        
        .table-header {
            background: rgba(0, 0, 0, 0.2);
            padding: 1.5rem;
            border-bottom: 1px solid var(--glass-border);
        }
        
        .table-header h3 {
            color: white;
            font-size: 1.3rem;
            font-weight: 700;
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }
        
        .logs-table {
            overflow-x: auto;
        }
        
        table {
            width: 100%;
            border-collapse: collapse;
        }
        
        th {
            background: rgba(0, 0, 0, 0.3);
            color: white;
            padding: 1rem 1.5rem;
            text-align: left;
            font-weight: 700;
            font-size: 0.9rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 1px solid var(--glass-border);
        }
        
        td {
            padding: 1rem 1.5rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.05);
            color: rgba(255, 255, 255, 0.9);
            font-weight: 500;
        }
        
        tr {
            transition: all 0.3s ease;
        }
        
        tr:hover {
            background: rgba(255, 255, 255, 0.05);
            transform: scale(1.01);
        }
        
        .status {
            padding: 0.4rem 1rem;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .status.SUCCESS {
            background: rgba(0, 255, 136, 0.2);
            color: #00ff88;
            border: 1px solid rgba(0, 255, 136, 0.3);
        }
        
        .status.FAILED {
            background: rgba(255, 8, 68, 0.2);
            color: #ff0844;
            border: 1px solid rgba(255, 8, 68, 0.3);
        }
        
        .status.WARNING {
            background: rgba(253, 203, 110, 0.2);
            color: #fdcb6e;
            border: 1px solid rgba(253, 203, 110, 0.3);
        }
        
        .activity-icon {
            width: 40px;
            height: 40px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1rem;
            margin-right: 1rem;
        }
        
        .activity-login { background: var(--neon-green); }
        .activity-logout { background: var(--neon-orange); }
        .activity-booking { background: var(--neon-blue); }
        .activity-profile { background: var(--neon-purple); }
        .activity-suspicious { background: var(--neon-pink); }
        
        .activity-cell {
            display: flex;
            align-items: center;
        }
        
        .activity-details {
            flex: 1;
        }
        
        .activity-name {
            font-weight: 700;
            color: white;
            margin-bottom: 0.25rem;
        }
        
        .activity-desc {
            font-size: 0.85rem;
            color: rgba(255, 255, 255, 0.6);
        }
        
        .timestamp {
            font-family: 'Courier New', monospace;
            font-size: 0.9rem;
            color: rgba(255, 255, 255, 0.7);
        }
        
        .username {
            font-weight: 700;
            color: #00d4ff;
        }
        
        .ip-address {
            font-family: 'Courier New', monospace;
            background: rgba(0, 0, 0, 0.2);
            padding: 0.25rem 0.5rem;
            border-radius: 6px;
            font-size: 0.85rem;
        }
        
        .no-logs {
            text-align: center;
            padding: 4rem 2rem;
            color: rgba(255, 255, 255, 0.6);
        }
        
        .no-logs i {
            font-size: 4rem;
            margin-bottom: 1rem;
            opacity: 0.3;
        }
        
        .dropdown {
            position: relative;
            display: inline-block;
        }
        
        .dropdown-toggle::after {
            content: '\f0d7';
            font-family: 'Font Awesome 6 Free';
            font-weight: 900;
            margin-left: 0.5rem;
        }
        
        .dropdown-menu {
            position: absolute;
            top: 100%;
            right: 0;
            background: var(--glass-bg);
            backdrop-filter: blur(30px);
            border: 1px solid var(--glass-border);
            border-radius: 12px;
            min-width: 200px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.3);
            z-index: 1000;
            display: none;
            margin-top: 0.5rem;
        }
        
        .dropdown-menu.show {
            display: block;
            animation: dropdownSlide 0.3s ease-out;
        }
        
        @keyframes dropdownSlide {
            0% { opacity: 0; transform: translateY(-10px); }
            100% { opacity: 1; transform: translateY(0); }
        }
        
        .dropdown-item {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            padding: 0.75rem 1rem;
            color: rgba(255, 255, 255, 0.9);
            text-decoration: none;
            transition: all 0.3s ease;
            border-radius: 8px;
            margin: 0.25rem;
        }
        
        .dropdown-item:hover {
            background: rgba(255, 255, 255, 0.1);
            color: white;
            transform: translateX(5px);
        }
        
        .dropdown-item i {
            width: 16px;
            text-align: center;
        }
        
        @media (max-width: 768px) {
            .container { padding: 1rem; }
            .header { padding: 1.5rem; }
            .header h1 { font-size: 1.8rem; }
            .controls { flex-direction: column; align-items: stretch; }
            .stats-grid { grid-template-columns: 1fr; }
            .logs-table { font-size: 0.9rem; }
            th, td { padding: 0.75rem; }
        }
    </style>
</head>
<body>
    <div class="header">
        <h1><i class="fas fa-satellite-dish"></i> Activity Intelligence Center</h1>
        <p>Real-time monitoring and analysis of all system activities</p>
    </div>
    
    <div class="container">
        <div class="controls">
            <div class="control-group">
                <a href="<%= request.getContextPath() %>/jsp/admin-dashboard.jsp" class="btn btn-secondary">
                    <i class="fas fa-arrow-left"></i> Command Center
                </a>
            </div>
            
            <div class="control-group">
                <button class="btn btn-success" onclick="location.reload()">
                    <i class="fas fa-sync-alt"></i> Refresh Data
                </button>
                <div class="dropdown">
                    <button class="btn btn-primary dropdown-toggle" onclick="toggleDropdown()">
                        <i class="fas fa-download"></i> Export
                    </button>
                    <div class="dropdown-menu" id="exportDropdown">
                        <a href="<%= request.getContextPath() %>/export-logs?format=csv" class="dropdown-item">
                            <i class="fas fa-file-csv"></i> Export as CSV
                        </a>
                        <a href="<%= request.getContextPath() %>/export-logs?format=json" class="dropdown-item">
                            <i class="fas fa-file-code"></i> Export as JSON
                        </a>
                    </div>
                </div>
            </div>
        </div>
        
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-number"><%= logs != null ? logs.size() : 0 %></div>
                <div class="stat-label">Total Activities</div>
            </div>
            <div class="stat-card">
                <div class="stat-number"><%= logs != null ? logs.stream().mapToInt(log -> "SUCCESS".equals(log.getStatus()) ? 1 : 0).sum() : 0 %></div>
                <div class="stat-label">Successful</div>
            </div>
            <div class="stat-card">
                <div class="stat-number"><%= logs != null ? logs.stream().mapToInt(log -> "FAILED".equals(log.getStatus()) ? 1 : 0).sum() : 0 %></div>
                <div class="stat-label">Failed</div>
            </div>
            <div class="stat-card">
                <div class="stat-number"><%= logs != null ? logs.stream().mapToInt(log -> "WARNING".equals(log.getStatus()) ? 1 : 0).sum() : 0 %></div>
                <div class="stat-label">Warnings</div>
            </div>
        </div>
        
        <div class="logs-container">
            <div class="table-header">
                <h3><i class="fas fa-stream"></i> Live Activity Stream</h3>
            </div>
            
            <div class="logs-table">
                <table>
                    <thead>
                        <tr>
                            <th><i class="fas fa-clock"></i> Timestamp</th>
                            <th><i class="fas fa-user"></i> User</th>
                            <th><i class="fas fa-bolt"></i> Activity</th>
                            <th><i class="fas fa-globe"></i> Location</th>
                            <th><i class="fas fa-flag"></i> Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (logs != null && !logs.isEmpty()) { %>
                            <% for (ActivityLog log : logs) { %>
                                <tr>
                                    <td class="timestamp"><%= dateFormat.format(log.getTimestamp()) %></td>
                                    <td class="username"><%= log.getUsername() %></td>
                                    <td>
                                        <div class="activity-cell">
                                            <div class="activity-icon <%= getActivityClass(log.getActivity()) %>">
                                                <i class="fas <%= getActivityIcon(log.getActivity()) %>"></i>
                                            </div>
                                            <div class="activity-details">
                                                <div class="activity-name"><%= getActivityName(log.getActivity()) %></div>
                                                <div class="activity-desc"><%= log.getActivity() %></div>
                                            </div>
                                        </div>
                                    </td>
                                    <td class="ip-address"><%= log.getIpAddress() %></td>
                                    <td>
                                        <span class="status <%= log.getStatus() %>">
                                            <i class="fas <%= getStatusIcon(log.getStatus()) %>"></i>
                                            <%= log.getStatus() %>
                                        </span>
                                    </td>
                                </tr>
                            <% } %>
                        <% } else { %>
                            <tr>
                                <td colspan="5" class="no-logs">
                                    <i class="fas fa-satellite-dish"></i>
                                    <h3>No Activity Detected</h3>
                                    <p>The system is monitoring for user activities...</p>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    
    <script>
        function toggleDropdown() {
            const dropdown = document.getElementById('exportDropdown');
            dropdown.classList.toggle('show');
        }
        
        // Close dropdown when clicking outside
        document.addEventListener('click', function(event) {
            const dropdown = document.getElementById('exportDropdown');
            const button = event.target.closest('.dropdown-toggle');
            
            if (!button && dropdown.classList.contains('show')) {
                dropdown.classList.remove('show');
            }
        });
        
        function showExportSuccess(format) {
            const notification = document.createElement('div');
            notification.style.cssText = `
                position: fixed;
                top: 20px;
                right: 20px;
                background: var(--neon-green);
                color: white;
                padding: 1rem 1.5rem;
                border-radius: 12px;
                z-index: 10000;
                animation: slideIn 0.3s ease-out;
            `;
            notification.innerHTML = `<i class="fas fa-check"></i> ${format.toUpperCase()} export completed!`;
            
            document.body.appendChild(notification);
            
            setTimeout(() => {
                notification.remove();
            }, 3000);
        }
        
        // Auto-refresh every 30 seconds
        let autoRefresh = setInterval(() => {
            location.reload();
        }, 30000);
        
        // Pause auto-refresh when dropdown is open
        document.getElementById('exportDropdown').addEventListener('show', () => {
            clearInterval(autoRefresh);
        });
        
        // Add CSS animation for slide in
        const style = document.createElement('style');
        style.textContent = `
            @keyframes slideIn {
                0% { transform: translateX(100%); opacity: 0; }
                100% { transform: translateX(0); opacity: 1; }
            }
        `;
        document.head.appendChild(style);
    </script>
    
    <%!
        private String getActivityClass(String activity) {
            if (activity.contains("LOGIN")) return "activity-login";
            if (activity.contains("LOGOUT")) return "activity-logout";
            if (activity.contains("BOOKING")) return "activity-booking";
            if (activity.contains("PROFILE") || activity.contains("PASSWORD")) return "activity-profile";
            if (activity.contains("SUSPICIOUS")) return "activity-suspicious";
            return "activity-login";
        }
        
        private String getActivityIcon(String activity) {
            if (activity.contains("LOGIN")) return "fa-sign-in-alt";
            if (activity.contains("LOGOUT")) return "fa-sign-out-alt";
            if (activity.contains("BOOKING")) return "fa-ticket-alt";
            if (activity.contains("PROFILE")) return "fa-user-edit";
            if (activity.contains("PASSWORD")) return "fa-key";
            if (activity.contains("SUSPICIOUS")) return "fa-exclamation-triangle";
            return "fa-bolt";
        }
        
        private String getActivityName(String activity) {
            if (activity.contains("LOGIN_SUCCESS")) return "User Login";
            if (activity.contains("LOGIN_FAILED")) return "Failed Login";
            if (activity.contains("LOGOUT")) return "User Logout";
            if (activity.contains("BOOKING")) return "Booking Activity";
            if (activity.contains("PROFILE")) return "Profile Update";
            if (activity.contains("PASSWORD")) return "Security Change";
            if (activity.contains("SUSPICIOUS")) return "Security Alert";
            return "System Activity";
        }
        
        private String getStatusIcon(String status) {
            switch (status) {
                case "SUCCESS": return "fa-check-circle";
                case "FAILED": return "fa-times-circle";
                case "WARNING": return "fa-exclamation-triangle";
                default: return "fa-info-circle";
            }
        }
    %>
</body>
</html>