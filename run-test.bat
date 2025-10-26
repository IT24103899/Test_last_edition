@echo off
echo 🚀 Starting Test Project with Maven Tomcat Plugin...
echo.
echo 📦 Compiling and starting server...
echo 🌐 Server will be available at: http://localhost:8080
echo 📱 Login page: http://localhost:8080/jsp/login.jsp
echo.
echo ⚡ Press Ctrl+C to stop the server
echo.

mvn clean compile tomcat7:run