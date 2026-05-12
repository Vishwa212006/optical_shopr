package optical_shopr;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/ManageProductServlet")
public class ManageProductServlet extends HttpServlet 
{
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || !"admin".equals(session.getAttribute("role"))) 
        {
            response.sendRedirect("index.html");
            return;
        }
        String action = request.getParameter("action");
        try 
        {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/optical_shop", "root", "Vishwa@21");
            if ("add".equals(action)) 
            {
                String name = request.getParameter("productName");
                double price = Double.parseDouble(request.getParameter("price"));
                String imageUrl = request.getParameter("imageUrl");
                PreparedStatement ps = con.prepareStatement("INSERT INTO products (product_name, price, image_url) VALUES (?, ?, ?)");
                ps.setString(1, name);
                ps.setDouble(2, price);
                ps.setString(3, imageUrl);
                ps.executeUpdate();
            } 
            else if ("delete".equals(action)) 
            {
                int id = Integer.parseInt(request.getParameter("productId"));
                PreparedStatement ps = con.prepareStatement("DELETE FROM products WHERE product_id=?");
                ps.setInt(1, id);
                ps.executeUpdate();   
            } 
            else if ("update".equals(action)) 
            {
                int id = Integer.parseInt(request.getParameter("productId"));
                String name = request.getParameter("productName");
                double price = Double.parseDouble(request.getParameter("price"));
                String imageUrl = request.getParameter("imageUrl");
                PreparedStatement ps = con.prepareStatement("UPDATE products SET product_name=?, price=?, image_url=? WHERE product_id=?");
                ps.setString(1, name);
                ps.setDouble(2, price);
                ps.setString(3, imageUrl);
                ps.setInt(4, id);
                ps.executeUpdate();
            }
            con.close();
            response.sendRedirect("adminHome.jsp#inventory");  
        } 
        catch (Exception e) 
        {
            e.printStackTrace();
            response.getWriter().println("<script>alert('Database Error!'); window.location='adminHome.jsp';</script>");
        }
    }
}