package model;

import java.sql.Date;
import java.sql.Timestamp;

/**
 * Model class for bus maintenance scheduling
 */
public class MaintenanceSchedule {
    private int scheduleId;
    private String busNumber;
    private String maintenanceType; // ROUTINE, EMERGENCY, INSPECTION, REPAIR
    private Date scheduledDate;
    private String description;
    private String status; // SCHEDULED, IN_PROGRESS, COMPLETED, OVERDUE
    private int estimatedHours;
    private double estimatedCost;
    private String assignedTechnician;
    private Timestamp createdAt;
    private Timestamp completedAt;
    private String notes;
    
    // Constructors
    public MaintenanceSchedule() {}
    
    public MaintenanceSchedule(String busNumber, String maintenanceType, Date scheduledDate, String description, int estimatedHours) {
        this.busNumber = busNumber;
        this.maintenanceType = maintenanceType;
        this.scheduledDate = scheduledDate;
        this.description = description;
        this.estimatedHours = estimatedHours;
        this.status = "SCHEDULED";
        this.createdAt = new Timestamp(System.currentTimeMillis());
    }
    
    // Getters and Setters
    public int getScheduleId() { return scheduleId; }
    public void setScheduleId(int scheduleId) { this.scheduleId = scheduleId; }
    
    public String getBusNumber() { return busNumber; }
    public void setBusNumber(String busNumber) { this.busNumber = busNumber; }
    
    public String getMaintenanceType() { return maintenanceType; }
    public void setMaintenanceType(String maintenanceType) { this.maintenanceType = maintenanceType; }
    
    public Date getScheduledDate() { return scheduledDate; }
    public void setScheduledDate(Date scheduledDate) { this.scheduledDate = scheduledDate; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    public int getEstimatedHours() { return estimatedHours; }
    public void setEstimatedHours(int estimatedHours) { this.estimatedHours = estimatedHours; }
    
    public double getEstimatedCost() { return estimatedCost; }
    public void setEstimatedCost(double estimatedCost) { this.estimatedCost = estimatedCost; }
    
    public String getAssignedTechnician() { return assignedTechnician; }
    public void setAssignedTechnician(String assignedTechnician) { this.assignedTechnician = assignedTechnician; }
    
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
    
    public Timestamp getCompletedAt() { return completedAt; }
    public void setCompletedAt(Timestamp completedAt) { this.completedAt = completedAt; }
    
    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
}