package optical_shopr;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/RemoveFromCartServlet")
public class RemoveFromCartServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect("index.html");
            return;
        }

        String username = (String) session.getAttribute("username");
        String cartId = request.getParameter("cartId");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/optical_shop", "root", "Vishwa@21");
            
            // Delete the specific item for this specific user
            PreparedStatement ps = con.prepareStatement("DELETE FROM cart WHERE cart_id=? AND username=?");
            ps.setInt(1, Integer.parseInt(cartId));
            ps.setString(2, username);
            
            ps.executeUpdate();
            con.close();
            
            // Redirect back to the cart page with a success flag
            response.sendRedirect("cart.jsp?removed=true");
            
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("<script>alert('Error removing item'); window.location='cart.jsp';</script>");
        }
    }
}
