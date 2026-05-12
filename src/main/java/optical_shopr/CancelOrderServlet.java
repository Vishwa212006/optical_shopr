package optical_shopr;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/CancelOrderServlet")
public class CancelOrderServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        // 1. Security Check: Ensure the user is actually logged in
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect("index.html");
            return;
        }

        String username = (String) session.getAttribute("username");
        String orderIdStr = request.getParameter("orderId");

        if (orderIdStr != null && !orderIdStr.isEmpty()) {
            try {
                int orderId = Integer.parseInt(orderIdStr);

                // 2. Connect to Database
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/optical_shop", "root", "Vishwa@21");

                // 3. Secure Delete: Only permanently delete if it belongs to THIS user AND is still Pending
                String sql = "DELETE FROM orders WHERE order_id = ? AND username = ? AND order_status = 'Pending'";
                PreparedStatement ps = con.prepareStatement(sql);
                ps.setInt(1, orderId);
                ps.setString(2, username);

                int rowsAffected = ps.executeUpdate();

                ps.close();
                con.close();

                // 4. Redirect back to the cart/history page
                if (rowsAffected > 0) {
                    // Success! Triggers the green alert we added to cart.jsp
                    response.sendRedirect("cart.jsp?cancelled=true");
                } else {
                    // Failed (Order might not exist, doesn't belong to them, or is already shipped)
                    response.sendRedirect("cart.jsp");
                }

            } catch (Exception e) {
                e.printStackTrace();
                response.getWriter().println("<h3 style='color:red;'>Database Error: " + e.getMessage() + "</h3>");
            }
        } else {
            response.sendRedirect("cart.jsp");
        }
    }
}