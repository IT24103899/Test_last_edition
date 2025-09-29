// Booking page functionality
class BookingManager {
    constructor() {
        this.passengers = 1;
        this.selectedSeats = [];
        this.seatPrice = 500; // Base price per seat
        this.totalSeats = 20;
        this.takenSeats = ['A2', 'B1', 'C3', 'D4']; // Mock taken seats
        
        this.init();
    }
    
    init() {
        this.generateSeats();
        this.bindEvents();
        this.updateSummary();
        this.validateForm();
    }
    
    generateSeats() {
        const seatsGrid = document.getElementById('seatsGrid');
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
    }
    
    bindEvents() {
        // Passenger counter
        document.getElementById('decreaseBtn').addEventListener('click', () => {
            if (this.passengers > 1) {
                this.passengers--;
                this.updatePassengerCount();
            }
        });
        
        document.getElementById('increaseBtn').addEventListener('click', () => {
            if (this.passengers < 6) {
                this.passengers++;
                this.updatePassengerCount();
            }
        });
        
        // Contact validation
        const contactInput = document.getElementById('contact');
        contactInput.addEventListener('input', () => this.validateContact());
        contactInput.addEventListener('blur', () => this.validateContact());
        
        // Form submission
        document.getElementById('bookingForm').addEventListener('submit', (e) => {
            e.preventDefault();
            this.handleSubmit();
        });
    }
    
    updatePassengerCount() {
        document.getElementById('passengers').value = this.passengers;
        document.getElementById('summaryPassengers').textContent = this.passengers;
        
        // Update button states
        document.getElementById('decreaseBtn').disabled = this.passengers <= 1;
        document.getElementById('increaseBtn').disabled = this.passengers >= 6;
        
        // Clear excess selected seats
        if (this.selectedSeats.length > this.passengers) {
            const excessSeats = this.selectedSeats.slice(this.passengers);
            excessSeats.forEach(seat => this.toggleSeat(seat));
        }
        
        this.updateSummary();
        this.validateForm();
    }
    
    toggleSeat(seatNumber) {
        const seatElement = document.querySelector(`[data-seat=\"${seatNumber}\"]`);\n        \n        if (seatElement.classList.contains('taken')) {\n            return;\n        }\n        \n        if (this.selectedSeats.includes(seatNumber)) {\n            // Deselect seat\n            this.selectedSeats = this.selectedSeats.filter(seat => seat !== seatNumber);\n            seatElement.classList.remove('selected');\n            seatElement.classList.add('available');\n        } else {\n            // Select seat (if under passenger limit)\n            if (this.selectedSeats.length < this.passengers) {\n                this.selectedSeats.push(seatNumber);\n                seatElement.classList.remove('available');\n                seatElement.classList.add('selected');\n            } else {\n                this.showMessage('Please select only ' + this.passengers + ' seat(s)', 'warning');\n            }\n        }\n        \n        this.updateSeatSummary();\n        this.updateSummary();\n        this.validateForm();\n    }\n    \n    updateSeatSummary() {\n        const seatNumbers = document.getElementById('seatNumbers');\n        const summarySeats = document.getElementById('summarySeats');\n        \n        if (this.selectedSeats.length > 0) {\n            const seatList = this.selectedSeats.sort().join(', ');\n            seatNumbers.value = seatList;\n            summarySeats.textContent = seatList;\n        } else {\n            seatNumbers.value = '';\n            summarySeats.textContent = 'Not selected';\n        }\n    }\n    \n    validateContact() {\n        const contactInput = document.getElementById('contact');\n        const feedback = document.getElementById('contactFeedback');\n        const phoneRegex = /^[+]?[0-9]{10,15}$/;\n        \n        const value = contactInput.value.trim();\n        \n        if (!value) {\n            feedback.textContent = '';\n            feedback.className = 'input-feedback';\n            return false;\n        }\n        \n        if (phoneRegex.test(value)) {\n            feedback.textContent = '✓ Valid phone number';\n            feedback.className = 'input-feedback success';\n            return true;\n        } else {\n            feedback.textContent = '✗ Please enter a valid phone number (10-15 digits)';\n            feedback.className = 'input-feedback error';\n            return false;\n        }\n    }\n    \n    updateSummary() {\n        const totalFare = this.selectedSeats.length * this.seatPrice;\n        document.getElementById('totalFare').textContent = `₹${totalFare.toLocaleString()}`;\n    }\n    \n    validateForm() {\n        const proceedBtn = document.getElementById('proceedBtn');\n        const isContactValid = this.validateContact();\n        const hasSeats = this.selectedSeats.length === this.passengers;\n        const hasContact = document.getElementById('contact').value.trim() !== '';\n        \n        const isValid = hasSeats && hasContact && isContactValid;\n        proceedBtn.disabled = !isValid;\n        \n        return isValid;\n    }\n    \n    showMessage(message, type = 'info') {\n        // Create toast notification\n        const toast = document.createElement('div');\n        toast.className = `toast toast-${type}`;\n        toast.textContent = message;\n        \n        // Style the toast\n        Object.assign(toast.style, {\n            position: 'fixed',\n            top: '20px',\n            right: '20px',\n            padding: '12px 24px',\n            borderRadius: '8px',\n            color: 'white',\n            fontWeight: '500',\n            zIndex: '1000',\n            transform: 'translateX(100%)',\n            transition: 'transform 0.3s ease'\n        });\n        \n        // Set background color based on type\n        const colors = {\n            success: '#10b981',\n            error: '#ef4444',\n            warning: '#f59e0b',\n            info: '#3b82f6'\n        };\n        toast.style.backgroundColor = colors[type] || colors.info;\n        \n        document.body.appendChild(toast);\n        \n        // Animate in\n        setTimeout(() => {\n            toast.style.transform = 'translateX(0)';\n        }, 100);\n        \n        // Remove after 3 seconds\n        setTimeout(() => {\n            toast.style.transform = 'translateX(100%)';\n            setTimeout(() => {\n                if (toast.parentNode) {\n                    toast.parentNode.removeChild(toast);\n                }\n            }, 300);\n        }, 3000);\n    }\n    \n    async handleSubmit() {\n        if (!this.validateForm()) {\n            this.showMessage('Please complete all required fields', 'error');\n            return;\n        }\n        \n        const proceedBtn = document.getElementById('proceedBtn');\n        const btnText = proceedBtn.querySelector('.btn-text');\n        const btnLoader = proceedBtn.querySelector('.btn-loader');\n        \n        // Show loading state\n        proceedBtn.classList.add('loading');\n        proceedBtn.disabled = true;\n        \n        try {\n            // Simulate API call\n            await new Promise(resolve => setTimeout(resolve, 2000));\n            \n            // Show success message\n            this.showMessage('Booking confirmed! Redirecting to payment...', 'success');\n            \n            // Redirect after a short delay\n            setTimeout(() => {\n                // In a real app, this would redirect to payment gateway\n                window.location.href = '/payment-gateway';\n            }, 1500);\n            \n        } catch (error) {\n            this.showMessage('Booking failed. Please try again.', 'error');\n            \n            // Reset button state\n            proceedBtn.classList.remove('loading');\n            proceedBtn.disabled = false;\n        }\n    }\n}\n\n// Initialize booking manager when DOM is loaded\ndocument.addEventListener('DOMContentLoaded', () => {\n    new BookingManager();\n});"