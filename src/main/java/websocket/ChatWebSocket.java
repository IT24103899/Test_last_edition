package websocket;

import jakarta.websocket.*;
import jakarta.websocket.server.ServerEndpoint;
import com.google.gson.Gson;
import java.io.IOException;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@ServerEndpoint("/chat")
public class ChatWebSocket {
    
    private static Map<String, Session> userSessions = new ConcurrentHashMap<>();
    private static Map<String, Session> adminSessions = new ConcurrentHashMap<>();
    private static Gson gson = new Gson();
    
    @OnOpen
    public void onOpen(Session session) {
        String username = session.getRequestParameterMap().get("username") != null ? 
                         session.getRequestParameterMap().get("username").get(0) : "anonymous";
        String role = session.getRequestParameterMap().get("role") != null ? 
                     session.getRequestParameterMap().get("role").get(0) : "passenger";
        
        if ("admin".equals(role) || "staff".equals(role)) {
            adminSessions.put(username, session);
            System.out.println("Admin chat session opened: " + username);
        } else {
            userSessions.put(username, session);
            System.out.println("User chat session opened: " + username);
        }
    }
    
    @OnMessage
    public void onMessage(String message, Session session) {
        try {
            ChatMessage chatMessage = gson.fromJson(message, ChatMessage.class);
            
            if ("admin".equals(chatMessage.senderRole) || "staff".equals(chatMessage.senderRole)) {
                // Admin/Staff message to user
                Session userSession = userSessions.get(chatMessage.recipient);
                if (userSession != null && userSession.isOpen()) {
                    userSession.getBasicRemote().sendText(message);
                }
            } else {
                // User message to admin/staff
                adminSessions.values().forEach(adminSession -> {
                    if (adminSession.isOpen()) {
                        try {
                            adminSession.getBasicRemote().sendText(message);
                        } catch (IOException e) {
                            e.printStackTrace();
                        }
                    }
                });
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
    
    @OnClose
    public void onClose(Session session) {
        userSessions.entrySet().removeIf(entry -> entry.getValue().equals(session));
        adminSessions.entrySet().removeIf(entry -> entry.getValue().equals(session));
        System.out.println("Chat session closed");
    }
    
    @OnError
    public void onError(Session session, Throwable throwable) {
        System.err.println("Chat WebSocket error: " + throwable.getMessage());
        userSessions.entrySet().removeIf(entry -> entry.getValue().equals(session));
        adminSessions.entrySet().removeIf(entry -> entry.getValue().equals(session));
    }
    
    public static class ChatMessage {
        public String sender;
        public String senderRole;
        public String recipient;
        public String message;
        public String timestamp;
        public String type;
    }
}