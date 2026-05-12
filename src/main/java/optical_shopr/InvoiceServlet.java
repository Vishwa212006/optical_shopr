package optical_shopr;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/InvoiceServlet")
public class InvoiceServlet extends HttpServlet {
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String orderId = request.getParameter("id");
        
        // Tell the browser we are sending XML
        response.setContentType("text/xml");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        
        if (orderId == null || orderId.trim().isEmpty()) {
            out.println("<?xml version=\"1.0\"?><error>Order ID is required.</error>");
            return;
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            // NOTE: Update your database password!
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/optical_shop", "root", "Vishwa@21");
            PreparedStatement ps = con.prepareStatement("SELECT * FROM orders WHERE order_id = ?");
            ps.setInt(1, Integer.parseInt(orderId));
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                // 1. Standard XML Header
                out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");
                
                // 2. THE MAGIC LINK: This tells the browser to use your XSL file to style the XML!
                out.println("<?xml-stylesheet type=\"text/xsl\" href=\"invoice.xsl\"?>");
                
                // 3. Output the Database data inside XML tags
                out.println("<invoice>");
                out.println("  <orderId>" + rs.getInt("order_id") + "</orderId>");
                out.println("  <customerName><![CDATA[" + rs.getString("customer_name") + "]]></customerName>");
                out.println("  <location><![CDATA[" + rs.getString("location") + "]]></location>");
                out.println("  <productName><![CDATA[" + rs.getString("product_name") + "]]></productName>");
                out.println("  <totalAmount>" + rs.getDouble("total_amount") + "</totalAmount>");
                out.println("  <paymentMethod><![CDATA[" + rs.getString("payment_method") + "]]></paymentMethod>");
                out.println("  <orderDate>" + rs.getTimestamp("order_date") + "</orderDate>");
                out.println("</invoice>");
            } else {
                out.println("<?xml version=\"1.0\"?><error>Order not found.</error>");
            }
            con.close();
            
        } catch (Exception e) {
            out.println("<?xml version=\"1.0\"?><error>" + e.getMessage() + "</error>");
        }
    }
}