package optical_shopr;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.Date;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/UserDashboardServlet")
public class UserDashboardServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) 
        {
            response.sendRedirect("index.html");
            return;
        }

        String username = (String) session.getAttribute("username");
        
        // FIX: Remove special characters like '@' or '.' to make it safe for cookie names
        String safeUsername = username.replaceAll("[^a-zA-Z0-9]", "");
        
        int visitCount = 1;
        String lastVisit = "This is your first visit!";

        // 1. Read existing cookies
        Cookie[] cookies = request.getCookies();
        if (cookies != null) {
            for (Cookie c : cookies) {
                if (c.getName().equals("visits_" + safeUsername)) {
                    visitCount = Integer.parseInt(c.getValue()) + 1;
                }
                if (c.getName().equals("lastVisit_" + safeUsername)) {
                    // Replace the URL-encoded space with an actual space for readability
                    lastVisit = c.getValue().replace("%20", " ");
                }
            }
        }

        // 2. Create new cookies to update the user's browser
        String currentTime = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date());
        Cookie visitCookie = new Cookie("visits_" + safeUsername, String.valueOf(visitCount));
        Cookie timeCookie = new Cookie("lastVisit_" + safeUsername, currentTime.replace(" ", "%20")); // URL encode space
        
        // Set cookies to expire in 30 days
        visitCookie.setMaxAge(60 * 60 * 24 * 30);
        timeCookie.setMaxAge(60 * 60 * 24 * 30);
        
        response.addCookie(visitCookie);
        response.addCookie(timeCookie);

        // 3. Pass the data to the JSP
        request.setAttribute("visitCount", visitCount);
        request.setAttribute("lastVisit", lastVisit);
        
        request.getRequestDispatcher("userHome.jsp").forward(request, response);
    }
}