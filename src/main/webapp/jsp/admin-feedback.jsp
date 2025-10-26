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
    <title>Feedback Center - Bus System</title>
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
        
        .content-card {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            border-radius: 15px;
            padding: 2rem;
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
            border: 1px solid rgba(255, 255, 255, 0.3);
            margin-bottom: 2rem;
        }
        
        .card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
            padding-bottom: 1rem;
            border-bottom: 1px solid var(--gray-200);
        }
        
        .card-header h2 {
            font-size: 1.25rem;
            font-weight: 600;
            color: var(--gray-900);
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }
        .feedback-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
            gap: 1.5rem;
        }
        
        .feedback-card {
            background: var(--white);
            border-radius: 12px;
            padding: 1.5rem;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
            border: 1px solid var(--gray-200);
            transition: all 0.3s ease;
        }
        
        .feedback-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
        }
        
        .feedback-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1rem;
            padding-bottom: 1rem;
            border-bottom: 1px solid #e5e7eb;
        }
        
        .rating-display {
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .stars {
            color: #fbbf24;
            font-size: 1.2rem;
        }
        
        .rating-number {
            font-weight: 600;
            color: #374151;
        }
        
        .feedback-type {
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
        }
        
        .feedback-type.complaint { background: #fee2e2; color: #dc2626; }
        .feedback-type.suggestion { background: #dbeafe; color: #2563eb; }
        .feedback-type.compliment { background: #dcfce7; color: #16a34a; }
        .feedback-type.service { background: #fef3c7; color: #d97706; }
        .feedback-type.general { background: #f3e8ff; color: #7c3aed; }
        
        .feedback-meta {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1rem;
            font-size: 0.875rem;
            color: #6b7280;
        }
        
        .user-name {
            font-weight: 600;
            color: #374151;
        }
        
        .feedback-text {
            background: #f9fafb;
            padding: 1rem;
            border-radius: 8px;
            margin: 1rem 0;
            border-left: 4px solid #3b82f6;
            font-style: italic;
            line-height: 1.6;
        }
        
        .admin-response {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 8px;
            padding: 1rem;
            margin-top: 1rem;
        }
        
        .admin-response-header {
            font-weight: 600;
            color: #16a34a;
            margin-bottom: 0.5rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .feedback-actions {
            display: flex;
            gap: 0.5rem;
            margin-top: 1rem;
        }
        
        .btn-respond, .btn-resolve, .btn-delete {
            padding: 0.5rem 1rem;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 0.875rem;
            font-weight: 500;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 0.25rem;
        }
        
        .btn-respond {
            background: #3b82f6;
            color: white;
        }
        
        .btn-resolve {
            background: #10b981;
            color: white;
        }
        
        .btn-delete {
            background: #ef4444;
            color: white;
        }
        
        .btn-respond:hover, .btn-resolve:hover, .btn-delete:hover {
            transform: translateY(-1px);
            opacity: 0.9;
        }
        
        .status-badge {
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
            margin-top: 1rem;
            display: inline-block;
        }
        
        .status-pending { background: #fef3c7; color: #d97706; }
        .status-reviewed { background: #dbeafe; color: #2563eb; }
        .status-resolved { background: #dcfce7; color: #16a34a; }
        
        .filter-buttons {
            display: flex;
            gap: 1rem;
            margin-bottom: 2rem;
            flex-wrap: wrap;
        }
        
        .filter-btn {
            padding: 0.75rem 1.5rem;
            border: 2px solid var(--gray-300);
            background: var(--white);
            color: var(--gray-700);
            border-radius: 8px;
            cursor: pointer;
            font-weight: 500;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .filter-btn.active {
            background: var(--primary);
            color: white;
            border-color: var(--primary);
        }
        
        .filter-btn:hover {
            border-color: var(--primary);
            color: var(--primary);
        }
        
        .filter-btn.active:hover {
            color: white;
        }
        
        .loading-container, .no-data {
            text-align: center;
            padding: 3rem;
            color: var(--gray-600);
            background: var(--white);
            border-radius: 12px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
        }
        
        .loading-spinner {
            font-size: 2rem;
            animation: spin 1s linear infinite;
            margin-bottom: 1rem;
            color: var(--primary);
        }
        
        @keyframes spin {
            from { transform: rotate(0deg); }
            to { transform: rotate(360deg); }
        }
        
        .harmful-content {
            border: 2px solid var(--danger) !important;
        }
        
        .harmful-warning {
            background: rgba(220, 38, 38, 0.1);
            border: 1px solid rgba(220, 38, 38, 0.2);
            border-radius: 8px;
            padding: 0.75rem;
            margin: 0.75rem 0;
            color: var(--danger);
            font-weight: 500;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        

        

        
        .feedback-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1rem;
            padding-bottom: 1rem;
            border-bottom: 1px solid var(--gray-200);
        }
        
        .rating-display {
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .stars {
            color: #fbbf24;
            font-size: 1.2rem;
        }
        
        .rating-number {
            font-weight: 600;
            color: var(--gray-800);
        }
        
        .feedback-type {
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
        }
        
        .feedback-type.complaint { background: #fee2e2; color: #dc2626; }
        .feedback-type.suggestion { background: #dbeafe; color: #2563eb; }
        .feedback-type.compliment { background: #dcfce7; color: #16a34a; }
        .feedback-type.service { background: #fef3c7; color: #d97706; }
        .feedback-type.general { background: #f3e8ff; color: #7c3aed; }
        
        .feedback-meta {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1rem;
            font-size: 0.875rem;
            color: var(--gray-600);
        }
        
        .user-name {
            font-weight: 600;
            color: var(--gray-800);
        }
        
        .feedback-text {
            background: var(--gray-50);
            padding: 1rem;
            border-radius: 8px;
            margin: 1rem 0;
            border-left: 4px solid var(--primary);
            font-style: italic;
            line-height: 1.6;
        }
        
        .admin-response {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            border-radius: 8px;
            padding: 1rem;
            margin-top: 1rem;
        }
        
        .admin-response-header {
            font-weight: 600;
            color: #16a34a;
            margin-bottom: 0.5rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        
        .feedback-actions {
            display: flex;
            gap: 0.5rem;
            margin-top: 1rem;
        }
        
        .btn-respond, .btn-resolve, .btn-delete {
            padding: 0.5rem 1rem;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-weight: 500;
            font-size: 0.875rem;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 0.25rem;
        }
        
        .btn-respond {
            background: var(--primary);
            color: white;
        }
        
        .btn-respond:hover {
            background: var(--primary-dark);
            transform: translateY(-1px);
        }
        
        .btn-resolve {
            background: var(--success);
            color: white;
        }
        
        .btn-resolve:hover {
            background: #047857;
            transform: translateY(-1px);
        }
        
        .btn-delete {
            background: var(--danger);
            color: white;
        }
        
        .btn-delete:hover {
            background: #dc2626;
            transform: translateY(-1px);
        }
        
        .status-badge {
            padding: 0.25rem 0.75rem;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            text-transform: uppercase;
            margin-top: 1rem;
            display: inline-block;
        }
        
        .status-pending { background: #fef3c7; color: #d97706; }
        .status-reviewed { background: #dbeafe; color: #2563eb; }
        .status-resolved { background: #dcfce7; color: #16a34a; }
        

        
        @keyframes spin {
            from { transform: rotate(0deg); }
            to { transform: rotate(360deg); }
        }
        
        /* Responsive Design */
        @media (max-width: 768px) {
            .admin-content {
                padding: 1rem;
            }
            
            .feedback-grid {
                grid-template-columns: 1fr;
            }
            
            .filter-buttons {
                flex-direction: column;
            }
        }
    </style>
</head>
<body>
    <%@ include file="includes/admin-navbar.jsp" %>
    
    <div class="admin-content">
        <div class="page-header">
            <h1><i class="fas fa-comment-dots"></i> Feedback Center</h1>
            <p>Manage customer feedback and support requests</p>
        </div>
        
        <div class="content-card">
            <div class="card-header">
                <h2><i class="fas fa-comments"></i> Customer Feedback</h2>
            </div>
            
            <div class="filter-buttons">
                <button class="filter-btn active" data-filter="all">
                    <i class="fas fa-globe"></i> All Feedback
                </button>
                <button class="filter-btn" data-filter="pending">
                    <i class="fas fa-clock"></i> Pending
                </button>
                <button class="filter-btn" data-filter="reviewed">
                    <i class="fas fa-eye"></i> Reviewed
                </button>
                <button class="filter-btn" data-filter="resolved">
                    <i class="fas fa-check-circle"></i> Resolved
                </button>
            </div>
            
            <div class="feedback-grid" id="feedbackGrid">
                <div class="loading-container">
                    <i class="fas fa-spinner loading-spinner"></i>
                    <p>Loading customer feedback...</p>
                </div>
            </div>
        </div>
    </div>

<script>
    let allFeedback = [];
    let currentFilter = 'all';
    
    document.addEventListener('DOMContentLoaded', function() {
        loadFeedback();
        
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
        console.log('Loading feedback...');
        fetch('${pageContext.request.contextPath}/get-feedback')
            .then(response => {
                console.log('Response status:', response.status);
                return response.json();
            })
            .then(data => {
                console.log('Received data:', data);
                allFeedback = data.feedback || [];
                console.log('Total feedback items:', allFeedback.length);
                filterFeedback();
            })
            .catch(error => {
                console.error('Error:', error);
                document.getElementById('feedbackGrid').innerHTML = 
                    '<div class="no-data"><i class="fas fa-exclamation-triangle"></i><p>Failed to load feedback data</p></div>';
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
            feedbackGrid.innerHTML = '<div class="no-data"><i class="fas fa-inbox"></i><p>No feedback found</p></div>';
            return;
        }
        
        let html = '';
        feedback.forEach(item => {
            const stars = '★'.repeat(item.rating) + '☆'.repeat(5 - item.rating);
            const date = new Date(item.createdAt).toLocaleDateString();
            const bookingInfo = (item.bookingId && item.bookingId > 0) ? 
                '<p><strong>Booking ID:</strong> #' + item.bookingId + '</p>' : '';
            
            const isHarmful = item.isHarmful || false;
            const harmfulReason = item.harmfulReason || '';
            const harmfulWarning = isHarmful ? 
                '<div class="harmful-warning"><i class="fas fa-exclamation-triangle"></i> <strong>Potentially Harmful Content:</strong> ' + harmfulReason + '</div>' : '';
            
            html += '<div class="feedback-card' + (isHarmful ? ' harmful-content' : '') + '">' +
                '<div class="feedback-header">' +
                    '<div class="rating-display">' +
                        '<span class="stars">' + stars + '</span>' +
                        '<span class="rating-number">' + item.rating + '/5</span>' +
                    '</div>' +
                    '<span class="feedback-type ' + (item.feedbackType || 'general').toLowerCase() + '">' + (item.feedbackType || 'General') + '</span>' +
                '</div>' +
                '<div class="feedback-body">' +
                    '<div class="feedback-meta">' +
                        '<div class="user-name">👤 ' + (item.userName || 'Anonymous') + '</div>' +
                        '<div>📅 ' + date + '</div>' +
                    '</div>' +
                    bookingInfo +
                    '<div class="feedback-text">' + (item.feedbackText || 'No feedback text') + '</div>' +
                    harmfulWarning +
                    (item.adminResponse ? 
                        '<div class="admin-response">' +
                            '<div class="admin-response-header"><i class="fas fa-user-shield"></i> Admin Response</div>' +
                            '<div>' + item.adminResponse + '</div>' +
                            '<small>Response Date: ' + (item.responseDate ? new Date(item.responseDate).toLocaleDateString() : 'N/A') + '</small>' +
                        '</div>' : '') +
                    '<div class="feedback-actions">' +
                        '<button onclick="respondToFeedback(' + item.id + ')" class="btn-respond">' +
                            '<i class="fas fa-reply"></i> Respond' +
                        '</button>' +
                        '<button onclick="markAsResolved(' + item.id + ')" class="btn-resolve">' +
                            '<i class="fas fa-check"></i> Resolve' +
                        '</button>' +
                        '<button onclick="deleteFeedback(' + item.id + ')" class="btn-delete">' +
                            '<i class="fas fa-trash"></i> Delete' +
                        '</button>' +
                    '</div>' +
                    '<div class="status-badge status-' + (item.status || 'pending') + '">' + (item.status || 'pending').toUpperCase() + '</div>' +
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
                    alert('✅ Response sent successfully!');
                    location.reload();
                } else {
                    alert('❌ Failed to send response: ' + (data.message || 'Unknown error'));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('❌ Failed to send response');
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
                    alert('✅ Feedback marked as resolved!');
                    location.reload();
                } else {
                    alert('❌ Failed to mark as resolved: ' + (data.message || 'Unknown error'));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('❌ Failed to mark as resolved');
            });
        }
    }
    
    function deleteFeedback(feedbackId) {
        if (confirm('Are you sure you want to delete this feedback?\n\nThis action cannot be undone and should only be used for harmful or inappropriate content.')) {
            fetch('${pageContext.request.contextPath}/respond-feedback', {
                method: 'POST',
                headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                body: 'action=delete&feedbackId=' + feedbackId
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('✅ Harmful feedback deleted successfully!');
                    location.reload();
                } else {
                    alert('❌ Failed to delete feedback: ' + (data.message || 'Unknown error'));
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('❌ Failed to delete feedback');
            });
        }
    }
</script>
    <%@ include file="includes/footer.jsp" %>

</body>
</html>