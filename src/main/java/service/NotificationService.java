package service;

import websocket.NotificationWebSocket;
import java.util.Properties;
import jakarta.mail.*;
import jakarta.mail.internet.*;

public class NotificationService {
    
    public static void sendBookingConfirmation(String username, String email, String phone, String bookingRef) {
        NotificationWebSocket.sendNotification(username, "booking", "Booking Confirmed", 
            "Your booking " + bookingRef + " has been confirmed!");
        
        sendEmail(email, "Booking Confirmation", 
            "Your bus booking " + bookingRef + " is confirmed. Have a safe journey!");
        
        sendSMS(phone, "Bus booking " + bookingRef + " confirmed. Check email for details.");
    }
    
    public static void sendBookingReminder(String username, String email, String phone, String bookingRef, String travelDate) {
        NotificationWebSocket.sendNotification(username, "reminder", "Travel Reminder", 
            "Your journey is tomorrow! Booking: " + bookingRef);
        
        sendEmail(email, "Travel Reminder", 
            "Reminder: Your bus journey is scheduled for " + travelDate + ". Booking: " + bookingRef);
        
        sendSMS(phone, "Travel reminder: Journey tomorrow. Booking: " + bookingRef);
    }
    
    private static final String EMAIL_USERNAME = System.getenv("EMAIL_USERNAME");
    private static final String EMAIL_PASSWORD = System.getenv("EMAIL_PASSWORD");
    
    private static void sendEmail(String to, String subject, String body) {
        // For development/testing, just log the email
        if (EMAIL_USERNAME == null || EMAIL_PASSWORD == null) {
            System.out.println("📧 Would send email to: " + to);
            System.out.println("📧 Subject: " + subject);
            System.out.println("📧 Message: " + body);
            return;
        }
        
        try {
            Properties props = new Properties();
            props.put("mail.smtp.host", "smtp.gmail.com");
            props.put("mail.smtp.port", "587");
            props.put("mail.smtp.auth", "true");
            props.put("mail.smtp.starttls.enable", "true");
            
            Session session = Session.getInstance(props, new Authenticator() {
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(EMAIL_USERNAME, EMAIL_PASSWORD);
                }
            });
            
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(EMAIL_USERNAME));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(to));
            message.setSubject(subject);
            message.setText(body);
            
            Transport.send(message);
            System.out.println("✅ Email sent successfully to " + to);
        } catch (Exception e) {
            System.err.println("❌ Email failed: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    private static void sendSMS(String phone, String message) {
        System.out.println("SMS to " + phone + ": " + message);
    }
}