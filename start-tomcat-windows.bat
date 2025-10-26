@echo off
echo 🚀 Starting Tomcat Server for Test Project...

REM Set JAVA_HOME if not set
if "%JAVA_HOME%"=="" (
    echo ⚠️  JAVA_HOME not set. Trying to find Java...
    for /f "tokens=2*" %%i in ('reg query "HKEY_LOCAL_MACHINE\SOFTWARE\JavaSoft\Java Development Kit" /s /v JavaHome 2^>nul ^| find "JavaHome"') do set JAVA_HOME=%%j
)

if "%JAVA_HOME%"=="" (
    echo ❌ Java not found! Please install Java 11 or higher.
    pause
    exit /b 1
)

echo ✅ Using Java: %JAVA_HOME%

REM Clean and compile
echo 📦 Cleaning and compiling project...
call mvn clean compile war:war -q

if %ERRORLEVEL% neq 0 (
    echo ❌ Build failed! Check your code for errors.
    pause
    exit /b 1
)

echo ✅ Build successful!

REM Set Tomcat paths
set CATALINA_HOME=%~dp0.smarttomcat\Test
set CATALINA_BASE=%CATALINA_HOME%
set WEBAPP_DIR=%CATALINA_BASE%\webapps\ROOT

REM Create webapps directory if it doesn't exist
if not exist "%WEBAPP_DIR%" mkdir "%WEBAPP_DIR%"

REM Copy webapp files
echo 📁 Deploying webapp...
xcopy /E /Y "src\main\webapp\*" "%WEBAPP_DIR%\"

REM Copy compiled classes
if not exist "%WEBAPP_DIR%\WEB-INF\classes" mkdir "%WEBAPP_DIR%\WEB-INF\classes"
xcopy /E /Y "target\classes\*" "%WEBAPP_DIR%\WEB-INF\classes\"

REM Copy dependencies
if not exist "%WEBAPP_DIR%\WEB-INF\lib" mkdir "%WEBAPP_DIR%\WEB-INF\lib"
if exist "target\test-project-1.0-SNAPSHOT\WEB-INF\lib\*" (
    xcopy /Y "target\test-project-1.0-SNAPSHOT\WEB-INF\lib\*" "%WEBAPP_DIR%\WEB-INF\lib\"
)

echo 🌐 Starting Tomcat on http://localhost:8080
echo 📱 Login page: http://localhost:8080/jsp/login.jsp
echo ⚡ Press Ctrl+C to stop

REM Start Tomcat
cd /d "%CATALINA_HOME%"
"%JAVA_HOME%\bin\java" -Djava.util.logging.config.file=conf/logging.properties -Djava.util.logging.manager=org.apache.juli.ClassLoaderLogManager -Djdk.tls.ephemeralDHKeySize=2048 -Djava.protocol.handler.pkgs=org.apache.catalina.webresources -Dorg.apache.catalina.security.SecurityListener.UMASK=0027 -Dignore.endorsed.dirs= -classpath "%CATALINA_HOME%\bin\bootstrap.jar;%CATALINA_HOME%\bin\tomcat-juli.jar" -Dcatalina.base="%CATALINA_BASE%" -Dcatalina.home="%CATALINA_HOME%" -Djava.io.tmpdir="%CATALINA_BASE%\temp" org.apache.catalina.startup.Bootstrap start

pause