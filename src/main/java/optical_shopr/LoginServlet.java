
package optical_shopr;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String uname = request.getParameter("username");
        String pass = request.getParameter("password");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/optical_shop", "root", "Vishwa@21");
           
            PreparedStatement ps = con.prepareStatement("SELECT role FROM users WHERE username=? AND password=?");
            ps.setString(1, uname);
            ps.setString(2, pass);
            
            ResultSet rs = ps.executeQuery();
          
            if (rs.next()) {
                String role = rs.getString("role");
                HttpSession session = request.getSession();
                session.setAttribute("username", uname);
                session.setAttribute("role", role);
                
                // --- NEW: Update the User Analytics for the Admin Dashboard ---
                String sessionId = session.getId(); // Gets the unique JSESSIONID
                PreparedStatement updatePs = con.prepareStatement(
                    "UPDATE users SET login_count = login_count + 1, last_login = NOW(), current_session_id = ? WHERE username = ?"
                );
                updatePs.setString(1, sessionId);
                updatePs.setString(2, uname);
                updatePs.executeUpdate();

                if ("admin".equals(role)) {
                    response.sendRedirect("adminHome.jsp");
                } else {
                    response.sendRedirect("UserDashboardServlet");
                }
            }else {
                // Invalid login
                response.getWriter().println("<script>alert('Invalid Username or Password!'); window.location='index.html';</script>");
            }
            con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}