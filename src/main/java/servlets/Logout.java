package servlets;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/Logout")
public class Logout extends HttpServlet {
    private static final long serialVersionUID = 1L;
       
    public Logout() {
        super();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            // Get the session
            HttpSession session = request.getSession(false);
            
            if (session != null) {
                // Invalidate the session
                session.invalidate();
            }
            
            // Redirect to login page
            response.sendRedirect(request.getContextPath() + "/public/login.jsp");
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + 
                "/public/login.jsp?error=" + java.net.URLEncoder.encode("Error during logout", "UTF-8"));
        }
    }
}