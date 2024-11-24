package servlets;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import models.SessionModel;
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
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        try {
            if ("delete".equals(action)) {
                String userId = request.getParameter("userId");
                if (userId != null && !userId.isEmpty()) {
                    boolean success = Database.delete("DELETE FROM profile WHERE user_id = ?",
                            Integer.parseInt(userId));

                    if (success) {
                        response.sendRedirect(request.getContextPath()
                                + "/public/login.jsp");
                    } else {
                        response.sendRedirect(request.getContextPath()
                                + "/member/profile.jsp");
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(
                    request.getContextPath() + "message=" + e.getMessage());
        }
    }
}