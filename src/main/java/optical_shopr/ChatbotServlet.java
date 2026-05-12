package optical_shopr;


import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/ChatbotServlet")
public class ChatbotServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Get the message sent by the user via AJAX
        String userMessage = request.getParameter("message");
        if (userMessage == null) userMessage = "";
        
        userMessage = userMessage.toLowerCase().trim();
        String botResponse = "";

        // Simple Rule-Based Chatbot Logic
        if (userMessage.contains("hi") || userMessage.contains("hello") || userMessage.contains("hey")) {
            botResponse = "Hello! Welcome to ClearVision Optics. How can I help you today?";
        } 
        // NEW: Operating Hours
        else if (userMessage.contains("time") || userMessage.contains("hour") || userMessage.contains("open") || userMessage.contains("close")) {
            botResponse = "Our live chat and retail store are open from 9:00 AM to 8:00 PM, Monday through Saturday. We are closed on Sundays.";
        }
        // NEW: Location and Address
        else if (userMessage.contains("location") || userMessage.contains("address") || userMessage.contains("where")) {
            botResponse = "Our main store is located at 123 Vision Avenue, Chennai. We also provide fast shipping nationwide!";
        }
        // NEW: Warranty Information
        else if (userMessage.contains("warranty") || userMessage.contains("guarantee")) {
            botResponse = "All our frames come with a 1-year manufacturing warranty. Lenses include a 6-month anti-scratch guarantee.";
        }
        // NEW: Eye Tests and Appointments
        else if (userMessage.contains("test") || userMessage.contains("check") || userMessage.contains("appointment")) {
            botResponse = "We offer free computerized eye testing at our physical clinic! You can walk in anytime during our operating hours.";
        }
        // NEW: Discounts and Offers
        else if (userMessage.contains("discount") || userMessage.contains("offer") || userMessage.contains("sale") || userMessage.contains("coupon")) {
            botResponse = "Use code 'VISION20' at checkout for 20% off your first pair of sunglasses! We also offer free shipping on prepaid orders.";
        }
        // Existing features
        else if (userMessage.contains("delivery") || userMessage.contains("shipping") || userMessage.contains("track")) {
            botResponse = "Standard delivery takes 3-5 business days. We also offer Cash on Delivery for orders under ₹4000!";
        } 
        else if (userMessage.contains("return") || userMessage.contains("refund") || userMessage.contains("cancel")) {
            botResponse = "You can cancel your order up to 1 day before delivery. We offer a 14-day return policy for unused glasses.";
        } 
        else if (userMessage.contains("power") || userMessage.contains("prescription") || userMessage.contains("lens")) {
            botResponse = "Currently, we sell standard frames and sunglasses. Prescription lens customization is coming soon!";
        } 
        else if (userMessage.contains("payment") || userMessage.contains("pay")) {
            botResponse = "We accept Credit/Debit Cards, UPI (GPay/PhonePe, Paytm), and Cash on Delivery.";
        } 
        else if (userMessage.contains("contact") || userMessage.contains("support") || userMessage.contains("call")) {
            botResponse = "You can reach our support team at support@clearvision.com or call us toll-free at 1800-123-4567.";
        } 
        else {
            botResponse = "I am a virtual assistant and I didn't quite catch that. Try asking about our 'hours', 'offers', 'delivery', or 'returns'!";
        }

        // Send the response back to the frontend as plain text
        response.setContentType("text/plain");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write(botResponse);
    }
}