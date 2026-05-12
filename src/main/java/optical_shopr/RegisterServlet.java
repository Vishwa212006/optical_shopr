package optical_shopr;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String uname = request.getParameter("username");
        String pass = request.getParameter("password");

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/optical_shop", "root", "Vishwa@21");
            
            PreparedStatement ps = con.prepareStatement("INSERT INTO users (username, password, role, full_name, email, phone, address) VALUES (?, ?, 'user', ?, ?, ?, ?)");
            ps.setString(1, uname);
            ps.setString(2, pass);
            ps.setString(3, fullName);
            ps.setString(4, email);
            ps.setString(5, phone);
            ps.setString(6, address);
            
            int i = ps.executeUpdate();
            if (i > 0) {
                response.getWriter().println("<script>alert('Registration Successful! Please login.'); window.location='index.html';</script>");
            } else {
                response.getWriter().println("<script>alert('Registration Failed. Try a different username.'); window.location='index.html';</script>");
            }
            con.close();
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("<script>alert('Database Error!'); window.location='index.html';</script>");
        }
    }
}