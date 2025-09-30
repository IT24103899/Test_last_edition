<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Booking Confirmation</title>
    <link rel="stylesheet" href="../css/booking-confirmation.css">
</head>
<body>
    <div class="confirmation">
        <div class="confirmation-header">
            <h1>Booking Confirmed!</h1>
            <p>Thank you for booking with us</p>
        </div>
        
        <div class="confirmation-id">
            Booking ID: ${bookingId}
        </div>
        
        <div class="booking-details">
            <div class="detail-row">
                <span>Bus ID:</span>
                <strong>${busId}</strong>
            </div>
            <div class="detail-row">
                <span>Route:</span>
                <strong>${route}</strong>
            </div>
            <div class="detail-row">
                <span>Travel Date:</span>
                <strong>${date}</strong>
            </div>
            <div class="detail-row">
                <span>Passengers:</span>
                <strong>${passengers}</strong>
            </div>
            <div class="detail-row">
                <span>Seats:</span>
                <strong>${seatNumbers}</strong>
            </div>
        </div>
        
        <p>A confirmation has been sent to your email. Please keep this booking ID for reference.</p>
        
        <div style="text-align: center; margin-top: 30px;">
            <a href="search-bus.jsp" class="btn-primary">Book Another Bus</a>
        </div>
    </div>
</body>
</html>