// Booking manager specific functions
function selectBusForBooking(busData) {
    console.log('Selected bus data:', busData);
    
    // Store bus data for price calculation
    window.selectedBusData = busData;
    
    // Update form fields
    document.getElementById('selectedBusId').value = busData.busId;
    document.getElementById('selectedRoute').value = busData.route;
    
    // Get passengers from URL or session, fallback to 1
    const urlParams = new URLSearchParams(window.location.search);
    const passengers = urlParams.get('passengers') || '1';
    document.getElementById('seats').value = passengers;
    
    // Highlight and scroll to pricing section
    const section = document.querySelector('.section.pricing');
    section.style.animation = 'none';
    section.offsetHeight; // Trigger reflow
    section.style.animation = 'highlight 2s';
    section.scrollIntoView({ behavior: 'smooth', block: 'center' });
    
    // Show success message
    showNotification('Bus selected: ' + busData.model + ' for route: ' + busData.route, 'success');
    
    // Auto-trigger price calculation
    setTimeout(calculatePrice, 100);
}

function calculatePrice() {
    const seats = document.getElementById('seats').value;
    const button = event ? event.target : null;
    
    if (!selectedBusData || !seats) {
        showNotification('Please select a bus and enter number of seats', 'error');
        return;
    }
    
    if (button) setButtonLoading(button, true);
    
    // Calculate estimated distance based on route
    const routeLower = selectedBusData.route.toLowerCase();
    const distance = routeLower.includes('long') ? 200 : 
                    routeLower.includes('express') ? 150 : 100;
    
    // Calculate base price using fare per km
    const basePrice = Math.round(selectedBusData.farePerKm * distance);
    
    // Apply dynamic multipliers
    const isPeak = checkPeakHour(new Date());
    const peakMult = isPeak ? 1.2 : 1.0; // 20% extra for peak hours
    
    // Calculate demand level based on seats
    const seatsNum = parseInt(seats);
    const demandInfo = seatsNum > 4 ? { level: 'High', mult: 1.15 } :
                      seatsNum > 2 ? { level: 'Medium', mult: 1.1 } :
                                   { level: 'Normal', mult: 1.0 };
    
    // Calculate final prices
    const seatPrice = Math.round(basePrice * peakMult * demandInfo.mult);
    const totalPrice = seatPrice * seatsNum;
    
    // Format currency
    const formatPrice = num => num.toLocaleString('en-LK', {
        style: 'currency',
        currency: 'LKR'
    });
    
    // Update display
    setTimeout(() => {
        if (button) setButtonLoading(button, false);
        
        const priceResult = document.getElementById('priceResult');
        priceResult.style.display = 'block';
        priceResult.innerHTML = `
            <div style="background: var(--gray-50); border-radius: 12px; padding: 2rem;">
                <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 1.5rem;">
                    <div>
                        <div style="font-size: 2.5rem; font-weight: 800; color: var(--success);">
                            ${formatPrice(seatPrice)}
                        </div>
                        <div style="color: var(--gray-600); font-size: 0.9rem;">per seat</div>
                    </div>
                    <div style="text-align: right;">
                        <div style="font-size: 1.8rem; font-weight: 700; color: var(--primary);">
                            ${formatPrice(totalPrice)}
                        </div>
                        <div style="color: var(--gray-600); font-size: 0.9rem;">
                            total for ${seatsNum} seats
                        </div>
                    </div>
                </div>
                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(150px, 1fr)); gap: 1rem;">
                    <div style="background: white; padding: 1rem; border-radius: 8px; text-align: center;">
                        <i class="fas fa-clock" style="color: ${isPeak ? 'var(--warning)' : 'var(--success)'}"></i>
                        <div style="font-weight: 600; margin: 0.5rem 0;">${isPeak ? 'Peak Hours' : 'Off-Peak'}</div>
                        <div style="font-size: 0.8rem; color: var(--gray-600);">
                            ${isPeak ? '+20% fare' : 'Standard fare'}
                        </div>
                    </div>
                    <div style="background: white; padding: 1rem; border-radius: 8px; text-align: center;">
                        <i class="fas fa-users" style="color: var(--primary);"></i>
                        <div style="font-weight: 600; margin: 0.5rem 0;">${demandInfo.level} Demand</div>
                        <div style="font-size: 0.8rem; color: var(--gray-600);">
                            ${Math.round((demandInfo.mult - 1) * 100)}% adjustment
                        </div>
                    </div>
                    <div style="background: white; padding: 1rem; border-radius: 8px; text-align: center;">
                        <i class="fas fa-road" style="color: var(--gray-600);"></i>
                        <div style="font-weight: 600; margin: 0.5rem 0;">${distance} km</div>
                        <div style="font-size: 0.8rem; color: var(--gray-600);">Route distance</div>
                    </div>
                </div>
                <button onclick="proceedToBooking('${selectedBusData.busId}', '${selectedBusData.route}', ${seatsNum}, ${totalPrice})"
                        class="btn" style="width: 100%; background: var(--success); margin-top: 1.5rem;">
                    <i class="fas fa-check-circle"></i> Confirm & Proceed to Booking
                </button>
            </div>`;
            
        showNotification('Price calculated successfully!', 'success');
    }, 500);
    
    // Store calculation data
    window.calculatedPriceData = {
        seatPrice,
        totalPrice,
        distance,
        isPeak,
        demandLevel: demandInfo.level,
        timestamp: new Date().toISOString()
    };
}

function checkPeakHour(dateTime) {
    const hour = dateTime.getHours();
    return (hour >= 6 && hour <= 9) || (hour >= 17 && hour <= 20);
}

function showNotification(message, type) {
    const div = document.createElement('div');
    div.className = 'notification ' + type;
    const icon = type === 'success' ? 'check-circle' : 'exclamation-triangle';
    div.innerHTML = '<i class="fas fa-' + icon + '"></i> ' + message;
    document.getElementById('notifications').appendChild(div);
    setTimeout(() => {
        div.style.animation = 'slideOut 0.5s ease';
        setTimeout(() => div.remove(), 500);
    }, 5000);
}

function setButtonLoading(buttonElement, loading) {
    if (!buttonElement) return;
    if (loading) {
        buttonElement.disabled = true;
        buttonElement.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Processing...';
    } else {
        buttonElement.disabled = false;
        if (buttonElement.onclick.toString().includes('calculatePrice')) {
            buttonElement.innerHTML = '<i class="fas fa-calculator"></i> Calculate Price';
        } else if (buttonElement.onclick.toString().includes('sendConfirmation')) {
            buttonElement.innerHTML = '<i class="fas fa-paper-plane"></i> Send Confirmation';
        } else if (buttonElement.onclick.toString().includes('sendReminder')) {
            buttonElement.innerHTML = '<i class="fas fa-clock"></i> Send Reminder';
        }
    }
}

// Initialize when page loads
document.addEventListener('DOMContentLoaded', function() {
    const urlParams = new URLSearchParams(window.location.search);
    const busId = urlParams.get('busId');
    const route = urlParams.get('route');
    const passengers = urlParams.get('passengers') || '1';
    
    if (busId && route) {
        document.getElementById('selectedBusId').value = busId;
        document.getElementById('selectedRoute').value = route;
        document.getElementById('seats').value = passengers;
        
        window.selectedBusData = {
            busId: busId,
            route: route,
            farePerKm: 2.5 // Default fare
        };
        
        setTimeout(() => calculatePrice(), 500);
    }
});