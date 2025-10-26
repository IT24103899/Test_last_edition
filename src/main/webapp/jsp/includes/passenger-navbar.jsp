<!-- Passenger Navigation -->
<style>
.navbar {
    background: rgba(255, 255, 255, 0.95);
    backdrop-filter: blur(10px);
    border-bottom: 1px solid #e5e7eb;
    padding: 1rem 0;
    position: sticky;
    top: 0;
    z-index: 1000;
    box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
}
.nav-container {
    max-width: 1200px;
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
    color: #1e40af;
    text-decoration: none;
}
.nav-menu {
    display: flex;
    list-style: none;
    gap: 2rem;
    align-items: center;
}
.nav-link {
    color: #4b5563;
    text-decoration: none;
    font-weight: 500;
    padding: 0.5rem 1rem;
    border-radius: 6px;
    transition: all 0.2s;
}
.nav-link:hover, .nav-link.active {
    color: #1e40af;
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
    background: #1e40af;
    display: flex;
    align-items: center;
    justify-content: center;
    color: white;
    font-weight: 600;
}
.user-info {
    display: flex;
    flex-direction: column;
}
.user-name {
    font-weight: 600;
    color: #1f2937;
}
.user-role {
    font-size: 0.75rem;
    color: #4b5563;
    text-transform: uppercase;
}
@media (max-width: 768px) {
    .nav-menu { display: none; }
}
</style>
<nav class="navbar">
    <div class="nav-container">
        <a href="#" class="nav-brand">
            <i class="fas fa-bus"></i>
            Sri Lanka Bus
        </a>
        
        <ul class="nav-menu">
            <li><a href="${pageContext.request.contextPath}/jsp/passenger-dashboard.jsp" class="nav-link">Dashboard</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/bus-search.jsp" class="nav-link">Search Buses</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/booking-history.jsp" class="nav-link">My Bookings</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/my_profile.jsp" class="nav-link">Profile</a></li>
            <li><a href="${pageContext.request.contextPath}/jsp/feedback.jsp" class="nav-link">Feedback</a></li>
        </ul>
        
        <div class="user-menu">
            <div class="user-avatar">
                <%= session.getAttribute("userFullName") != null ? session.getAttribute("userFullName").toString().charAt(0) : "P" %>
            </div>
            <div class="user-info">
                <div class="user-name"><%= session.getAttribute("userFullName") != null ? session.getAttribute("userFullName") : "Passenger" %></div>
                <div class="user-role">Passenger</div>
            </div>
            <a href="${pageContext.request.contextPath}/logout" class="nav-link">
                <i class="fas fa-sign-out-alt"></i>
            </a>
        </div>
    </div>
</nav>