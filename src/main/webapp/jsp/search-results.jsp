<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <title>Available Buses</title>
    <link rel="stylesheet" href="../css/search-results.css">
</head>
<body>
    <h1>Available Buses for ${route} on ${date}</h1>
    
    <c:choose>
        <c:when test="${empty availableBuses}">
            <p>No available buses found for your search criteria.</p>
        </c:when>
        <c:otherwise>
            <div class="bus-list">
                <c:forEach var="bus" items="${availableBuses}">
                    <div class="bus-card">
                        <div class="bus-header">
                            <span class="bus-id">${bus.busId} - ${bus.model}</span>
                            <span class="status">Available</span>
                        </div>
                        
                        <div class="bus-details">
                            <div>
                                <p><strong>Route:</strong> ${bus.route}</p>
                                <p><strong>Capacity:</strong> ${bus.capacity} seats</p>
                            </div>
                            <div>
                                <p><strong>Next Maintenance:</strong> ${bus.nextMaintenance}</p>
                            </div>
                        </div>
                        
                        <div class="availability-message">
                            <p><strong>Your bus is available! Please book your bus now.</strong></p>
                            <a href="booking.jsp?busId=${bus.busId}&route=${bus.route}&date=${date}" 
                               class="book-btn">Book Now</a>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
    
    <p><a href="search-bus.jsp">← Back to Search</a></p>
</body>
</html>