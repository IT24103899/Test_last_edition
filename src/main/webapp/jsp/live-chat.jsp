<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String username = (String) session.getAttribute("loggedInUser");
    String role = (String) session.getAttribute("userRole");
    if (username == null) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Live Chat Support - Premium Travel</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel=\"stylesheet\">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        
        body {
            font-family: 'Inter', sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .chat-container {
            width: 400px;
            height: 600px;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            border: 1px solid rgba(255, 255, 255, 0.2);
            display: flex;
            flex-direction: column;
            overflow: hidden;
        }
        
        .chat-header {
            background: rgba(255, 255, 255, 0.1);
            padding: 1rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1);
            color: white;
            font-weight: 600;
        }
        
        .chat-messages {
            flex: 1;
            padding: 1rem;
            overflow-y: auto;
            display: flex;
            flex-direction: column;
            gap: 0.5rem;
        }
        
        .message {
            max-width: 80%;
            padding: 0.75rem 1rem;
            border-radius: 15px;
            color: white;
            word-wrap: break-word;
        }
        
        .message.sent {
            align-self: flex-end;
            background: linear-gradient(135deg, #00d4ff 0%, #090979 100%);
        }
        
        .message.received {
            align-self: flex-start;
            background: rgba(255, 255, 255, 0.2);
        }
        
        .message-time {
            font-size: 0.7rem;
            opacity: 0.7;
            margin-top: 0.25rem;
        }
        
        .chat-input {
            display: flex;
            padding: 1rem;
            border-top: 1px solid rgba(255, 255, 255, 0.1);
            gap: 0.5rem;
        }
        
        .chat-input input {
            flex: 1;
            padding: 0.75rem;
            border: none;
            border-radius: 25px;
            background: rgba(255, 255, 255, 0.1);
            color: white;
            outline: none;
        }
        
        .chat-input input::placeholder {
            color: rgba(255, 255, 255, 0.6);
        }
        
        .send-btn {
            padding: 0.75rem 1rem;
            background: linear-gradient(135deg, #00ff88 0%, #00b4db 100%);
            border: none;
            border-radius: 50%;
            color: white;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .send-btn:hover {
            transform: scale(1.1);
        }
        
        .status {
            padding: 0.5rem 1rem;
            text-align: center;
            color: rgba(255, 255, 255, 0.7);
            font-size: 0.8rem;
        }
        
        .online { color: #00ff88; }
        .offline { color: #ff6b6b; }
    </style>
</head>
<body>
    <div class="chat-container">
        <div class="chat-header">
            <i class="fas fa-comments"></i> Live Support Chat
            <div class="status" id="status">Connecting...</div>
        </div>
        
        <div class="chat-messages" id="messages">
            <div class="message received">
                <div>Hello! How can I help you today?</div>
                <div class="message-time">Support Team</div>
            </div>
        </div>
        
        <div class="chat-input">
            <input type="text" id="messageInput" placeholder="Type your message..." onkeypress="handleKeyPress(event)">
            <button class="send-btn" onclick="sendMessage()">
                <i class="fas fa-paper-plane"></i>
            </button>
        </div>
    </div>
    
    <script>
        const username = '<%= username %>';
        const role = '<%= role %>';
        let ws;
        
        function connectChat() {
            document.getElementById('status').innerHTML = '<span class="online">● Online</span>';
            loadMessages();
            // Poll for new messages every 3 seconds
            setInterval(loadMessages, 3000);
        }
        
        function loadMessages() {
            fetch('${pageContext.request.contextPath}/chat?action=get&otherUser=admin')
                .then(response => response.json())
                .then(messages => {
                    const messagesDiv = document.getElementById('messages');
                    messagesDiv.innerHTML = '<div class="message received"><div>Hello! How can I help you today?</div><div class="message-time">Support Team</div></div>';
                    
                    messages.forEach(msg => {
                        const isOwn = msg.sender === username;
                        displayMessage(msg.message, isOwn ? 'sent' : 'received', isOwn ? 'You' : msg.sender);
                    });
                })
                .catch(error => console.error('Error loading messages:', error));
        }
        
        function sendMessage() {
            const input = document.getElementById('messageInput');
            const message = input.value.trim();
            
            if (message) {
                const formData = new FormData();
                formData.append('action', 'send');
                formData.append('message', message);
                formData.append('recipient', 'admin');
                
                fetch('${pageContext.request.contextPath}/chat', {
                    method: 'POST',
                    body: formData
                })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        displayMessage(message, 'sent', 'You');
                        input.value = '';
                    }
                })
                .catch(error => console.error('Error sending message:', error));
            }
        }
        
        function displayMessage(message, type, sender) {
            const messagesDiv = document.getElementById('messages');
            const messageDiv = document.createElement('div');
            messageDiv.className = `message ${type}`;
            
            const time = new Date().toLocaleTimeString();
            messageDiv.innerHTML = `
                <div>${message}</div>
                <div class="message-time">${sender} - ${time}</div>
            `;
            
            messagesDiv.appendChild(messageDiv);
            messagesDiv.scrollTop = messagesDiv.scrollHeight;
        }
        
        function handleKeyPress(event) {
            if (event.key === 'Enter') {
                sendMessage();
            }
        }
        
        // Connect when page loads
        connectChat();
    </script>
</body>
</html>