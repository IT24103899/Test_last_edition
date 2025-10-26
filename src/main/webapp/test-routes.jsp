<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="dao.RoutePriceDAO" %>
<%@ page import="model.RoutePrice" %>
<%@ page import="java.util.List" %>

<!DOCTYPE html>
<html>
<head>
    <title>Test Route Prices</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        table { border-collapse: collapse; width: 100%; }
        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
        th { background-color: #f4f4f4; }
        .success { color: green; }
        .error { color: red; }
    </style>
</head>
<body>
    <h1>Route Prices Test</h1>
    
    <%
        RoutePriceDAO routePriceDAO = new RoutePriceDAO();
        String message = "";
        List<RoutePrice> routes = null;
        
        try {
            routes = routePriceDAO.getAllRoutes();
            message = "<p class='success'>Successfully connected to database and retrieved " + routes.size() + " routes!</p>";
        } catch (Exception e) {
            message = "<p class='error'>Error: " + e.getMessage() + "</p>";
        }
    %>
    
    <%= message %>
    
    <% if (routes != null && !routes.isEmpty()) { %>
        <table>
            <tr>
                <th>ID</th>
                <th>From</th>
                <th>To</th>
                <th>Base Price (LKR)</th>
                <th>Distance (km)</th>
                <th>Est. Time</th>
            </tr>
            <% for (RoutePrice route : routes) { %>
                <tr>
                    <td><%= route.getId() %></td>
                    <td><%= route.getFromCity() %></td>
                    <td><%= route.getToCity() %></td>
                    <td>LKR <%= String.format("%,.2f", route.getBasePrice()) %></td>
                    <td><%= route.getDistanceKm() %></td>
                    <td><%= route.getEstimatedTime() %></td>
                </tr>
            <% } %>
        </table>
    <% } %>
</body>
</html>