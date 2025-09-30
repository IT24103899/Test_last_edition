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
    <title>Feedback Management</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin-dashboard.css">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        .feedback-grid {
            display: grid;
            gap: 20px;
            margin-top: 20px;
        }
        
        .feedback-card {
            background: white;
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
            overflow: hidden;
            transition: transform 0.3s;
        }
        
        .feedback-card:hover {
            transform: translateY(-5px);
        }
        
        .feedback-header {
            padding: 20px;
            background: #f8f9fa;
            border-bottom: 1px solid #eee;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .rating-display {
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .stars {
            color: #ffc107;
            font-size: 18px;
        }
        
        .feedback-type {
            background: #667eea;
            color: white;
            padding: 4px 12px;
            border-radius: 15px;
            font-size: 12px;
            text-transform: uppercase;
        }
        
        .feedback-body {
            padding: 20px;
        }
        
        .feedback-meta {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 15px;
            padding-top: 15px;
            border-top: 1px solid #eee;
            font-size: 14px;
            color: #666;
        }
        
        .status-badge {
            padding: 4px 12px;
            border-radius: 15px;
            font-size: 12px;
            font-weight: 600;
        }
        
        .status-pending { background: #fff3cd; color: #856404; }
        .status-reviewed { background: #d4edda; color: #155724; }
        .status-resolved { background: #d1ecf1; color: #0c5460; }
        
        .feedback-actions {
            margin-top: 15px;
            display: flex;
            gap: 10px;
        }
        
        .btn-respond, .btn-resolve {
            padding: 8px 16px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 14px;
            font-weight: 600;
            transition: all 0.3s;
        }
        
        .btn-respond {
            background: #007bff;
            color: white;
        }
        
        .btn-respond:hover {
            background: #0056b3;
        }
        
        .btn-resolve {
            background: #28a745;
            color: white;
        }
        
        .btn-resolve:hover {
            background: #1e7e34;
        }
        
        .admin-response {
            background: #f8f9fa;
            padding: 15px;
            border-left: 4px solid #007bff;
            margin-top: 15px;
            border-radius: 4px;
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
            padding: 8px 16px;
            border: 2px solid #e9ecef;
            background: white;
            border-radius: 8px;
            cursor: pointer;
            font-size: 14px;
            font-weight: 600;
            color: #666;
            transition: all 0.3s;
        }
        
        .filter-btn:hover, .filter-btn.active {
            border-color: #667eea;
            background: #667eea;
            color: white;
        }
    </style>
</head>
<body>
<div class="dashboard">
    <div class="sidebar">
        <h2>Bus Booking System</h2>
        <ul>
            <li><a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp"><i class="fas fa-home"></i> Dashboard</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/user-management.jsp"><i class="fas fa-users"></i> User Management</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/bus-info.jsp"><i class="fas fa-bus"></i> Bus Management</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/admin-feedback.jsp" class="active"><i class="fas fa-comments"></i> Feedback</a></li>
            <li><a href="${pageContext.request.contextPath}/logout"><i class="fas fa-sign-out-alt"></i> Logout</a></li>
        </ul>
    </div>

    <div class="main-content">
        <div class="header" style="margin-bottom: 30px;">
            <h1><i class="fas fa-comments"></i> Customer Feedback</h1>
        </div>

        <div class="filter-bar">
            <button class="filter-btn active" data-filter="all">All Feedback</button>
            <button class="filter-btn" data-filter="pending">Pending</button>
            <button class="filter-btn" data-filter="reviewed">Reviewed</button>
            <button class="filter-btn" data-filter="resolved">Resolved</button>
        </div>

        <div class="feedback-grid" id="feedbackGrid">
            <div style="text-align: center; padding: 40px; color: #666;">
                <i class="fas fa-spinner fa-spin" style="font-size: 24px;"></i>
                <p>Loading feedback...</p>
            </div>
        </div>
    </div>
</div>

<script>
    let allFeedback = [];
    let currentFilter = 'all';
    
    document.addEventListener('DOMContentLoaded', function() {
        loadFeedback();
        
        // Filter functionality
        document.querySelectorAll('.filter-btn').forEach(btn => {
            btn.addEventListener('click', function() {
                document.querySelectorAll('.filter-btn').forEach(b => b.classList.remove('active'));
                this.classList.add('active');
                currentFilter = this.dataset.filter;
                filterFeedback();
            });
        });
    });
    
    function loadFeedback() {
        fetch('${pageContext.request.contextPath}/get-feedback')
            .then(response => response.json())
            .then(data => {
                allFeedback = data.feedback || [];
                filterFeedback();
            })
            .catch(error => {
                console.error('Error:', error);
                document.getElementById('feedbackGrid').innerHTML = 
                    '<div style="text-align: center; padding: 40px; color: #dc3545;">Failed to load feedback</div>';
            });
    }
    
    function filterFeedback() {
        let filteredFeedback = allFeedback;
        if (currentFilter !== 'all') {
            filteredFeedback = allFeedback.filter(feedback => feedback.status === currentFilter);
        }
        displayFeedback(filteredFeedback);
    }
    
    function displayFeedback(feedback) {
        const feedbackGrid = document.getElementById('feedbackGrid');
        
        if (!feedback || feedback.length === 0) {
            feedbackGrid.innerHTML = '<div style="text-align: center; padding: 40px; color: #666;">No feedback found</div>';
            return;
        }
        
        let html = '';
        feedback.forEach(item => {
            const stars = '★'.repeat(item.rating) + '☆'.repeat(5 - item.rating);
            const date = new Date(item.createdAt).toLocaleDateString();
            const bookingInfo = (item.bookingId && item.bookingId > 0) ? '<p><strong>Booking ID:</strong> ' + item.bookingId + '</p>' : '';
            
            html += '<div class="feedback-card">' +
                '<div class="feedback-header">' +
                    '<div class="rating-display">' +
                        '<span class="stars">' + stars + '</span>' +
                        '<span>' + item.rating + '/5</span>' +
                    '</div>' +
                    '<span class="feedback-type">' + item.feedbackType + '</span>' +
                '</div>' +
                '<div class="feedback-body">' +
                    '<p><strong>From:</strong> ' + (item.userName || 'Anonymous') + '</p>' +
                    bookingInfo +
                    '<p>' + item.feedbackText + '</p>' +
                    (item.adminResponse ? 
                        '<div class="admin-response"><strong>Admin Response:</strong> ' + item.adminResponse + 
                        '<br><small>Responded on: ' + (item.responseDate ? new Date(item.responseDate).toLocaleDateString() : 'N/A') + '</small></div>' 
                        : '') +
                    '<div class="feedback-actions">' +
                        '<button onclick="respondToFeedback(' + item.id + ')" class="btn-respond">' +
                            '<i class="fas fa-reply"></i> Respond' +
                        '</button>' +
                        '<button onclick="markAsResolved(' + item.id + ')" class="btn-resolve">' +
                            '<i class="fas fa-check"></i> Mark Resolved' +
                        '</button>' +
                    '</div>' +
                    '<div class="feedback-meta">' +
                        '<span>' + date + '</span>' +
                        '<span class="status-badge status-' + item.status + '">' + item.status + '</span>' +
                    '</div>' +
                '</div>' +
            '</div>';
        });
        
        feedbackGrid.innerHTML = html;
    }
    
    function respondToFeedback(feedbackId) {
        const response = prompt("Enter your response:");
        if (response && response.trim()) {
            fetch('${pageContext.request.contextPath}/respond-feedback', {
                method: 'POST',
                headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                body: 'action=respond&feedbackId=' + feedbackId + '&adminResponse=' + encodeURIComponent(response)
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Response sent successfully!');
                    location.reload();
                } else {
                    alert('Failed to send response: ' + (data.message || 'Unknown error'));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Failed to send response');
            });
        }
    }
    
    function markAsResolved(feedbackId) {
        if (confirm('Mark this feedback as resolved?')) {
            fetch('${pageContext.request.contextPath}/respond-feedback', {
                method: 'POST',
                headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                body: 'action=resolve&feedbackId=' + feedbackId
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Feedback marked as resolved!');
                    location.reload();
                } else {
                    alert('Failed to mark as resolved: ' + (data.message || 'Unknown error'));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Failed to mark as resolved');
            });
        }
    }
</script>
</body>
</html>