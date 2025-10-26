<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String role = (String) session.getAttribute("userRole");
    if (!"admin".equals(role) && !"staff".equals(role)) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Chat Management</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <%@ include file="includes/admin-styles.jsp" %>

</head>
<body>
    <%@ include file="includes/admin-navbar.jsp" %>
    
    <div class="admin-content">
        <div class="page-header">
            <h1><i class="fas fa-comments"></i> Chat Management</h1>
            <p>Manage customer conversations and support requests</p>
        </div>
        
        <div class="content-card">
            <div class="chat-container">
                <div class="chat-sidebar">
                    <div class="sidebar-header">
                        <h3><i class="fas fa-users"></i> Conversations</h3>
                    </div>
                    <div class="conversation-list" id="conversationList">
                        <div class="loading-state">
                            <i class="fas fa-spinner fa-spin"></i>
                            <p>Loading conversations...</p>
                        </div>
                    </div>
                </div>
                
                <div class="chat-main">
                    <div class="chat-header" id="chatHeader">
                        <i class="fas fa-comment-dots"></i> Select a conversation to start chatting
                    </div>
                    
                    <div class="chat-messages" id="chatMessages">
                        <div class="no-conversation">
                            <div class="empty-state">
                                <i class="fas fa-comments"></i>
                                <h3>No Conversation Selected</h3>
                                <p>Choose a customer conversation from the sidebar to begin</p>
                            </div>
                        </div>
                    </div>
                    
                    <div class="chat-input" id="chatInput" style="display: none;">
                        <input type="text" id="messageInput" placeholder="Type your response..." onkeypress="handleKeyPress(event)">
                        <button class="btn btn-primary" onclick="sendMessage()">
                            <i class="fas fa-paper-plane"></i> Send
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        let currentCustomer = null;
        let conversations = {};
        
        function loadConversations() {
            fetch('/chat')
                .then(response => {
                    console.log('Response status:', response.status);
                    return response.json();
                })
                .then(response => response.json())
                .then(data => {
                    conversations = data;
                    displayConversations();
                })
                .catch(error => console.error('Error loading conversations:', error));
        }
        
        function displayConversations() {
            const listElement = document.getElementById('conversationList');
            
            if (Object.keys(conversations).length === 0) {
                listElement.innerHTML = '<div style="padding: 2rem; text-align: center; color: rgba(255, 255, 255, 0.6);">No conversations yet</div>';
                return;
            }
            
            let html = '';
            Object.keys(conversations).forEach(chatKey => {
                const messages = conversations[chatKey];
                if (messages.length > 0) {
                    const customer = chatKey.split('_').find(user => user !== 'admin');
                    const lastMessage = messages[messages.length - 1];
                    
                    html += `
                        <div class="conversation-item" onclick="selectConversation('${customer}')">
                            <div class="conversation-name">${customer}</div>
                            <div class="conversation-preview">${lastMessage.message.substring(0, 50)}...</div>
                        </div>
                    `;
                }
            });
            
            listElement.innerHTML = html;
        }
        
        function selectConversation(customer) {
            currentCustomer = customer;
            
            // Update active conversation
            document.querySelectorAll('.conversation-item').forEach(item => {
                item.classList.remove('active');
            });
            event.target.closest('.conversation-item').classList.add('active');
            
            // Update header
            document.getElementById('chatHeader').innerHTML = `
                <i class="fas fa-user"></i> Chatting with ${customer}
            `;
            
            // Show input
            document.getElementById('chatInput').style.display = 'flex';
            
            // Load messages
            loadMessages(customer);
        }
        
        function loadMessages(customer) {
            const chatKey = getChatKey('admin', customer);
            const messages = conversations[chatKey] || [];
            
            const messagesDiv = document.getElementById('chatMessages');
            messagesDiv.innerHTML = '';
            
            messages.forEach(msg => {
                const isAdmin = msg.sender === 'admin' || msg.senderRole === 'admin';
                displayMessage(msg.message, isAdmin ? 'sent' : 'received', isAdmin ? 'You' : msg.sender);
            });
        }
        
        function sendMessage() {
            const input = document.getElementById('messageInput');
            const message = input.value.trim();
            
            if (message && currentCustomer) {
                const formData = new FormData();
                formData.append('action', 'send');
                formData.append('message', message);
                formData.append('recipient', currentCustomer);
                
                fetch('/chat', {
                    method: 'POST',
                    body: formData
                })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        displayMessage(message, 'sent', 'You');
                        input.value = '';
                        // Refresh conversations to update preview
                        setTimeout(loadConversations, 500);
                    }
                })
                .catch(error => console.error('Error sending message:', error));
            }
        }
        
        function displayMessage(message, type, sender) {
            const messagesDiv = document.getElementById('chatMessages');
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
        
        function getChatKey(user1, user2) {
            return user1.localeCompare(user2) < 0 ? `${user1}_${user2}` : `${user2}_${user1}`;
        }
        
        // Load conversations on page load and refresh every 5 seconds
        loadConversations();
        setInterval(loadConversations, 5000);
    </script>
</body>
</html>