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

@WebServlet("/UpdateOrderStatusServlet")
public class UpdateOrderStatusServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        // Security Check: Ensure only an Admin can update order statuses
        HttpSession session = request.getSession(false);
        if (session == null || !"admin".equals(session.getAttribute("role"))) {
            response.sendRedirect("index.html");
            return;
        }

        String orderIdStr = request.getParameter("orderId");
        String newStatus = request.getParameter("newStatus");

        if (orderIdStr != null && newStatus != null) {
            try {
                int orderId = Integer.parseInt(orderIdStr);

                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/optical_shop", "root", "Vishwa@21");

                // Update the status in the database
                String sql = "UPDATE orders SET order_status = ? WHERE order_id = ?";
                PreparedStatement ps = con.prepareStatement(sql);
                ps.setString(1, newStatus);
                ps.setInt(2, orderId);

                int rowsAffected = ps.executeUpdate();

                ps.close();
                con.close();

                // Redirect back to admin dashboard with success flag
                if (rowsAffected > 0) {
                    response.sendRedirect("adminHome.jsp?statusUpdated=true#orders");
                } else {
                    response.sendRedirect("adminHome.jsp#orders");
                }

            } catch (Exception e) {
                e.printStackTrace();
                response.getWriter().println("Database Error: " + e.getMessage());
            }
        } else {
            response.sendRedirect("adminHome.jsp#orders");
        }
    }
}
