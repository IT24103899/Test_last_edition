package websocket;

import jakarta.websocket.*;
import jakarta.websocket.server.ServerEndpoint;
import com.google.gson.Gson;
import dao.BusLocationDAO;
import model.BusLocation;
import java.io.IOException;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;

@ServerEndpoint("/bus-tracking")
public class BusTrackingWebSocket {

    private static final Set<Session> sessions = Collections.synchronizedSet(new HashSet<>());
    private static ScheduledExecutorService scheduler = null;
    private static final BusLocationDAO locationDAO = new BusLocationDAO();
    private static final Gson gson = new Gson();

    static {
        // Initialize scheduler only once
        initializeScheduler();
    }

    private static void initializeScheduler() {
        if (scheduler == null || scheduler.isShutdown()) {
            scheduler = Executors.newScheduledThreadPool(1);
            System.out.println("🚌 Bus Tracking WebSocket scheduler initialized");
        }
    }

    @OnOpen
    public void onOpen(Session session) {
        try {
            sessions.add(session);
            System.out.println("✅ WebSocket connection opened: " + session.getId() +
                    " | Active connections: " + sessions.size());

            // Send initial bus locations immediately
            sendBusLocations(session);

            // Start/restart broadcasting if not already running
            startBroadcasting();

        } catch (Exception e) {
            System.err.println("❌ Error in WebSocket onOpen: " + e.getMessage());
            e.printStackTrace();
        }
    }

    @OnClose
    public void onClose(Session session) {
        try {
            sessions.remove(session);
            System.out.println("❌ WebSocket connection closed: " + session.getId() +
                    " | Remaining connections: " + sessions.size());

            // Stop broadcasting if no clients left
            if (sessions.isEmpty()) {
                stopBroadcasting();
            }

        } catch (Exception e) {
            System.err.println("❌ Error in WebSocket onClose: " + e.getMessage());
            e.printStackTrace();
        }
    }

    @OnError
    public void onError(Session session, Throwable throwable) {
        System.err.println("❌ WebSocket error for session " + session.getId() + ": " + throwable.getMessage());
        sessions.remove(session);
        throwable.printStackTrace();
    }

    @OnMessage
    public void onMessage(String message, Session session) {
        try {
            System.out.println("📨 Received WebSocket message from " + session.getId() + ": " + message);

            // Handle different types of messages
            if ("getLocations".equals(message)) {
                sendBusLocations(session);
            } else if ("ping".equals(message)) {
                session.getBasicRemote().sendText("pong");
            }

        } catch (Exception e) {
            System.err.println("❌ Error processing WebSocket message: " + e.getMessage());
            e.printStackTrace();
        }
    }

    private void sendBusLocations(Session session) {
        try {
            if (!session.isOpen()) {
                sessions.remove(session);
                return;
            }

            List<BusLocation> locations = locationDAO.getAllBusLocations();
            String json = gson.toJson(locations);

            System.out.println("📤 Sending bus locations to " + session.getId() +
                    " | Buses: " + locations.size());

            session.getBasicRemote().sendText(json);

        } catch (IOException e) {
            System.err.println("❌ Error sending bus locations to " + session.getId() + ": " + e.getMessage());
            sessions.remove(session);
        } catch (Exception e) {
            System.err.println("❌ Unexpected error in sendBusLocations: " + e.getMessage());
            e.printStackTrace();
            sessions.remove(session);
        }
    }

    private static void startBroadcasting() {
        try {
            // Cancel existing tasks if any
            if (scheduler != null && !scheduler.isShutdown()) {
                scheduler.shutdown();
            }

            // Reinitialize scheduler
            initializeScheduler();

            // Schedule broadcasting task
            scheduler.scheduleAtFixedRate(() -> {
                try {
                    if (!sessions.isEmpty()) {
                        List<BusLocation> locations = locationDAO.getAllBusLocations();
                        String json = gson.toJson(locations);

                        System.out.println("🔄 Broadcasting to " + sessions.size() +
                                " clients | Buses: " + locations.size());

                        // Send to all connected clients
                        synchronized (sessions) {
                            sessions.removeIf(session -> {
                                try {
                                    if (session.isOpen()) {
                                        session.getBasicRemote().sendText(json);
                                        return false;
                                    }
                                } catch (IOException e) {
                                    System.err.println("❌ Failed to send to " + session.getId() + ": " + e.getMessage());
                                }
                                return true; // Remove if closed or error
                            });
                        }
                    } else {
                        System.out.println("⏸️  No active WebSocket connections, skipping broadcast");
                    }
                } catch (Exception e) {
                    System.err.println("❌ Error in broadcasting task: " + e.getMessage());
                    e.printStackTrace();
                }
            }, 0, 5, TimeUnit.SECONDS); // Start immediately, then every 5 seconds

            System.out.println("🎬 Bus location broadcasting started");

        } catch (Exception e) {
            System.err.println("❌ Failed to start broadcasting: " + e.getMessage());
            e.printStackTrace();
        }
    }

    private static void stopBroadcasting() {
        try {
            if (scheduler != null && !scheduler.isShutdown()) {
                scheduler.shutdown();
                System.out.println("⏹️  Bus location broadcasting stopped");
            }
        } catch (Exception e) {
            System.err.println("❌ Error stopping broadcasting: " + e.getMessage());
            e.printStackTrace();
        }
    }

    // Method to manually trigger location update
    public static void broadcastLocationUpdate() {
        if (!sessions.isEmpty()) {
            System.out.println("🔄 Manual location update triggered");
            startBroadcasting();
        }
    }

    // Cleanup method (call this when application stops)
    public static void cleanup() {
        try {
            stopBroadcasting();

            // Close all sessions
            synchronized (sessions) {
                for (Session session : sessions) {
                    try {
                        if (session.isOpen()) {
                            session.close();
                        }
                    } catch (IOException e) {
                        System.err.println("❌ Error closing session " + session.getId() + ": " + e.getMessage());
                    }
                }
                sessions.clear();
            }

            System.out.println("🧹 WebSocket cleanup completed");

        } catch (Exception e) {
            System.err.println("❌ Error during WebSocket cleanup: " + e.getMessage());
            e.printStackTrace();
        }
    }
}