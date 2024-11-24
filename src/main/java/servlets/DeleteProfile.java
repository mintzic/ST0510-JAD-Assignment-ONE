package servlets;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import services.Database;

@WebServlet("/deleteProfile")
public class DeleteProfile extends HttpServlet {
    private static final long serialVersionUID = 1L;
       
    public DeleteProfile() {
        super();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // Redirect to profile page if accessed directly via GET
        response.sendRedirect(request.getContextPath() + "/member/profile.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            // Get userId from session for security
            HttpSession session = request.getSession(false);
            if (session == null || session.getAttribute("userId") == null) {
                response.sendRedirect(request.getContextPath() + "/public/login.jsp");
                return;
            }
            int userId = (Integer) session.getAttribute("userId");

            // Delete user - cascade will handle related records
            boolean success = Database.delete("DELETE FROM users WHERE user_id = ?", userId);
            
            if (success) {
                // Invalidate session after successful deletion
                session.invalidate();
                response.sendRedirect(request.getContextPath() + "/public/login.jsp");
            } else {
                response.sendRedirect(request.getContextPath() + "/member/profile.jsp");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/member/profile.jsp?error=" + 
                java.net.URLEncoder.encode(e.getMessage(), "UTF-8"));
        }
    }
}