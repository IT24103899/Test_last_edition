<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.BookingDAO, model.Booking, java.util.List" %>
<%
    // Check if user is logged in and is a passenger
    String userRole = (String) session.getAttribute("userRole");
    if (session.getAttribute("loggedInUser") == null || !"passenger".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
    
    String currentUser = (String) session.getAttribute("loggedInUser");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Message Center - Bus Booking System</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800;900&display=swap">
    <style>
        :root {
            --primary-blue: #2c3e50;
            --secondary-blue: #34495e;
            --accent-blue: #3498db;
            --light-gray: #ecf0f1;
            --dark-gray: #7f8c8d;
            --success-green: #27ae60;
            --warning-orange: #f39c12;
            --danger-red: #e74c3c;
            --white: #ffffff;
        }
        
        * { margin: 0; padding: 0; box-sizing: border-box; }
        
        body {
            font-family: 'Poppins', sans-serif;
            background: linear-gradient(rgba(44, 62, 80, 0.8), rgba(52, 73, 94, 0.8)), 
                        url('https://images.unsplash.com/photo-1557804506-669a67965ba0?ixlib=rb-4.0.3&auto=format&fit=crop&w=2074&q=80') center/cover fixed;
            min-height: 100vh;
            color: var(--white);
        }
        
        .message-center {
            max-width: 1200px;
            margin: 2rem auto;
            padding: 0 1rem;
            display: grid;
            grid-template-columns: 300px 1fr;
            gap: 2rem;
            min-height: calc(100vh - 4rem);
        }
        
        .header {
            grid-column: 1 / -1;
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            padding: 2rem;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .header h1 {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-blue);
        }
        
        .back-btn {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            padding: 0.75rem 1.5rem;
            background: var(--accent-blue);
            color: var(--white);
            text-decoration: none;
            border-radius: 8px;
            font-weight: 600;
            transition: all 0.3s ease;
        }
        
        .back-btn:hover {
            background: var(--primary-blue);
            transform: translateY(-2px);
        }
        
        .message-sidebar {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            border-radius: 20px;
            border: 1px solid rgba(255, 255, 255, 0.18);
            padding: 1.5rem;
            height: fit-content;
        }
        
        .message-filters {
            margin-bottom: 2rem;
        }
        
        .message-filters h3 {
            color: white;
            font-size: 1.1rem;
            font-weight: 700;
            margin-bottom: 1rem;
        }
        
        .filter-btn {
            display: block;
            width: 100%;
            padding: 0.75rem 1rem;
            margin-bottom: 0.5rem;
            background: rgba(255, 255, 255, 0.1);
            color: rgba(255, 255, 255, 0.8);
            border: none;
            border-radius: 12px;
            text-align: left;
            cursor: pointer;
            transition: all 0.3s ease;
            font-family: inherit;
            font-weight: 500;
        }
        
        .filter-btn:hover, .filter-btn.active {
            background: var(--neon-blue);
            color: white;
            transform: translateX(5px);
        }
        
        .filter-btn i {
            margin-right: 0.75rem;
            width: 16px;
        }
        
        .message-stats {
            background: rgba(255, 255, 255, 0.05);
            border-radius: 12px;
            padding: 1rem;
            margin-top: 1rem;
        }
        
        .stat-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 0.5rem 0;
            color: rgba(255, 255, 255, 0.8);
            font-size: 0.9rem;
        }
        
        .stat-count {
            background: var(--neon-green);
            color: white;
            padding: 0.25rem 0.5rem;
            border-radius: 12px;
            font-size: 0.8rem;
            font-weight: 600;
        }
        
        .message-content {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(25px);
            border-radius: 20px;
            border: 1px solid rgba(255, 255, 255, 0.18);
            padding: 2rem;
            overflow-y: auto;
            max-height: calc(100vh - 200px);
        }
        
        .message-list {
            display: flex;
            flex-direction: column;
            gap: 1rem;
        }
        
        .message-item {
            background: rgba(255, 255, 255, 0.1);
            border-radius: 16px;
            padding: 1.5rem;
            border: 1px solid rgba(255, 255, 255, 0.18);
            transition: all 0.3s ease;
            cursor: pointer;
            position: relative;
        }
        
        .message-item:hover {
            transform: translateY(-3px);
            background: rgba(255, 255, 255, 0.15);
            box-shadow: 0 10px 30px rgba(31, 38, 135, 0.3);
        }
        
        .message-item.unread {
            border-left: 4px solid var(--neon-green);
        }
        
        .message-item.unread::before {
            content: '';
            position: absolute;
            top: 1rem;
            right: 1rem;
            width: 8px;
            height: 8px;
            background: var(--neon-green);
            border-radius: 50%;
        }
        
        .message-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 1rem;
        }
        
        .message-type {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            text-transform: uppercase;
        }
        
        .message-type.booking { background: var(--neon-blue); color: white; }
        .message-type.reminder { background: var(--neon-pink); color: white; }
        .message-type.promotion { background: var(--neon-green); color: white; }
        .message-type.system { background: linear-gradient(135deg, #fdcb6e 0%, #e17055 100%); color: white; }
        
        .message-time {
            color: rgba(255, 255, 255, 0.6);
            font-size: 0.8rem;
            font-weight: 500;
        }
        
        .message-title {
            color: white;
            font-size: 1.1rem;
            font-weight: 700;
            margin-bottom: 0.5rem;
        }
        
        .message-preview {
            color: rgba(255, 255, 255, 0.8);
            font-size: 0.9rem;
            line-height: 1.5;
            margin-bottom: 1rem;
        }
        
        .message-actions {
            display: flex;
            gap: 0.5rem;
        }
        
        .action-btn {
            padding: 0.5rem 1rem;
            border: none;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            font-family: inherit;
        }
        
        .action-btn.primary {
            background: var(--neon-blue);
            color: white;
        }
        
        .action-btn.secondary {
            background: rgba(255, 255, 255, 0.1);
            color: rgba(255, 255, 255, 0.8);
            border: 1px solid rgba(255, 255, 255, 0.2);
        }
        
        .action-btn:hover {
            transform: translateY(-2px) scale(1.05);
        }
        
        .empty-state {
            text-align: center;
            padding: 3rem;
            color: rgba(255, 255, 255, 0.6);
            min-height: 200px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
        }
        
        .empty-state i {
            font-size: 4rem;
            margin-bottom: 1rem;
            opacity: 0.5;
        }
        
        .empty-state h3 {
            font-size: 1.5rem;
            margin-bottom: 0.5rem;
            color: rgba(255, 255, 255, 0.8);
        }
        
        .fa-spin {
            animation: fa-spin 2s infinite linear;
        }
        
        @keyframes fa-spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(359deg); }
        }
        
        @media (max-width: 768px) {
            .message-center {
                grid-template-columns: 1fr;
                gap: 1rem;
                margin: 1rem auto;
            }
            
            .message-sidebar {
                order: 2;
            }
            
            .message-content {
                order: 1;
            }
        }
    </style>
</head>
<body>
    <%@ include file="includes/passenger-navbar.jsp" %>
    
    <div class="message-center">
        <div class="header">
            <h1><i class="fas fa-envelope"></i> Message Center</h1>
            <a href="${pageContext.request.contextPath}/jsp/passenger-dashboard.jsp" class="back-btn">
                <i class="fas fa-arrow-left"></i> Back to Dashboard
            </a>
        </div>
        
        <div class="message-sidebar">
            <div class="message-filters">
                <h3>Message Types</h3>
                <button class="filter-btn active" data-filter="all">
                    <i class="fas fa-inbox"></i> All Messages
                </button>
                <button class="filter-btn" data-filter="booking">
                    <i class="fas fa-ticket-alt"></i> Booking Updates
                </button>
                <button class="filter-btn" data-filter="reminder">
                    <i class="fas fa-bell"></i> Reminders
                </button>
                <button class="filter-btn" data-filter="promotion">
                    <i class="fas fa-tag"></i> Promotions
                </button>
                <button class="filter-btn" data-filter="system">
                    <i class="fas fa-cog"></i> System Alerts
                </button>
            </div>
            
            <div class="message-stats">
                <div class="stat-item">
                    <span>Total Messages</span>
                    <span class="stat-count" id="totalMessages">0</span>
                </div>
                <div class="stat-item">
                    <span>Unread</span>
                    <span class="stat-count" id="unreadMessages">0</span>
                </div>
                <div class="stat-item">
                    <span>This Week</span>
                    <span class="stat-count" id="weekMessages">0</span>
                </div>
            </div>
        </div>
        
        <div class="message-content">
            <div class="message-list" id="messageList">
                <!-- Messages will be loaded here -->
            </div>
        </div>
    </div>
    
    <script>
        let allMessages = [];
        let currentFilter = 'all';
        
        document.addEventListener('DOMContentLoaded', function() {
            console.log('Message Center loaded');
            
            // Show loading state
            document.getElementById('messageList').innerHTML = `
                <div class="empty-state">
                    <i class="fas fa-spinner fa-spin"></i>
                    <h3>Loading Messages...</h3>
                    <p>Please wait while we fetch your messages</p>
                </div>
            `;
            
            setupFilters();
            loadMessages();
            
            // Auto-refresh every 30 seconds
            setInterval(loadMessages, 30000);
        });
        
        function setupFilters() {
            document.querySelectorAll('.filter-btn').forEach(btn => {
                btn.addEventListener('click', function() {
                    document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
                    this.classList.add('active');
                    currentFilter = this.dataset.filter;
                    filterMessages();
                });
            });
        }
        
        function loadMessages() {
            console.log('Loading messages...');
            
            // First try to load from booking API, then add sample messages
            fetch('${pageContext.request.contextPath}/get-user-bookings')
                .then(response => response.json())
                .then(data => {
                    console.log('Booking data received:', data);
                    allMessages = [];
                    
                    // Add booking messages
                    if (data.bookings && data.bookings.length > 0) {
                        data.bookings.forEach(booking => {
                            allMessages.push({
                                id: 'booking_' + booking.bookingId,
                                type: 'booking',
                                title: 'Booking ' + booking.status,
                                preview: booking.route + ' - ' + booking.passengers + ' passenger(s) - LKR ' + parseFloat(booking.totalFare).toFixed(2),
                                time: new Date(booking.travelDate).toLocaleDateString(),
                                timestamp: new Date(booking.travelDate).getTime(),
                                unread: booking.status === 'CONFIRMED',
                                data: booking
                            });
                        });
                    }
                    
                    // Always add sample messages for realistic experience
                    addSampleMessages();
                    
                    // Sort by most recent first
                    allMessages.sort((a, b) => new Date(b.timestamp || b.time) - new Date(a.timestamp || a.time));
                    
                    updateStats();
                    filterMessages();
                })
                .catch(error => {
                    console.error('Error loading booking messages:', error);
                    allMessages = [];
                    // Still add sample messages even if booking API fails
                    addSampleMessages();
                    updateStats();
                    filterMessages();
                });
        }
        
        function addSampleMessages() {
            console.log('Adding sample messages');
            const now = new Date();
            const sampleMessages = [
                {
                    id: 'reminder_1',
                    type: 'reminder',
                    title: 'Upcoming Journey Reminder',
                    preview: 'Your bus departs in 2 hours from Colombo to Kandy. Please arrive at the station 30 minutes early.',
                    time: new Date(now.getTime() - 2 * 60 * 60 * 1000).toLocaleString(),
                    timestamp: new Date(now.getTime() - 2 * 60 * 60 * 1000).getTime(),
                    unread: true
                },
                {
                    id: 'promotion_1',
                    type: 'promotion',
                    title: 'Special Weekend Discount!',
                    preview: 'Get 20% off on all weekend bookings. Use code WEEKEND20. Valid until Sunday midnight.',
                    time: new Date(now.getTime() - 1 * 24 * 60 * 60 * 1000).toLocaleString(),
                    timestamp: new Date(now.getTime() - 1 * 24 * 60 * 60 * 1000).getTime(),
                    unread: false
                },
                {
                    id: 'system_1',
                    type: 'system',
                    title: 'System Maintenance Notice',
                    preview: 'Our booking system will undergo maintenance on Sunday 2:00 AM - 4:00 AM. Online bookings will be temporarily unavailable.',
                    time: new Date(now.getTime() - 3 * 24 * 60 * 60 * 1000).toLocaleString(),
                    timestamp: new Date(now.getTime() - 3 * 24 * 60 * 60 * 1000).getTime(),
                    unread: false
                },
                {
                    id: 'booking_welcome',
                    type: 'booking',
                    title: 'Welcome to Bus Booking System!',
                    preview: 'Thank you for joining us! Your account has been successfully created. Start booking your journeys today.',
                    time: new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000).toLocaleString(),
                    timestamp: new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000).getTime(),
                    unread: false
                }
            ];
            
            allMessages = allMessages.concat(sampleMessages);
            console.log('Sample messages added. Total messages:', allMessages.length);
        }
        
        function updateStats() {
            const total = allMessages.length;
            const unread = allMessages.filter(m => m.unread).length;
            const weekAgo = new Date();
            weekAgo.setDate(weekAgo.getDate() - 7);
            const thisWeek = allMessages.filter(m => {
                const msgDate = new Date(m.timestamp || m.time);
                return msgDate >= weekAgo;
            }).length;
            
            document.getElementById('totalMessages').textContent = total;
            document.getElementById('unreadMessages').textContent = unread;
            document.getElementById('weekMessages').textContent = thisWeek;
        }
        
        function filterMessages() {
            const filtered = currentFilter === 'all' ? 
                allMessages : 
                allMessages.filter(m => m.type === currentFilter);
            
            displayMessages(filtered);
        }
        
        function displayMessages(messages) {
            console.log('Displaying messages:', messages.length);
            const messageList = document.getElementById('messageList');
            
            if (!messages || messages.length === 0) {
                messageList.innerHTML = `
                    <div class="empty-state">
                        <i class="fas fa-inbox"></i>
                        <h3>No Messages Found</h3>
                        <p>No messages available at the moment</p>
                    </div>
                `;
                return;
            }
            
            const html = messages.map(message => `
                <div class="message-item ${message.unread ? 'unread' : ''}" onclick="markAsRead('${message.id}')">
                    <div class="message-header">
                        <span class="message-type ${message.type}">
                            <i class="fas fa-${getTypeIcon(message.type)}"></i>
                            ${message.type}
                        </span>
                        <span class="message-time">${message.time}</span>
                    </div>
                    <div class="message-title">${message.title}</div>
                    <div class="message-preview">${message.preview}</div>
                    <div class="message-actions">
                        <button class="action-btn primary" onclick="event.stopPropagation(); viewMessage('${message.id}')">
                            <i class="fas fa-eye"></i> View Details
                        </button>
                        ${message.unread ? 
                            '<button class="action-btn secondary" onclick="event.stopPropagation(); markAsRead(\'' + message.id + '\')"><i class="fas fa-check"></i> Mark Read</button>' : 
                            '<button class="action-btn secondary" onclick="event.stopPropagation(); markAsUnread(\'' + message.id + '\')"><i class="fas fa-envelope"></i> Mark Unread</button>'
                        }
                    </div>
                </div>
            `).join('');
            
            messageList.innerHTML = html;
        }
        
        function getTypeIcon(type) {
            const icons = {
                booking: 'ticket-alt',
                reminder: 'bell',
                promotion: 'tag',
                system: 'cog'
            };
            return icons[type] || 'envelope';
        }
        
        function markAsRead(messageId) {
            const message = allMessages.find(m => m.id === messageId);
            if (message) {
                message.unread = false;
                updateStats();
                filterMessages();
            }
        }
        
        function markAsUnread(messageId) {
            const message = allMessages.find(m => m.id === messageId);
            if (message) {
                message.unread = true;
                updateStats();
                filterMessages();
            }
        }
        
        function viewMessage(messageId) {
            const message = allMessages.find(m => m.id === messageId);
            if (message) {
                alert('Message Details:\n\n' + 
                      'Type: ' + message.type.toUpperCase() + '\n' +
                      'Title: ' + message.title + '\n' +
                      'Time: ' + message.time + '\n\n' +
                      'Content: ' + message.preview);
                markAsRead(messageId);
            }
        }
    </script>
    <%@ include file="includes/footer.jsp" %>

</body>
</html>