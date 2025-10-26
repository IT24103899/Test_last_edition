package websocket;

import jakarta.websocket.OnClose;
import jakarta.websocket.OnError;
import jakarta.websocket.OnOpen;
import jakarta.websocket.Session;
import jakarta.websocket.server.ServerEndpoint;
import com.google.gson.Gson;
import java.io.IOException;
import java.util.Collections;
import java.util.HashMap;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;

@ServerEndpoint("/notifications")
public class NotificationWebSocket {
    
    private static Map<String, Session> userSessions = new ConcurrentHashMap<>();
    private static Gson gson = new Gson();
    
    @OnOpen
    public void onOpen(Session session) {
        String user = session.getRequestParameterMap().get("username") != null ? 
                     session.getRequestParameterMap().get("username").get(0) : "anonymous";
        userSessions.put(user, session);
        System.out.println("Notification WebSocket opened for user: " + user);
    }
    
    @OnClose
    public void onClose(Session session) {
        userSessions.entrySet().removeIf(entry -> entry.getValue().equals(session));
        System.out.println("Notification WebSocket closed");
    }
    
    @OnError
    public void onError(Session session, Throwable throwable) {
        System.err.println("Notification WebSocket error: " + throwable.getMessage());
        userSessions.entrySet().removeIf(entry -> entry.getValue().equals(session));
    }
    
    public static void sendNotification(String username, String type, String title, String message) {
        Session session = userSessions.get(username);
        if (session != null && session.isOpen()) {
            try {
                Map<String, String> notification = new HashMap<>();
                notification.put("type", type);
                notification.put("title", title);
                notification.put("message", message);
                notification.put("timestamp", String.valueOf(System.currentTimeMillis()));
                
                String json = gson.toJson(notification);
                session.getBasicRemote().sendText(json);
            } catch (IOException e) {
                e.printStackTrace();
            }
        }
    }
    
    public static void broadcastToAdmins(String type, String title, String message) {
        // Broadcast to all admin users (you can filter by role)
        userSessions.forEach((username, session) -> {
            if (session.isOpen()) {
                sendNotification(username, type, title, message);
            }
        });
    }
}