<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!-- Admin Navigation Bar -->
<nav class="navbar">
    <div class="nav-container">
        <a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp" class="nav-brand">
            <i class="fas fa-bus"></i>
            Bus Management System
        </a>
        
        <ul class="nav-menu">
            <li><a href="${pageContext.request.contextPath}/jsp/admin-dashboard.jsp" class="nav-link <%= request.getRequestURI().contains("admin-dashboard") ? "active" : "" %>">Dashboard</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/user-management.jsp" class="nav-link <%= request.getRequestURI().contains("user-management") ? "active" : "" %>">Users</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/bus-info.jsp" class="nav-link <%= request.getRequestURI().contains("bus-info") ? "active" : "" %>">Fleet</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/schedule-management.jsp" class="nav-link <%= request.getRequestURI().contains("schedule-management") ? "active" : "" %>">Routes</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/booking-manager.jsp" class="nav-link <%= request.getRequestURI().contains("booking-manager") ? "active" : "" %>">Bookings</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/admin-feedback.jsp" class="nav-link <%= request.getRequestURI().contains("admin-feedback") ? "active" : "" %>">Feedback</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/route-optimization.jsp" class="nav-link <%= request.getRequestURI().contains("route-optimization") ? "active" : "" %>">Optimization</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/loyalty-management.jsp" class="nav-link <%= request.getRequestURI().contains("loyalty-management") ? "active" : "" %>">Loyalty</a></li>
            <li><a href="${pageContext.request.contextPath}/fleet-tracking" class="nav-link">Tracking</a></li>
            <li><a href="${pageContext.request.contextPath}/activity-logs" class="nav-link">Logs</a></li>
        </ul>
        
        <div class="user-menu">
            <div class="user-avatar">
                <%= session.getAttribute("userFullName") != null ? session.getAttribute("userFullName").toString().charAt(0) : "A" %>
            </div>
            <div class="user-info">
                <div class="user-name"><%= session.getAttribute("userFullName") %></div>
                <div class="user-role">Administrator</div>
            </div>
            <a href="${pageContext.request.contextPath}/logout" class="btn btn-danger btn-sm">
                Logout
            </a>
        </div>
    </div>
</nav>