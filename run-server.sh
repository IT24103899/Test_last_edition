#!/bin/bash

echo "Starting Bus Booking System Server..."

# Project paths
PROJECT_DIR="/Users/bharanamihijaya/Desktop/Project/Test"
WEBAPP_DIR="$PROJECT_DIR/target/test-project-1.0-SNAPSHOT"
CLASSES_DIR="$PROJECT_DIR/target/classes"

# Check if webapp exists
if [ ! -d "$WEBAPP_DIR" ]; then
    echo "Web application not found at $WEBAPP_DIR"
    echo "Please build your project first"
    exit 1
fi

# Simple HTTP server using Python (fallback)
echo "Starting development server on http://localhost:8080"
echo "Access your Bus Booking System at: http://localhost:8080"
echo "Press Ctrl+C to stop the server"

cd "$WEBAPP_DIR"
python3 -m http.server 8080 2>/dev/null || python -m SimpleHTTPServer 8080