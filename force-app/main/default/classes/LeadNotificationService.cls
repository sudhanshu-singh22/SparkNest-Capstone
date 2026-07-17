public class LeadNotificationService {

    @future
    public static void sendWelcomeEmail(String leadEmail) {

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[] { leadEmail });
        mail.setSubject('Welcome to SparkNest!');

        mail.setPlainTextBody(
            'Hello,\n\n' +
            'Welcome to SparkNest!\n\n' +
            'Thank you for showing interest in our services. ' +
            'Your lead has been successfully registered in our system.\n\n' +
            'Our team will review your details and contact you soon.\n\n' +
            'If you have any questions, feel free to reply to this email.\n\n' +
            'Best Regards,\n' +
            'SparkNest Team'
        );

        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
}