#!/bin/bash

echo "Deploying Bus Booking System to Tomcat..."

# Stop Tomcat if running
brew services stop tomcat 2>/dev/null

# Clean previous deployment
rm -rf /opt/homebrew/var/lib/tomcat/webapps/ROOT
rm -rf /opt/homebrew/var/lib/tomcat/webapps/busapp

# Deploy the application as ROOT (default context)
cp -r target/test-project-1.0-SNAPSHOT /opt/homebrew/var/lib/tomcat/webapps/ROOT

# Start Tomcat
brew services start tomcat

echo "Deployment complete!"
echo "Your Bus Booking System is available at:"
echo "http://localhost:8080"
echo ""
echo "Wait a few seconds for the application to fully load, then access:"
echo "- Login page: http://localhost:8080/jsp/login.jsp"
echo "- Admin dashboard: http://localhost:8080/jsp/admin-dashboard.jsp"
echo "- User registration: http://localhost:8080/jsp/register.jsp"
echo ""
echo "To stop the server: brew services stop tomcat"