package optical_shopr;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/AddToCartServlet")
public class AddToCartServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) 
        {
            response.sendRedirect("index.html");
            return;
        }
        String username = (String) session.getAttribute("username");
        String productName = request.getParameter("productName");
        String price = request.getParameter("price");        
        // Dynamically figure out where to send the user back to
        String redirectPage = request.getParameter("redirectPage");
        if (redirectPage == null || redirectPage.isEmpty()) 
        {
            redirectPage = "UserDashboardServlet";
        }
        try
        {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/optical_shop", "root", "Vishwa@21");            
            PreparedStatement ps = con.prepareStatement("INSERT INTO cart (username, product_name, price) VALUES (?, ?, ?)");
            ps.setString(1, username);
            ps.setString(2, productName);
            ps.setDouble(3, Double.parseDouble(price));           
            ps.executeUpdate();
            con.close();            
            // Redirect back to whichever page sent the request
            response.sendRedirect(redirectPage + "?cartSuccess=true");            
        } 
        catch (Exception e) 
        {
            e.printStackTrace();
            response.getWriter().println("<script>alert('Error adding to cart'); window.history.back();</script>");
        }
    }
}