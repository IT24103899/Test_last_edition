@echo off
echo 🚀 Deploying to Local Tomcat Server...

REM Set Tomcat path (adjust if different)
set TOMCAT_HOME=C:\Program Files\Apache Software Foundation\Tomcat 10.0
set WEBAPPS_DIR=%TOMCAT_HOME%\webapps

REM Check if Tomcat exists
if not exist "%TOMCAT_HOME%" (
    echo ❌ Tomcat not found at %TOMCAT_HOME%
    echo Please install Tomcat or update the path in this script
    pause
    exit /b 1
)

REM Build project
echo 📦 Building project...
call mvn clean compile war:war

if %ERRORLEVEL% neq 0 (
    echo ❌ Build failed!
    pause
    exit /b 1
)

REM Stop Tomcat service
echo 🛑 Stopping Tomcat...
net stop Tomcat10

REM Remove old deployment
if exist "%WEBAPPS_DIR%\test" rmdir /s /q "%WEBAPPS_DIR%\test"
if exist "%WEBAPPS_DIR%\test.war" del "%WEBAPPS_DIR%\test.war"

REM Deploy new WAR
echo 📁 Deploying WAR file...
copy "target\test-project-1.0-SNAPSHOT.war" "%WEBAPPS_DIR%\test.war"

REM Start Tomcat service
echo ▶️ Starting Tomcat...
net start Tomcat10

echo ✅ Deployment complete!
echo 🌐 Access your app at: http://localhost:8080/test/jsp/login.jsp
pause