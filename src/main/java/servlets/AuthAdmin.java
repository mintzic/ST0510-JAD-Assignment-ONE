package servlets;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import models.SessionModel;
import models.StatusModel;
import models.UserModel;

@WebServlet("/auth-admin")
public class AuthAdmin extends HttpServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		String action = request.getParameter("action");

		if ("logout".equals(action)) {
			handleLogout(request, response);
		} else if ("ping".equals(action)) {
			handlePing(request, response);
		} else {
			response.sendRedirect(request.getContextPath() + "/admin/login.jsp");
		}
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		try {
			String username = request.getParameter("username");
			String password = request.getParameter("password");
			boolean rememberMe = "on".equals(request.getParameter("remember_me"));

			// Validate input
			if (username == null || username.trim().isEmpty() || password == null || password.trim().isEmpty()) {
				sendError(request, response, "Please enter both username and password");
				return;
			}

			UserModel user = UserModel.consoleLogin(username, password);
			// Get the user's status
			Integer statusId = StatusModel.create("Active").getStatusId();

			if (user != null && statusId != null) {
				// Create database session
				String sessionName = SessionModel.create(user.getUserId(), statusId).getSessionName();

				if (sessionName != null) {
					// Create HTTP session
					HttpSession session = request.getSession(true);
					session.setAttribute("adminUser", user.getUsername());
					session.setAttribute("adminAuthenticated", true);
					session.setAttribute("sessionName", sessionName);
					session.setMaxInactiveInterval(30 * 60); // 30 minutes

					// Handle remember-me
					if (rememberMe) {
						Cookie rememberMeCookie = new Cookie("adminRememberMe", sessionName);
						rememberMeCookie.setMaxAge(30 * 24 * 60 * 60); // 30 days
						rememberMeCookie.setPath("/");
						rememberMeCookie.setHttpOnly(true);
						response.addCookie(rememberMeCookie);
					}

					response.sendRedirect(request.getContextPath() + "/admin/dashboard.jsp");
					return;
				}
			}

			sendError(request, response, "Invalid username or password");

		} catch (Exception e) {
			e.printStackTrace();
			sendError(request, response, "An error occurred during login");
		}

	}

	private void handleLogout(HttpServletRequest request, HttpServletResponse response) throws IOException {
		HttpSession session = request.getSession(false);
		if (session != null) {
			String sessionName = (String) session.getAttribute("sessionName");
			if (sessionName != null) {
				SessionModel.invalidate(sessionName);
			}
			session.invalidate();
		}

		// Clear remember-me cookie
		Cookie rememberMeCookie = new Cookie("adminRememberMe", "");
		rememberMeCookie.setMaxAge(0);
		rememberMeCookie.setPath("/");
		response.addCookie(rememberMeCookie);

		response.sendRedirect(request.getContextPath() + "/admin/login.jsp");
	}

	private void handlePing(HttpServletRequest request, HttpServletResponse response) throws IOException {
		response.setContentType("application/json");
		HttpSession session = request.getSession(false);

		if (session != null && session.getAttribute("adminAuthenticated") != null
				&& (boolean) session.getAttribute("adminAuthenticated")) {
			response.getWriter().write("{\"status\":\"ok\"}");
		} else {
			response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
			response.getWriter().write("{\"status\":\"unauthorized\"}");
		}
	}

	private void sendError(HttpServletRequest request, HttpServletResponse response, String message)
			throws ServletException, IOException {
		request.setAttribute("error", message);
		request.getRequestDispatcher("/admin/login.jsp").forward(request, response);
	}
}