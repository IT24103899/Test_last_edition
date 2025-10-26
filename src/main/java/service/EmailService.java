package service;

import jakarta.mail.*;
import jakarta.mail.internet.*;
import java.util.Properties;

public class EmailService {
    private static final String EMAIL_USERNAME = "your-email@gmail.com"; // Replace with actual email
    private static final String EMAIL_PASSWORD = "your-app-password"; // Replace with actual app password

    public static void sendBookingNotification(String username, String message) {
        // For now, just log the email that would be sent
        System.out.println("📧 Would send email to: " + username);
        System.out.println("📧 Message: " + message);
        
        // Uncomment and configure below code when ready to implement actual email sending
        /*
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");

        Session session = Session.getInstance(props, new Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(EMAIL_USERNAME, EMAIL_PASSWORD);
            }
        });

        try {
            Message mimeMessage = new MimeMessage(session);
            mimeMessage.setFrom(new InternetAddress(EMAIL_USERNAME));
            mimeMessage.setRecipients(Message.RecipientType.TO, InternetAddress.parse(username));
            mimeMessage.setSubject("Booking Update");
            mimeMessage.setText(message);

            Transport.send(mimeMessage);
            System.out.println("✅ Email sent successfully to " + username);
        } catch (MessagingException e) {
            System.err.println("❌ Failed to send email: " + e.getMessage());
            throw new RuntimeException(e);
        }
        */
    }
}