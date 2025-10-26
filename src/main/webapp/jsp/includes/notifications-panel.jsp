<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.NotificationDAO" %>
<%@ page import="model.Notification" %>
<%@ page import="java.util.List" %>

<%
    String username = (String) session.getAttribute("loggedInUser");
    NotificationDAO notificationDAO = new NotificationDAO();
    List<Notification> notifications = notificationDAO.getNotificationsForUser(username);
    int unreadCount = 0;
    for (Notification notif : notifications) {
        if (!notif.isRead()) unreadCount++;
    }
%>

<div class="content-section">
    <div class="section-header">
        <h2>My Notifications</h2>
        <div class="badge notification-badge" id="unreadCount"><%= unreadCount %></div>
    </div>
    <div class="notification-list">
        <% if (notifications.isEmpty()) { %>
            <div class="no-notifications">
                <i class="fas fa-bell-slash"></i>
                <p>No notifications yet</p>
            </div>
        <% } else { %>
            <% for (Notification notification : notifications) { %>
                <div class="notification-item <%= !notification.isRead() ? "unread" : "" %>"
                     data-notification-id="<%= notification.getId() %>">
                    <div class="notification-icon">
                        <i class="fas fa-<%= notification.getType().equals("CONFIRMATION") ? "check-circle" : "bell" %>"></i>
                    </div>
                    <div class="notification-content">
                        <div class="notification-message"><%= notification.getMessage() %></div>
                        <div class="notification-time">
                            <%= notification.getCreatedAt().toString() %>
                        </div>
                    </div>
                </div>
            <% } %>
        <% } %>
    </div>
</div>

<style>
    .content-section {
        margin-bottom: 2rem;
    }
    
    .section-header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 1rem;
    }
    
    .notification-badge {
        background-color: #ef4444;
        color: white;
        padding: 0.25rem 0.75rem;
        border-radius: 9999px;
        font-size: 0.875rem;
        font-weight: 600;
    }
    
    .notification-list {
        display: flex;
        flex-direction: column;
        gap: 1rem;
    }
    
    .no-notifications {
        text-align: center;
        padding: 2rem;
        color: #6b7280;
    }
    
    .no-notifications i {
        font-size: 2rem;
        margin-bottom: 1rem;
    }
    
    .notification-item {
        display: flex;
        padding: 1rem;
        background: white;
        border-radius: 0.5rem;
        border: 1px solid #e5e7eb;
        gap: 1rem;
        transition: all 0.3s ease;
    }
    
    .notification-item.unread {
        background: #f0f9ff;
        border-left: 4px solid #3b82f6;
    }
    
    .notification-icon {
        width: 2.5rem;
        height: 2.5rem;
        border-radius: 50%;
        background: #3b82f6;
        color: white;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 1rem;
    }
    
    .notification-content {
        flex: 1;
    }
    
    .notification-message {
        color: #1f2937;
        margin-bottom: 0.5rem;
    }
    
    .notification-time {
        font-size: 0.875rem;
        color: #6b7280;
    }
</style>

<script>
    // Function to mark notification as read when clicked
    document.querySelectorAll('.notification-item.unread').forEach(item => {
        item.addEventListener('click', function() {
            const notificationId = this.dataset.notificationId;
            
            fetch('${pageContext.request.contextPath}/notifications', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: `notificationId=${notificationId}`
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    this.classList.remove('unread');
                    updateUnreadCount();
                }
            })
            .catch(error => console.error('Error marking notification as read:', error));
        });
    });
    
    // Function to update unread count
    function updateUnreadCount() {
        const unreadElements = document.querySelectorAll('.notification-item.unread');
        const badge = document.getElementById('unreadCount');
        badge.textContent = unreadElements.length;
        
        if (unreadElements.length === 0) {
            badge.style.display = 'none';
        }
    }
</script>