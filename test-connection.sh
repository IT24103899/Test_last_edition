#!/bin/bash

echo "Testing Tomcat Connection..."
echo "=========================="

# Test basic Tomcat connection
echo "1. Testing Tomcat server status:"
if curl -s http://localhost:8080 > /dev/null; then
    echo "✓ Tomcat server is running on port 8080"
else
    echo "✗ Tomcat server is not responding"
    exit 1
fi

# Test application endpoints
echo ""
echo "2. Testing application endpoints:"

# Test static content
echo "Testing static files..."
curl -s -o /dev/null -w "CSS files: %{http_code}\n" http://localhost:8080/css/style.css
curl -s -o /dev/null -w "JS files: %{http_code}\n" http://localhost:8080/js/script.js

# Test JSP pages
echo ""
echo "Testing JSP pages..."
curl -s -o /dev/null -w "Login page: %{http_code}\n" http://localhost:8080/jsp/login.jsp
curl -s -o /dev/null -w "Register page: %{http_code}\n" http://localhost:8080/jsp/register.jsp
curl -s -o /dev/null -w "Admin dashboard: %{http_code}\n" http://localhost:8080/jsp/admin-dashboard.jsp

# Test servlets
echo ""
echo "Testing servlets..."
curl -s -o /dev/null -w "Test servlet: %{http_code}\n" http://localhost:8080/testServlet

echo ""
echo "=========================="
echo "Connection test complete!"
echo ""
echo "Your Bus Booking System URLs:"
echo "- Main application: http://localhost:8080"
echo "- Login: http://localhost:8080/jsp/login.jsp"
echo "- Register: http://localhost:8080/jsp/register.jsp"
echo "- Admin: http://localhost:8080/jsp/admin-dashboard.jsp"