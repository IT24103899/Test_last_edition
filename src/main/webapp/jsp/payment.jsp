<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Payment System</title>
  <link rel="stylesheet" href="../css/payment.css" />
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css"/>
</head>
<body>
<div class="payment-container">
  <div class="payment-card">
    <h2><i class="fas fa-credit-card"></i> Secure Payment</h2>
    <p class="subtitle">Complete your booking with a secure payment</p>

    <!-- Booking Summary -->
    <div class="booking-summary">
      <h3><i class="fas fa-ticket-alt"></i> Booking Details</h3>
      <div class="summary-row">
        <span>Route:</span>
        <strong id="route">Colombo - Kandy</strong>
      </div>
      <div class="summary-row">
        <span>Date:</span>
        <strong id="date">August 15, 2025</strong>
      </div>
      <div class="summary-row">
        <span>Passengers:</span>
        <strong id="passengers">2 Adults</strong>
      </div>
      <div class="summary-row total">
        <span>Total Amount:</span>
        <strong id="amount">$45.00</strong>
      </div>
    </div>

    <!-- Payment Method Selection -->
    <div class="payment-methods">
      <h3><i class="fas fa-wallet"></i> Select Payment Method</h3>
      <div class="method-options">
        <label class="method-card active" data-method="card">
          <input type="radio" name="paymentMethod" value="card" checked />
          <i class="fas fa-credit-card"></i>
          <span>Credit/Debit Card</span>
        </label>

        <label class="method-card" data-method="mobile">
          <input type="radio" name="paymentMethod" value="mobile" />
          <i class="fas fa-mobile-alt"></i>
          <span>Mobile Wallet</span>
        </label>

        <label class="method-card" data-method="bank">
          <input type="radio" name="paymentMethod" value="bank" />
          <i class="fas fa-university"></i>
          <span>Bank Transfer</span>
        </label>
      </div>
    </div>

    <!-- Card Payment Form -->
    <form id="cardForm" class="payment-form">
      <div class="form-group">
        <label for="cardNumber">Card Number</label>
        <input type="text" id="cardNumber" placeholder="1234 5678 9012 3456" maxlength="19" required />
      </div>

      <div class="form-row">
        <div class="form-group half">
          <label for="expiry">Expiry Date</label>
          <input type="text" id="expiry" placeholder="MM/YY" maxlength="5" required />
        </div>
        <div class="form-group half">
          <label for="cvv">CVV</label>
          <input type="text" id="cvv" placeholder="123" maxlength="4" required />
        </div>
      </div>

      <div class="form-group">
        <label for="cardName">Name on Card</label>
        <input type="text" id="cardName" placeholder="John Smith" required />
      </div>

      <button type="submit" class="btn-pay">
        <i class="fas fa-lock"></i> Pay $45.00 Now
      </button>
    </form>

    <!-- Mobile Wallet Placeholder -->
    <div id="mobileForm" class="payment-form hidden">
      <div class="wallet-instructions">
        <i class="fas fa-qrcode"></i>
        <p>Scan the QR code with your mobile wallet app to complete payment.</p>
        <div class="qrcode-placeholder"></div>
        <button class="btn-pay" onclick="simulatePayment('mobile')">
          <i class="fas fa-mobile-alt"></i> Confirm Mobile Payment
        </button>
      </div>
    </div>

    <!-- Bank Transfer Placeholder -->
    <div id="bankForm" class="payment-form hidden">
      <div class="bank-details">
        <h4>Bank Transfer Details</h4>
        <p><strong>Bank:</strong> National Transport Bank</p>
        <p><strong>Account:</strong> 1234567890</p>
        <p><strong>Amount:</strong> $45.00</p>
        <p><strong>Reference:</strong> BK20250815</p>
        <p class="note">Please complete transfer within 15 minutes to confirm booking.</p>
        <button class="btn-pay" onclick="simulatePayment('bank')">
          <i class="fas fa-university"></i> Mark as Paid
        </button>
      </div>
    </div>
  </div>

  <!-- Success Modal -->
  <div id="successModal" class="modal hidden">
    <div class="modal-content success">
      <i class="fas fa-check-circle"></i>
      <h3>Payment Successful!</h3>
      <p>Your booking has been confirmed. A receipt has been sent to your email.</p>
      <div class="receipt-details">
        <p><strong>Booking ID:</strong> <span id="bookingId">BK20250815</span></p>
        <p><strong>Amount:</strong> <span id="paidAmount">$45.00</span></p>
        <p><strong>Method:</strong> <span id="paymentMethod">Credit Card</span></p>
      </div>
      <button class="btn-primary" onclick="closeModal()">Back to Dashboard</button>
      
    </div>
  </div>
</div>

<script src="../js/payment.js"></script>
</body>
</html>