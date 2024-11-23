package servlets;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import models.SessionModel;

@WebServlet("/TerminateSession")
public class TerminateSession extends HttpServlet {
	private static final long serialVersionUID = 1L;

	public TerminateSession() {
		super();
	}

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String action = request.getParameter("action");
		try {
			if ("terminate".equals(action)) {
				String sessionId = request.getParameter("sessionId");
				if (sessionId != null && !sessionId.isEmpty()) {
					boolean success = SessionModel.invalidate(sessionId);

					if (success) {
						response.sendRedirect(request.getContextPath()
								+ "/admin/dashboard.jsp?page=sessions&message=Session terminated successfully");
					} else {
						response.sendRedirect(request.getContextPath()
								+ "/admin/dashboard.jsp?page=sessions&error=Failed to terminate session");
					}
				}
			} else if ("clearExpired".equals(action)) {
				int clearedCount = SessionModel.clearExpired();

				response.sendRedirect(request.getContextPath() + "/admin/dashboard.jsp?page=sessions&message="
						+ clearedCount + " expired session(s) cleared");
			}
		} catch (Exception e) {
			e.printStackTrace();
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=sessions&error=" + e.getMessage());
		}
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		doGet(request, response);
	}
}