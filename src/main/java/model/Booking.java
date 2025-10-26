package model;

import java.sql.Date;
import java.sql.Timestamp;

public class Booking {
    private int bookingId;
    private int originalBookingId;  // New field for book_manager_table
    private String username;
    private String busId;
    private String route;
    private Date travelDate;
    private int passengers;
    private String seatNumbers;
    private String contact;
    private double totalFare;
    private double baseFare;
    private double taxes;
    private double serviceFee;
    private String status;
    private Timestamp bookingDate;
    private Timestamp lastModified;  // New field for book_manager_table

    // Constructors
    public Booking() {}

    public Booking(String username, String busId, String route, Date travelDate, 
                   int passengers, String seatNumbers, String contact, double totalFare) {
        this.username = username;
        this.busId = busId;
        this.route = route;
        this.travelDate = travelDate;
        this.passengers = passengers;
        this.seatNumbers = seatNumbers;
        this.contact = contact;
        this.totalFare = totalFare;
        this.status = "CONFIRMED";
        this.bookingDate = new Timestamp(System.currentTimeMillis());
    }

    // Getters and Setters
    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getBusId() { return busId; }
    public void setBusId(String busId) { this.busId = busId; }

    public String getRoute() { return route; }
    public void setRoute(String route) { this.route = route; }

    public Date getTravelDate() { return travelDate; }
    public void setTravelDate(Date travelDate) { this.travelDate = travelDate; }

    public int getPassengers() { return passengers; }
    public void setPassengers(int passengers) { this.passengers = passengers; }

    public String getSeatNumbers() { return seatNumbers; }
    public void setSeatNumbers(String seatNumbers) { this.seatNumbers = seatNumbers; }

    public String getContact() { return contact; }
    public void setContact(String contact) { this.contact = contact; }

    public double getTotalFare() { return totalFare; }
    public void setTotalFare(double totalFare) { this.totalFare = totalFare; }

    public double getBaseFare() { return baseFare; }
    public void setBaseFare(double baseFare) { this.baseFare = baseFare; }

    public double getTaxes() { return taxes; }
    public void setTaxes(double taxes) { this.taxes = taxes; }

    public double getServiceFee() { return serviceFee; }
    public void setServiceFee(double serviceFee) { this.serviceFee = serviceFee; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Timestamp getBookingDate() { return bookingDate; }
    public void setBookingDate(Timestamp bookingDate) { this.bookingDate = bookingDate; }

    public int getOriginalBookingId() { return originalBookingId; }
    public void setOriginalBookingId(int originalBookingId) { this.originalBookingId = originalBookingId; }

    public Timestamp getLastModified() { return lastModified; }
    public void setLastModified(Timestamp lastModified) { this.lastModified = lastModified; }
}