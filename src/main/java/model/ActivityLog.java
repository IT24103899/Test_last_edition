package model;

import java.sql.Timestamp;

/**
 * Model class for user activity logging
 */
public class ActivityLog {
    private int logId;
    private int userId;
    private String username;
    private String activity;
    private String ipAddress;
    private Timestamp timestamp;
    private String status;
    
    // Constructors
    public ActivityLog() {}
    
    public ActivityLog(int userId, String username, String activity, String ipAddress, String status) {
        this.userId = userId;
        this.username = username;
        this.activity = activity;
        this.ipAddress = ipAddress;
        this.status = status;
        this.timestamp = new Timestamp(System.currentTimeMillis());
    }
    
    // Getters and Setters
    public int getLogId() { return logId; }
    public void setLogId(int logId) { this.logId = logId; }
    
    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }
    
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    
    public String getActivity() { return activity; }
    public void setActivity(String activity) { this.activity = activity; }
    
    public String getIpAddress() { return ipAddress; }
    public void setIpAddress(String ipAddress) { this.ipAddress = ipAddress; }
    
    public Timestamp getTimestamp() { return timestamp; }
    public void setTimestamp(Timestamp timestamp) { this.timestamp = timestamp; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}