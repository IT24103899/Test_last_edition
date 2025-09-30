#!/bin/bash

# Tomcat Startup Script for Bus Booking System
echo "Starting Tomcat Server for Bus Booking System..."

# Set project directory
PROJECT_DIR="/Users/bharanamihijaya/Desktop/Project/Test"
WEBAPP_DIR="$PROJECT_DIR/src/main/webapp"
CLASSES_DIR="$PROJECT_DIR/target/classes"
LIB_DIR="$PROJECT_DIR/target/test-project-1.0-SNAPSHOT/WEB-INF/lib"

# Check if compiled classes exist
if [ ! -d "$CLASSES_DIR" ]; then
    echo "Compiled classes not found. Please compile your project first."
    exit 1
fi

# Set classpath
CLASSPATH="$CLASSES_DIR"
if [ -d "$LIB_DIR" ]; then
    for jar in "$LIB_DIR"/*.jar; do
        CLASSPATH="$CLASSPATH:$jar"
    done
fi

# Download Tomcat Embed if not exists
TOMCAT_VERSION="10.1.15"
TOMCAT_EMBED_DIR="$PROJECT_DIR/tomcat-embed"
mkdir -p "$TOMCAT_EMBED_DIR"

if [ ! -f "$TOMCAT_EMBED_DIR/tomcat-embed-core-$TOMCAT_VERSION.jar" ]; then
    echo "Downloading Tomcat Embed libraries..."
    curl -o "$TOMCAT_EMBED_DIR/tomcat-embed-core-$TOMCAT_VERSION.jar" \
        "https://repo1.maven.org/maven2/org/apache/tomcat/embed/tomcat-embed-core/$TOMCAT_VERSION/tomcat-embed-core-$TOMCAT_VERSION.jar"
    curl -o "$TOMCAT_EMBED_DIR/tomcat-embed-jasper-$TOMCAT_VERSION.jar" \
        "https://repo1.maven.org/maven2/org/apache/tomcat/embed/tomcat-embed-jasper/$TOMCAT_VERSION/tomcat-embed-jasper-$TOMCAT_VERSION.jar"
fi

# Add Tomcat Embed to classpath
CLASSPATH="$CLASSPATH:$TOMCAT_EMBED_DIR/*"

echo "Starting server on http://localhost:8080"
echo "Press Ctrl+C to stop the server"

# Start the embedded Tomcat server
java -cp "$CLASSPATH" -Djava.awt.headless=true \
    -Dfile.encoding=UTF-8 \
    -Dwebapp.dir="$WEBAPP_DIR" \
    -Dclasses.dir="$CLASSES_DIR" \
    TomcatStarter