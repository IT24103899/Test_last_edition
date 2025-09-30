// Simulate payment success
function simulatePayment(method) {
    const methodNames = {
        'card': 'Credit Card',
        'mobile': 'Mobile Wallet',
        'bank': 'Bank Transfer'
    };

    // Show success modal
    document.getElementById('bookingId').textContent = 'BK' + Date.now().toString().substr(-6);
    document.getElementById('paidAmount').textContent = document.getElementById('amount').textContent;
    document.getElementById('paymentMethod').textContent = methodNames[method];

    document.getElementById('successModal').classList.remove('hidden');
}

// Close modal
function closeModal() {
    document.getElementById('successModal').classList.add('hidden');
    // Redirect or go back
    window.location.href = 'admin-dashboard.html';
}

// Handle card number formatting
document.getElementById('cardNumber').addEventListener('input', function(e) {
    let value = e.target.value.replace(/\s/g, '').replace(/([0-9]{4})/g, '$1 ').trim();
    e.target.value = value;
});

// Handle expiry formatting
document.getElementById('expiry').addEventListener('input', function(e) {
    let value = e.target.value.replace(/\D/g, '');
    if (value.length >= 2) {
        value = value.substring(0, 2) + '/' + value.substring(2, 4);
    }
    e.target.value = value;
});

// Payment method switching
document.querySelectorAll('.method-card').forEach(card => {
    card.addEventListener('click', function() {
        document.querySelectorAll('.method-card').forEach(c => c.classList.remove('active'));
        this.classList.add('active');

        const method = this.dataset.method;
        document.querySelectorAll('.payment-form').forEach(form => form.classList.add('hidden'));

        if (method === 'card') {
            document.getElementById('cardForm').classList.remove('hidden');
        } else if (method === 'mobile') {
            document.getElementById('mobileForm').classList.remove('hidden');
        } else if (method === 'bank') {
            document.getElementById('bankForm').classList.remove('hidden');
        }
    });
});

// Form submission
document.getElementById('cardForm').addEventListener('submit', function(e) {
    e.preventDefault();
    simulatePayment('card');
});

// Initialize
document.addEventListener('DOMContentLoaded', function() {
    document.getElementById('cardForm').classList.remove('hidden');
});