package model;

import java.math.BigDecimal;
import java.sql.Date;
import java.sql.Timestamp;

public class Bus {
    private int id;
    private String busId;
    private String busNumber;
    private String busName;
    private int capacity;
    private String busType;
    private String status;
    private String driverName;
    private String driverPhone;
    private String route;
    private BigDecimal farePerKm;
    private String registrationNumber;
    private String model;
    private int yearOfManufacture;
    private Date lastMaintenanceDate;
    private Date nextMaintenanceDate;
    private Timestamp createdAt;
    private Timestamp updatedAt;

    public Bus() {}

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getBusId() { return busId; }
    public void setBusId(String busId) { this.busId = busId; }

    public String getBusNumber() { return busNumber; }
    public void setBusNumber(String busNumber) { this.busNumber = busNumber; }

    public String getBusName() { return busName; }
    public void setBusName(String busName) { this.busName = busName; }

    public int getCapacity() { return capacity; }
    public void setCapacity(int capacity) { this.capacity = capacity; }

    public String getBusType() { return busType; }
    public void setBusType(String busType) { this.busType = busType; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getDriverName() { return driverName; }
    public void setDriverName(String driverName) { this.driverName = driverName; }

    public String getDriverPhone() { return driverPhone; }
    public void setDriverPhone(String driverPhone) { this.driverPhone = driverPhone; }

    public String getRoute() { return route; }
    public void setRoute(String route) { this.route = route; }

    public BigDecimal getFarePerKm() { return farePerKm; }
    public void setFarePerKm(BigDecimal farePerKm) { this.farePerKm = farePerKm; }

    public String getRegistrationNumber() { return registrationNumber; }
    public void setRegistrationNumber(String registrationNumber) { this.registrationNumber = registrationNumber; }

    public String getModel() { return model; }
    public void setModel(String model) { this.model = model; }

    public int getYearOfManufacture() { return yearOfManufacture; }
    public void setYearOfManufacture(int yearOfManufacture) { this.yearOfManufacture = yearOfManufacture; }

    public Date getLastMaintenanceDate() { return lastMaintenanceDate; }
    public void setLastMaintenanceDate(Date lastMaintenanceDate) { this.lastMaintenanceDate = lastMaintenanceDate; }

    public Date getNextMaintenanceDate() { return nextMaintenanceDate; }
    public void setNextMaintenanceDate(Date nextMaintenanceDate) { this.nextMaintenanceDate = nextMaintenanceDate; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }
}