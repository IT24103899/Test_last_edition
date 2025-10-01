#!/usr/bin/env python3
import http.server
import socketserver
import os
import webbrowser
from threading import Timer

# Change to your project directory
os.chdir('/Users/bharanamihijaya/Desktop/Project/Test/src/main/webapp')

PORT = 8080

class MyHTTPRequestHandler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header('Cache-Control', 'no-cache, no-store, must-revalidate')
        self.send_header('Pragma', 'no-cache')
        self.send_header('Expires', '0')
        super().end_headers()

def open_browser():
    webbrowser.open(f'http://localhost:{PORT}/jsp/login.jsp')

if __name__ == "__main__":
    with socketserver.TCPServer(("", PORT), MyHTTPRequestHandler) as httpd:
        print(f"🚀 Premium Travel Server Starting...")
        print(f"📡 Server running at: http://localhost:{PORT}")
        print(f"🌐 Login page: http://localhost:{PORT}/jsp/login.jsp")
        print(f"⚡ Press Ctrl+C to stop the server")
        
        # Auto-open browser after 2 seconds
        Timer(2.0, open_browser).start()
        
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print(f"\n🛑 Server stopped!")
            httpd.shutdown()