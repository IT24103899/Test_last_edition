package model;



/**
 * Bus entity representing a bus in the fleet
 */
public class Bus {
    private int id;
    private String busId;
    private String model;
    private int capacity;
    private String status;
    private String route;
    private String lastMaintenance;
    private String nextMaintenance;

    // Default constructor
    public Bus() {}

    // Parameterized constructor (optional)
    public Bus(String busId, String model, int capacity, String status,
               String route, String lastMaintenance, String nextMaintenance) {
        this.busId = busId;
        this.model = model;
        this.capacity = capacity;
        this.status = status;
        this.route = route;
        this.lastMaintenance = lastMaintenance;
        this.nextMaintenance = nextMaintenance;
    }

    // Getters and Setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getBusId() { return busId; }
    public void setBusId(String busId) { this.busId = busId; }

    public String getModel() { return model; }
    public void setModel(String model) { this.model = model; }

    public int getCapacity() { return capacity; }
    public void setCapacity(int capacity) { this.capacity = capacity; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getRoute() { return route; }
    public void setRoute(String route) { this.route = route; }

    public String getLastMaintenance() { return lastMaintenance; }
    public void setLastMaintenance(String lastMaintenance) {
        this.lastMaintenance = lastMaintenance;
    }

    public String getNextMaintenance() { return nextMaintenance; }
    public void setNextMaintenance(String nextMaintenance) {
        this.nextMaintenance = nextMaintenance;
    }
}