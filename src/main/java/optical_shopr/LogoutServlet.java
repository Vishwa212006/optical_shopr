package optical_shopr;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

// THIS LINE IS CRUCIAL FOR AVOIDING 404 ERRORS
@WebServlet("/LogoutServlet") 
public class LogoutServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate(); // Destroys the session
        }
        response.sendRedirect("index.html"); // Sends them back to login
    }
}