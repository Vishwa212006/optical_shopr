package optical_shopr;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/AdminLoginServlet")
public class AdminLoginServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String uname = request.getParameter("username");
        String pass = request.getParameter("password");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            // NOTE: Replace "your_db_password" with your actual MySQL password
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/optical_shop", "root", "Vishwa@21");
            
            // Verify admin credentials
            PreparedStatement ps = con.prepareStatement("SELECT role FROM users WHERE username=? AND password=? AND role='admin'");
            ps.setString(1, uname);
            ps.setString(2, pass);
            
            ResultSet rs = ps.executeQuery();
            
            if (rs.next()) {
                // Successful Admin Login
                HttpSession session = request.getSession();
                session.setAttribute("username", uname);
                session.setAttribute("role", "admin");
                
                // --- UPDATE ADMIN'S OWN TRACKING STATS ---
                String sessionId = session.getId(); 
                PreparedStatement updatePs = con.prepareStatement(
                    "UPDATE users SET login_count = login_count + 1, last_login = NOW(), current_session_id = ? WHERE username = ?"
                );
                updatePs.setString(1, sessionId);
                updatePs.setString(2, uname);
                updatePs.executeUpdate();
                // -----------------------------------------
                
                response.sendRedirect("adminHome.jsp");
            } else {
                // Invalid Admin Login
                response.setContentType("text/html");
                response.getWriter().println("<script>alert('Access Denied. Invalid Admin Credentials.'); window.location='index.html';</script>");
            }
            con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}