package model;

public class RoutePrice {
    private int id;
    private String fromCity;
    private String toCity;
    private double basePrice;
    private int distanceKm;
    private String estimatedTime;

    // Default constructor
    public RoutePrice() {}

    // Constructor with fields
    public RoutePrice(int id, String fromCity, String toCity, double basePrice, int distanceKm, String estimatedTime) {
        this.id = id;
        this.fromCity = fromCity;
        this.toCity = toCity;
        this.basePrice = basePrice;
        this.distanceKm = distanceKm;
        this.estimatedTime = estimatedTime;
    }

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getFromCity() { return fromCity; }
    public void setFromCity(String fromCity) { this.fromCity = fromCity; }

    public String getToCity() { return toCity; }
    public void setToCity(String toCity) { this.toCity = toCity; }

    public double getBasePrice() { return basePrice; }
    public void setBasePrice(double basePrice) { this.basePrice = basePrice; }

    public int getDistanceKm() { return distanceKm; }
    public void setDistanceKm(int distanceKm) { this.distanceKm = distanceKm; }

    public String getEstimatedTime() { return estimatedTime; }
    public void setEstimatedTime(String estimatedTime) { this.estimatedTime = estimatedTime; }

    public String getRouteString() {
        return fromCity + " - " + toCity;
    }
}