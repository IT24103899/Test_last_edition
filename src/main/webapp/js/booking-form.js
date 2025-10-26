document.getElementById('bookingForm').onsubmit = function(e) {
    e.preventDefault();
    
    var contact = document.getElementById('contact').value;
    var seatNumbers = document.getElementById('seatNumbers').value;
    var passengers = document.getElementById('passengers').value;
    
    if (!contact || !seatNumbers) {
        alert('Please fill in all required fields');
        return false;
    }
    
    var selectedSeats = seatNumbers.split(',');
    if (selectedSeats.length != parseInt(passengers)) {
        alert('Please select ' + passengers + ' seat(s) to match the number of passengers');
        return false;
    }
    
    var submitBtn = document.getElementById('proceedBtn');
    submitBtn.disabled = true;
    submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Processing...';
    
    var formData = new FormData(this);
    var pathParts = window.location.pathname.split('/');
    var contextPath = '/' + pathParts[1];
    
    fetch(contextPath + '/process-booking', {
        method: 'POST',
        body: new URLSearchParams(formData)
    })
    .then(function(response) { 
        if (!response.ok) {
            throw new Error('Network response was not ok');
        }
        return response.json(); 
    })
    .then(function(data) {
        if (data.success) {
            alert('Booking confirmed successfully!');
            window.location.href = contextPath + '/jsp/passenger-dashboard.jsp';
        } else {
            alert('Error: ' + (data.message || 'Failed to create booking'));
            submitBtn.disabled = false;
            submitBtn.innerHTML = '<i class="fas fa-check-circle"></i> Confirm Booking';
        }
    })
    .catch(function(error) {
        console.error('Error:', error);
        alert('Error creating booking. Please try again.');
        submitBtn.disabled = false;
        submitBtn.innerHTML = '<i class="fas fa-check-circle"></i> Confirm Booking';
    });
    
    return false;
};