package model;

import java.sql.Timestamp;

/**
 * Model class for bus GPS location tracking
 */
public class BusLocation {
    private int locationId;
    private String busNumber;
    private double latitude;
    private double longitude;
    private double speed;
    private String direction;
    private Timestamp lastUpdate;
    private String status; // MOVING, STOPPED, MAINTENANCE, OFFLINE
    private String currentRoute;
    
    // Constructors
    public BusLocation() {}
    
    public BusLocation(String busNumber, double latitude, double longitude, double speed, String direction, String status) {
        this.busNumber = busNumber;
        this.latitude = latitude;
        this.longitude = longitude;
        this.speed = speed;
        this.direction = direction;
        this.status = status;
        this.lastUpdate = new Timestamp(System.currentTimeMillis());
    }
    
    // Getters and Setters
    public int getLocationId() { return locationId; }
    public void setLocationId(int locationId) { this.locationId = locationId; }
    
    public String getBusNumber() { return busNumber; }
    public void setBusNumber(String busNumber) { this.busNumber = busNumber; }
    
    public double getLatitude() { return latitude; }
    public void setLatitude(double latitude) { this.latitude = latitude; }
    
    public double getLongitude() { return longitude; }
    public void setLongitude(double longitude) { this.longitude = longitude; }
    
    public double getSpeed() { return speed; }
    public void setSpeed(double speed) { this.speed = speed; }
    
    public String getDirection() { return direction; }
    public void setDirection(String direction) { this.direction = direction; }
    
    public Timestamp getLastUpdate() { return lastUpdate; }
    public void setLastUpdate(Timestamp lastUpdate) { this.lastUpdate = lastUpdate; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    public String getCurrentRoute() { return currentRoute; }
    public void setCurrentRoute(String currentRoute) { this.currentRoute = currentRoute; }
}