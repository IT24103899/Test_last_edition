<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
  <title>Bus Booking System - Schedules</title>
  <link rel="stylesheet" href="../css/style.css">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
</head>
<body>
<header>
  <div class="logo">Bus Booking System</div>
  <nav>
    <a href="index.jsp">Home</a>
    <a href="login.jsp">Login</a>
  </nav>
</header>
<section class="content-section">
  <h2>Bus Schedules</h2>
  <div class="filter">
    <input type="date" id="dateFilter" onchange="filterSchedules()">
    <select id="routeFilter" onchange="filterSchedules()">
      <option value="">All Routes</option>
      <option value="Colombo-Kandy">Colombo - Kandy</option>
      <option value="Kandy-Galle">Kandy - Galle</option>
    </select>
  </div>
  <table>
    <thead>
    <tr>
      <th>Route</th>
      <th>Departure</th>
      <th>Arrival</th>
      <th>Available Seats</th>
      <th>Action</th>
    </tr>
    </thead>
    <tbody id="scheduleTable">
    <tr>
      <td>Colombo - Kandy</td>
      <td>08:00 AM</td>
      <td>10:30 AM</td>
      <td>20</td>
      <td><a href="booking.jsp?route=Colombo-Kandy" class="btn small">Book</a></td>
    </tr>
    <tr>
      <td>Kandy - Galle</td>
      <td>01:00 PM</td>
      <td>04:00 PM</td>
      <td>15</td>
      <td><a href="booking.jsp?route=Kandy-Galle" class="btn small">Book</a></td>
    </tr>
    </tbody>
  </table>
</section>
<footer>
  <p>&copy; 2025 Sri Lanka Institute of Information Technology. All rights reserved.</p>
</footer>
<script src="../js/script.js"></script>
</body>
</html>