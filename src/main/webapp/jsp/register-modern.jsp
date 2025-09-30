<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register - Bus Booking System</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/register-modern.css">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
</head>
<body>
    <!-- Value Proposition Section -->
    <div class="value-proposition">
        <div class="value-content">
            <div class="logo">
                <i class="fas fa-bus"></i>
                <span>Bus Booking System</span>
            </div>
            <div class="value-text">
                <h1>Create your account in seconds</h1>
                <p>Join thousands of satisfied customers</p>
                <div class="login-link">
                    Already have an account? <a href="${pageContext.request.contextPath}/jsp/login.jsp">Login</a>
                </div>
            </div>
        </div>
    </div>

    <!-- Registration Card -->
    <div class="registration-container">
        <div class="registration-card">
            <div class="card-header">
                <h2>Create your account</h2>
                <p>It only takes a few minutes</p>
            </div>

            <% if (request.getAttribute("errorMessage") != null) { %>
            <div class="error-message">
                <i class="fas fa-exclamation-circle"></i>
                <%= request.getAttribute("errorMessage") %>
            </div>
            <% } %>

            <form id="registerForm" action="${pageContext.request.contextPath}/registerServlet" method="post">
                <!-- Email Field -->
                <div class="form-group">
                    <label for="email">Email</label>
                    <div class="input-container">
                        <input type="email" id="email" name="email" placeholder="user@example.com" required>
                        <div class="validation-icon" id="emailIcon"></div>
                    </div>
                    <div class="field-message" id="emailMessage"></div>
                </div>

                <!-- Full Name Field -->
                <div class="form-group">
                    <label for="fullName">Full Name</label>
                    <div class="input-container">
                        <input type="text" id="fullName" name="fullName" placeholder="John Doe" required>
                    </div>
                </div>

                <!-- Username Field -->
                <div class="form-group">
                    <label for="username">Username</label>
                    <div class="input-container">
                        <input type="text" id="username" name="username" placeholder="johndoe" required>
                    </div>
                </div>

                <!-- Role Field -->
                <div class="form-group">
                    <label for="role">Role</label>
                    <div class="input-container">
                        <select id="role" name="role" required>
                            <option value="">Select your role</option>
                            <option value="passenger">Passenger</option>
                            <option value="staff">Staff</option>
                            <option value="admin">Admin</option>
                        </select>
                    </div>
                </div>

                <!-- Password Field -->
                <div class="form-group">
                    <label for="password">Password</label>
                    <div class="input-container">
                        <input type="password" id="password" name="password" placeholder="••••••••••••" required>
                        <button type="button" class="toggle-password" id="togglePassword">
                            <i class="fas fa-eye"></i>
                        </button>
                    </div>
                    <div class="password-strength" id="passwordStrength">
                        <div class="strength-bar">
                            <div class="strength-fill" id="strengthFill"></div>
                        </div>
                        <div class="strength-labels">
                            <span class="strength-label" data-level="weak">Weak</span>
                            <span class="strength-label" data-level="medium">Medium</span>
                            <span class="strength-label" data-level="strong">Strong</span>
                            <span class="strength-label" data-level="very-strong">Very Strong</span>
                        </div>
                    </div>
                </div>

                <!-- Confirm Password Field -->
                <div class="form-group">
                    <label for="confirmPassword">Confirm Password</label>
                    <div class="input-container">
                        <input type="password" id="confirmPassword" name="confirmPassword" placeholder="••••••••••••" required>
                        <button type="button" class="toggle-password" id="toggleConfirmPassword">
                            <i class="fas fa-eye"></i>
                        </button>
                    </div>
                    <div class="field-message" id="confirmPasswordMessage"></div>
                </div>

                <!-- Terms Checkbox -->
                <div class="form-group checkbox-group">
                    <label class="checkbox-label">
                        <input type="checkbox" id="terms" name="terms" required>
                        <span class="checkmark"></span>
                        I agree to the <a href="#" class="terms-link">Terms of Service</a> and <a href="#" class="terms-link">Privacy Policy</a>
                    </label>
                </div>

                <!-- Submit Button -->
                <button type="submit" class="register-btn" id="registerBtn">
                    <span class="btn-text">Create Account</span>
                    <div class="btn-loader" id="btnLoader"></div>
                </button>
            </form>

            <!-- Divider -->
            <div class="divider">
                <span>Continue with</span>
            </div>

            <!-- Social Login -->
            <div class="social-login">
                <button type="button" class="social-btn google-btn">
                    <i class="fab fa-google"></i>
                    Google
                </button>
                <button type="button" class="social-btn facebook-btn">
                    <i class="fab fa-facebook-f"></i>
                    Facebook
                </button>
                <button type="button" class="social-btn apple-btn">
                    <i class="fab fa-apple"></i>
                    Apple
                </button>
            </div>
        </div>
    </div>

    <script>
        // Password strength checker
        function checkPasswordStrength(password) {
            let strength = 0;
            if (password.length >= 8) strength++;
            if (/[a-z]/.test(password)) strength++;
            if (/[A-Z]/.test(password)) strength++;
            if (/[0-9]/.test(password)) strength++;
            if (/[^A-Za-z0-9]/.test(password)) strength++;
            return strength;
        }

        // Update password strength indicator
        function updatePasswordStrength() {
            const password = document.getElementById('password').value;
            const strengthFill = document.getElementById('strengthFill');
            const strengthLabels = document.querySelectorAll('.strength-label');
            const strength = checkPasswordStrength(password);

            strengthLabels.forEach(label => label.classList.remove('active'));
            
            if (strength >= 1) {
                strengthFill.style.width = '25%';
                strengthFill.className = 'strength-fill weak';
                document.querySelector('[data-level="weak"]').classList.add('active');
            }
            if (strength >= 2) {
                strengthFill.style.width = '50%';
                strengthFill.className = 'strength-fill medium';
                document.querySelector('[data-level="medium"]').classList.add('active');
            }
            if (strength >= 4) {
                strengthFill.style.width = '75%';
                strengthFill.className = 'strength-fill strong';
                document.querySelector('[data-level="strong"]').classList.add('active');
            }
            if (strength >= 5) {
                strengthFill.style.width = '100%';
                strengthFill.className = 'strength-fill very-strong';
                document.querySelector('[data-level="very-strong"]').classList.add('active');
            }
        }

        // Password confirmation checker
        function checkPasswordMatch() {
            const password = document.getElementById('password').value;
            const confirmPassword = document.getElementById('confirmPassword').value;
            const message = document.getElementById('confirmPasswordMessage');

            if (confirmPassword && password !== confirmPassword) {
                message.textContent = 'Passwords do not match';
                message.className = 'field-message error';
            } else if (confirmPassword && password === confirmPassword) {
                message.textContent = 'Passwords match';
                message.className = 'field-message success';
            } else {
                message.textContent = '';
            }
        }

        // Toggle password visibility
        function togglePasswordVisibility(inputId, toggleId) {
            const input = document.getElementById(inputId);
            const toggle = document.getElementById(toggleId);
            const icon = toggle.querySelector('i');

            if (input.type === 'password') {
                input.type = 'text';
                icon.className = 'fas fa-eye-slash';
            } else {
                input.type = 'password';
                icon.className = 'fas fa-eye';
            }
        }

        // Event listeners
        document.addEventListener('DOMContentLoaded', function() {
            document.getElementById('password').addEventListener('input', updatePasswordStrength);
            document.getElementById('confirmPassword').addEventListener('input', checkPasswordMatch);
            document.getElementById('password').addEventListener('input', checkPasswordMatch);
            
            document.getElementById('togglePassword').addEventListener('click', () => {
                togglePasswordVisibility('password', 'togglePassword');
            });
            
            document.getElementById('toggleConfirmPassword').addEventListener('click', () => {
                togglePasswordVisibility('confirmPassword', 'toggleConfirmPassword');
            });

            // Form submission
            document.getElementById('registerForm').addEventListener('submit', function(e) {
                console.log('Form submission started');
                
                const password = document.getElementById('password').value;
                const confirmPassword = document.getElementById('confirmPassword').value;
                const registerBtn = document.getElementById('registerBtn');
                
                console.log('Password:', password ? 'provided' : 'empty');
                console.log('Confirm Password:', confirmPassword ? 'provided' : 'empty');
                
                if (password !== confirmPassword) {
                    e.preventDefault();
                    console.log('Validation failed: Passwords do not match');
                    showMessage('Passwords do not match', 'error');
                    return;
                }
                
                if (checkPasswordStrength(password) < 2) {
                    e.preventDefault();
                    console.log('Validation failed: Password too weak');
                    showMessage('Password is too weak. Please use a stronger password.', 'error');
                    return;
                }
                
                console.log('Validation passed, submitting form');
                
                // Show loading state
                registerBtn.disabled = true;
                registerBtn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Creating Account...';
                
                console.log('Form will be submitted to:', this.action);
            });
        });
        
        // Message display function
        function showMessage(message, type) {
            const existingMessages = document.querySelectorAll('.temp-message');
            existingMessages.forEach(msg => msg.remove());
            
            const messageDiv = document.createElement('div');
            messageDiv.className = `temp-message ${type}-message`;
            messageDiv.innerHTML = `<i class="fas fa-${type == 'success' ? 'check-circle' : 'exclamation-circle'}"></i> ${message}`;
            
            const form = document.getElementById('registerForm');
            form.insertBefore(messageDiv, form.firstChild);
            
            setTimeout(() => {
                if (messageDiv.parentNode) {
                    messageDiv.remove();
                }
            }, 5000);
        }
    </script>
</body>
</html>