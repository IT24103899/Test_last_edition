<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bus Booking System - Login</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/login-modern.css">
</head>
<body>
    <!-- Header -->
    <header class="header">
        <div class="header-content">
            <div class="logo">
                Bus Booking System
            </div>
            <nav class="nav-menu">
                <a href="#home">Home</a>
                <a href="#services">Services</a>
                <a href="#about">About</a>
                <a href="#contact">Contact</a>
            </nav>
            <div class="user-menu">
                <a href="${pageContext.request.contextPath}/jsp/register-modern.jsp">Register</a>
            </div>
        </div>
    </header>

    <!-- Main Layout -->
    <div class="main-layout">
        <!-- Sidebar -->
        <aside class="sidebar">
            <div class="sidebar-section">
                <h3>Navigation</h3>
                <ul class="sidebar-nav">
                    <li><a href="#search">🔍 Search Buses</a></li>
                    <li><a href="#routes">🗺️ Popular Routes</a></li>
                    <li><a href="#schedule">📅 Schedule</a></li>
                    <li><a href="#offers">🎯 Special Offers</a></li>
                </ul>
            </div>
            <div class="sidebar-section">
                <h3>Quick Links</h3>
                <ul class="sidebar-nav">
                    <li><a href="#help">❓ Help Center</a></li>
                    <li><a href="#support">📞 Support</a></li>
                    <li><a href="#feedback">💬 Feedback</a></li>
                    <li><a href="#terms">📋 Terms</a></li>
                </ul>
            </div>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <!-- Hero Section -->
            <section class="hero-section">
                <h1>Welcome Back</h1>
                <p>Sign in to access your bus booking account</p>
            </section>

            <!-- Login Card -->
            <div class="login-card">
                <h2>Login</h2>

                <% if (request.getAttribute("errorMessage") != null) { %>
                <div class="error"><%= request.getAttribute("errorMessage") %></div>
                <% } %>
                
                <% if (request.getParameter("success") != null) { %>
                <div class="success"><i class="fas fa-check-circle"></i> <%= request.getParameter("success") %></div>
                <% } %>

                <form action="${pageContext.request.contextPath}/loginServlet" method="post">
                    <div class="form-group">
                        <label for="username">Username</label>
                        <input type="text" class="form-input" id="username" name="username" 
                               placeholder="Enter your username" required autofocus>
                    </div>

                    <div class="form-group">
                        <label for="password">Password</label>
                        <input type="password" class="form-input" id="password" name="password" 
                               placeholder="Enter your password" required>
                    </div>

                    <button type="submit" class="login-btn">Sign In</button>
                </form>

                <div class="register-link">
                    <p>Don't have an account? <a href="${pageContext.request.contextPath}/jsp/register.jsp">Create one here</a></p>
                </div>
            </div>

            <!-- Feature Cards -->
            <div class="feature-cards">
                <div class="feature-card">
                    <h3>🚌 Easy Booking</h3>
                    <p>Book your bus tickets in just a few clicks</p>
                </div>
                <div class="feature-card">
                    <h3>💳 Secure Payment</h3>
                    <p>Safe and secure payment processing</p>
                </div>
                <div class="feature-card">
                    <h3>📱 Mobile Friendly</h3>
                    <p>Access from any device, anywhere</p>
                </div>
            </div>
        </main>
    </div>

    <script>
        // Form validation
        document.querySelector('form').addEventListener('submit', function(e) {
            const username = document.getElementById('username').value.trim();
            const password = document.getElementById('password').value.trim();

            if (username.length < 3) {
                e.preventDefault();
                alert('Username must be at least 3 characters');
                return;
            }

            if (password.length < 6) {
                e.preventDefault();
                alert('Password must be at least 6 characters');
            }
        });

        // Focus username field
        document.getElementById('username').focus();
    </script>
</body>
</html>