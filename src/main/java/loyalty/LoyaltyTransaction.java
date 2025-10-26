package loyalty;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class LoyaltyTransaction {
    private int id;
    private int userId;
    private int points;
    private String transactionType; // EARNED or REDEEMED
    private String reason;
    private LocalDateTime createdAt;
    
    // Constructors
    public LoyaltyTransaction() {}
    
    public LoyaltyTransaction(int userId, int points, String transactionType, String reason) {
        this.userId = userId;
        this.points = points;
        this.transactionType = transactionType;
        this.reason = reason;
        this.createdAt = LocalDateTime.now();
    }
    
    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }
    
    public int getPoints() { return points; }
    public void setPoints(int points) { this.points = points; }
    
    public String getTransactionType() { return transactionType; }
    public void setTransactionType(String transactionType) { this.transactionType = transactionType; }
    
    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
    
    public String getFormattedDate() {
        return createdAt.format(DateTimeFormatter.ofPattern("MMM dd, yyyy HH:mm"));
    }
    
    public String getPointsDisplay() {
        return transactionType.equals("EARNED") ? "+" + points : "-" + points;
    }
}