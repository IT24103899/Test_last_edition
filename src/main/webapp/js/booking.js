// Booking page functionality
class BookingManager {
    constructor() {
        this.passengers = 1;
        this.selectedSeats = [];
        this.baseFare = 1500; // Default LKR 1500
        this.taxes = 0;
        this.serviceFee = 50; // Fixed service fee
        this.busType = 'Premium'; // Default bus type
        this.busModel = 'Premium Express'; // Default bus model
        this.takenSeats = ['A2', 'B1', 'C3', 'D4']; // Mock taken seats
        
        this.getBusDetails();
        this.init();
    }
    
    init() {
        this.generateSeats();
        this.bindEvents();
        this.updateSummary();
        this.validateForm();
    }
    
    getBusDetails() {
        // Get fare from hidden element
        const fareElement = document.getElementById('busFare');
        const busTypeElement = document.getElementById('busType');
        const busModelElement = document.getElementById('busModel');
        
        if (fareElement) {
            const fareText = fareElement.textContent.replace(/[^0-9.]/g, '');
            this.baseFare = parseFloat(fareText) || 1500;
        }
        
        if (busTypeElement) {
            this.busType = busTypeElement.textContent || 'Premium';
        }
        
        if (busModelElement) {
            this.busModel = busModelElement.textContent || 'Premium Express';
        }
        
        // Adjust service fee based on bus type
        this.serviceFee = this.getBusServiceFee();
        
        // Calculate taxes (18% GST)
        this.taxes = Math.round(this.baseFare * 0.18);
        
        console.log('Bus Details:', {
            type: this.busType,
            model: this.busModel,
            baseFare: this.baseFare,
            taxes: this.taxes,
            serviceFee: this.serviceFee
        });
    }
    
    getBusServiceFee() {
        // Different service fees based on bus type
        switch(this.busType.toLowerCase()) {
            case 'luxury':
                return 100; // Higher service fee for luxury
            case 'premium':
                return 75;  // Medium service fee for premium
            case 'standard':
                return 50;  // Standard service fee
            case 'economy':
                return 25;  // Lower service fee for economy
            default:
                return 50;  // Default service fee
        }
    }
    
    generateSeats() {
        const seatsGrid = document.getElementById('seatsGrid');
        if (!seatsGrid) {
            console.error('Seats grid element not found');
            return;
        }
        
        const rows = ['A', 'B', 'C', 'D', 'E'];
        const seatsPerRow = 4;
        
        seatsGrid.innerHTML = '';
        
        for (let row of rows) {
            for (let i = 1; i <= seatsPerRow; i++) {
                const seatNumber = `${row}${i}`;
                const seat = document.createElement('div');
                seat.className = 'seat';
                seat.dataset.seat = seatNumber;
                seat.textContent = seatNumber;
                
                if (this.takenSeats.includes(seatNumber)) {
                    seat.classList.add('taken');
                } else {
                    seat.classList.add('available');
                    seat.addEventListener('click', () => this.toggleSeat(seatNumber));
                }
                
                seatsGrid.appendChild(seat);
            }
        }
        console.log('Generated', rows.length * seatsPerRow, 'seats');
    }
    
    bindEvents() {
        // Passenger counter
        const decreaseBtn = document.getElementById('decreaseBtn');
        const increaseBtn = document.getElementById('increaseBtn');
        const contactInput = document.getElementById('contact');
        const bookingForm = document.getElementById('bookingForm');
        
        if (decreaseBtn) {
            decreaseBtn.addEventListener('click', (e) => {
                e.preventDefault();
                if (this.passengers > 1) {
                    this.passengers--;
                    this.updatePassengerCount();
                }
            });
        }
        
        if (increaseBtn) {
            increaseBtn.addEventListener('click', (e) => {
                e.preventDefault();
                if (this.passengers < 6) {
                    this.passengers++;
                    this.updatePassengerCount();
                }
            });
        }
        
        // Contact validation
        if (contactInput) {
            contactInput.addEventListener('input', () => this.validateContact());
            contactInput.addEventListener('blur', () => this.validateContact());
        }
        
        // Form submission
        if (bookingForm) {
            bookingForm.addEventListener('submit', (e) => {
                e.preventDefault();
                this.handleSubmit();
            });
        }
        
        console.log('Events bound successfully');
    }
    
    updatePassengerCount() {
        const passengersInput = document.getElementById('passengers');
        const summaryPassengers = document.getElementById('summaryPassengers');
        const decreaseBtn = document.getElementById('decreaseBtn');
        const increaseBtn = document.getElementById('increaseBtn');
        
        if (passengersInput) passengersInput.value = this.passengers;
        if (summaryPassengers) summaryPassengers.textContent = this.passengers;
        
        // Update button states
        if (decreaseBtn) decreaseBtn.disabled = this.passengers <= 1;
        if (increaseBtn) increaseBtn.disabled = this.passengers >= 6;
        
        // Clear excess selected seats
        if (this.selectedSeats.length > this.passengers) {
            const excessSeats = this.selectedSeats.slice(this.passengers);
            excessSeats.forEach(seat => this.toggleSeat(seat));
        }
        
        this.updateSummary();
        this.validateForm();
    }
    
    toggleSeat(seatNumber) {
        const seatElement = document.querySelector(`[data-seat="${seatNumber}"]`);
        
        if (!seatElement) {
            console.error('Seat element not found:', seatNumber);
            return;
        }
        
        if (seatElement.classList.contains('taken')) {
            return;
        }
        
        if (this.selectedSeats.includes(seatNumber)) {
            // Deselect seat
            this.selectedSeats = this.selectedSeats.filter(seat => seat !== seatNumber);
            seatElement.classList.remove('selected');
            seatElement.classList.add('available');
        } else {
            // Select seat (if under passenger limit)
            if (this.selectedSeats.length < this.passengers) {
                this.selectedSeats.push(seatNumber);
                seatElement.classList.remove('available');
                seatElement.classList.add('selected');
            } else {
                alert('Please select only ' + this.passengers + ' seat(s)');
            }
        }
        
        this.updateSeatSummary();
        this.updateSummary();
        this.validateForm();
        console.log('Selected seats:', this.selectedSeats);
    }
    
    updateSeatSummary() {
        const seatNumbers = document.getElementById('seatNumbers');
        const summarySeats = document.getElementById('summarySeats');
        
        if (this.selectedSeats.length > 0) {
            const seatList = this.selectedSeats.sort().join(', ');
            if (seatNumbers) seatNumbers.value = seatList;
            if (summarySeats) summarySeats.textContent = seatList;
        } else {
            if (seatNumbers) seatNumbers.value = '';
            if (summarySeats) summarySeats.textContent = 'Not selected';
        }
    }
    
    validateContact() {
        const contactInput = document.getElementById('contact');
        const feedback = document.getElementById('contactFeedback');
        const phoneRegex = /^[+]?[0-9]{10,15}$/;
        
        if (!contactInput) return false;
        
        const value = contactInput.value.trim();
        
        if (!value) {
            if (feedback) {
                feedback.textContent = '';
                feedback.className = 'input-feedback';
            }
            return false;
        }
        
        if (phoneRegex.test(value)) {
            if (feedback) {
                feedback.textContent = '✓ Valid phone number';
                feedback.className = 'input-feedback success';
            }
            return true;
        } else {
            if (feedback) {
                feedback.textContent = '✗ Please enter a valid phone number (10-15 digits)';
                feedback.className = 'input-feedback error';
            }
            return false;
        }
    }
    
    updateSummary() {
        const selectedSeatsCount = this.selectedSeats.length;
        
        // Calculate breakdown
        const subtotal = selectedSeatsCount * this.baseFare;
        const totalTaxes = selectedSeatsCount * this.taxes;
        const totalServiceFee = selectedSeatsCount > 0 ? this.serviceFee : 0;
        const grandTotal = subtotal + totalTaxes + totalServiceFee;
        
        // Update main total
        const totalFareElement = document.getElementById('totalFare');
        if (totalFareElement) {
            totalFareElement.textContent = `LKR ${grandTotal.toLocaleString()}`;
        }
        
        // Create fare breakdown if seats are selected
        if (selectedSeatsCount > 0) {
            this.createFareBreakdown(selectedSeatsCount, subtotal, totalTaxes, totalServiceFee, grandTotal);
        } else {
            this.removeFareBreakdown();
        }
    }
    
    createFareBreakdown(seatsCount, subtotal, taxes, serviceFee, total) {
        let breakdownSection = document.getElementById('fareBreakdown');
        
        // Create breakdown section if it doesn't exist
        if (!breakdownSection) {
            breakdownSection = document.createElement('div');
            breakdownSection.id = 'fareBreakdown';
            breakdownSection.className = 'form-section';
            breakdownSection.style.cssText = `
                background: rgba(255, 255, 255, 0.95);
                backdrop-filter: blur(20px);
                border-radius: 16px;
                padding: 2rem;
                margin: 2rem 0;
                border: 1px solid rgba(255, 255, 255, 0.2);
                box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1);
                animation: slideUp 0.6s ease-out;
            `;
            
            // Insert before the submit button
            const proceedBtn = document.getElementById('proceedBtn');
            if (proceedBtn) {
                proceedBtn.parentNode.insertBefore(breakdownSection, proceedBtn);
            }
        }
        
        // Update breakdown content
        breakdownSection.innerHTML = `
            <h3 style="display: flex; align-items: center; gap: 0.75rem; font-size: 1.25rem; font-weight: 600; color: #1f2937; margin-bottom: 1.5rem;">
                <i class="fas fa-calculator"></i> Fare Breakdown
            </h3>
            <div style="background: #f9fafb; padding: 1.5rem; border-radius: 12px; margin-bottom: 1rem;">
                <div style="display: flex; justify-content: space-between; margin-bottom: 0.75rem; color: #374151;">
                    <span>${this.busType} Bus (${seatsCount} × LKR ${this.baseFare.toLocaleString()}):</span>
                    <span style="font-weight: 600;">LKR ${subtotal.toLocaleString()}</span>
                </div>
                <div style="display: flex; justify-content: space-between; margin-bottom: 0.75rem; color: #374151;">
                    <span>Taxes (18% GST):</span>
                    <span style="font-weight: 600;">LKR ${taxes.toLocaleString()}</span>
                </div>
                <div style="display: flex; justify-content: space-between; margin-bottom: 0.75rem; color: #374151;">
                    <span>Service Fee:</span>
                    <span style="font-weight: 600;">LKR ${serviceFee.toLocaleString()}</span>
                </div>
                <hr style="border: none; height: 1px; background: #d1d5db; margin: 1rem 0;">
                <div style="display: flex; justify-content: space-between; font-size: 1.125rem; font-weight: 700; color: #4f46e5;">
                    <span>Grand Total:</span>
                    <span>LKR ${total.toLocaleString()}</span>
                </div>
            </div>
            <div style="font-size: 0.875rem; color: #6b7280; line-height: 1.5;">
                <strong>Bus Type:</strong> ${this.busType} ${this.busModel}<br>
                <strong>Calculation:</strong> Base Fare + Taxes (18%) + Service Fee
            </div>
        `;
    }
    
    removeFareBreakdown() {
        const breakdownSection = document.getElementById('fareBreakdown');
        if (breakdownSection) {
            breakdownSection.remove();
        }
    }
    
    validateForm() {
        const proceedBtn = document.getElementById('proceedBtn');
        const contactInput = document.getElementById('contact');
        
        if (!proceedBtn || !contactInput) return false;
        
        const isContactValid = this.validateContact();
        const hasSeats = this.selectedSeats.length === this.passengers;
        const hasContact = contactInput.value.trim() !== '';
        
        const isValid = hasSeats && hasContact && isContactValid;
        proceedBtn.disabled = !isValid;
        
        // Update button text
        const btnText = proceedBtn.querySelector('.btn-text');
        if (btnText) {
            if (hasSeats && this.baseFare > 0) {
                const selectedSeatsCount = this.selectedSeats.length;
                const grandTotal = (selectedSeatsCount * this.baseFare) + (selectedSeatsCount * this.taxes) + (selectedSeatsCount > 0 ? this.serviceFee : 0);
                btnText.innerHTML = `<i class="fas fa-credit-card"></i> Pay LKR ${grandTotal.toLocaleString()}`;
            } else {
                btnText.innerHTML = '<i class="fas fa-check-circle"></i> Select Seats to Continue';
            }
        }
        
        return isValid;
    }
    
    async handleSubmit() {
        console.log('=== FORM SUBMISSION DEBUG ===');
        console.log('Form submitted');
        
        if (!this.validateForm()) {
            console.error('Form validation failed');
            alert('Please complete all required fields');
            return;
        }
        
        const proceedBtn = document.getElementById('proceedBtn');
        const btnText = proceedBtn.querySelector('.btn-text');
        const form = document.getElementById('bookingForm');
        
        console.log('Form element:', form);
        console.log('Form action:', form.action);
        console.log('Form method:', form.method);
        
        // Debug: Log all form data
        const formData = new FormData(form);
        console.log('\n--- FORM DATA ---');
        for (let [key, value] of formData.entries()) {
            console.log(key + ': ' + value);
        }
        
        // Show loading state
        proceedBtn.disabled = true;
        if (btnText) {
            btnText.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Processing Payment...';
        }
        
        try {
            // Simulate processing
            console.log('Simulating payment processing...');
            await new Promise(resolve => setTimeout(resolve, 2000));
            
            // Show success and submit form
            if (btnText) {
                btnText.innerHTML = '<i class="fas fa-check"></i> Booking Confirmed!';
            }
            
            console.log('Payment simulation complete, submitting form...');
            
            // Submit the form normally after a short delay
            setTimeout(() => {
                // Add the calculated total fare to the form
                const selectedSeatsCount = this.selectedSeats.length;
                const grandTotal = (selectedSeatsCount * this.baseFare) + (selectedSeatsCount * this.taxes) + (selectedSeatsCount > 0 ? this.serviceFee : 0);
                
                console.log('Calculated grand total:', grandTotal);
                
                // Create hidden input for total fare
                let totalFareInput = document.getElementById('calculatedTotalFare');
                if (!totalFareInput) {
                    totalFareInput = document.createElement('input');
                    totalFareInput.type = 'hidden';
                    totalFareInput.id = 'calculatedTotalFare';
                    totalFareInput.name = 'calculatedTotalFare';
                    form.appendChild(totalFareInput);
                }
                totalFareInput.value = grandTotal;
                
                console.log('Added calculated total fare to form:', grandTotal);
                
                // Debug: Log final form data before submission
                const finalFormData = new FormData(form);
                console.log('\n--- FINAL FORM DATA BEFORE SUBMISSION ---');
                for (let [key, value] of finalFormData.entries()) {
                    console.log(key + ': ' + value);
                }
                
                console.log('Submitting form to:', form.action);
                
                // Remove event listener and submit
                form.removeEventListener('submit', this.handleSubmit);
                form.submit();
                
                console.log('Form.submit() called');
            }, 1000);
            
        } catch (error) {
            console.error('Booking error:', error);
            alert('Booking failed. Please try again.');
            
            // Reset button
            proceedBtn.disabled = false;
            this.validateForm();
        }
    }
}

// Initialize when DOM is loaded
document.addEventListener('DOMContentLoaded', () => {
    console.log('DOM loaded, initializing BookingManager');
    new BookingManager();
});