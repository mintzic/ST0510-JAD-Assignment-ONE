package controllers;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import models.UserModel;
import models.SessionModel;
import java.io.IOException;

@WebServlet("/auth-admin")
public class AuthAdmin extends HttpServlet {
	private static final long serialVersionUID = 1L;

	public AuthAdmin() {
		super();
	}

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String action = request.getParameter("action");

		if ("logout".equals(action)) {
			handleLogout(request, response);
			return;
		}

		// Check if user is authenticated
		if (isAuthenticated(request, response)) {
			// Get the requested page
			String page = request.getParameter("page");
			if (page == null || page.isEmpty()) {
				page = "dashboard";
			}

			// Forward to the requested admin page
			request.getRequestDispatcher("/admin/" + page + ".jsp").forward(request, response);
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
				request.setAttribute("error", "Please enter both username and password");
				request.getRequestDispatcher("/admin/login.jsp").forward(request, response);
				return;
			}

			// Authenticate user
			UserModel user = UserModel.authenticateAdmin(username, password);

			if (user != null) {
				System.out.println(user.getUsername() + " " + user.getPassword());
				// Create database session
				SessionModel dbSession = new SessionModel(user.getUserId(), null, "active");
				if (dbSession.createSession()) {
					// Create HTTP session
					HttpSession session = request.getSession(true);
					session.setAttribute("adminUser", user.getUsername());
					session.setAttribute("adminAuthenticated", true);
					session.setAttribute("sessionName", dbSession.getSessionName());
					session.setMaxInactiveInterval(30 * 60); // 30 minutes

					// Handle remember-me
					if (rememberMe) {
						Cookie rememberMeCookie = new Cookie("adminRememberMe", dbSession.getSessionName());
						rememberMeCookie.setMaxAge(30 * 24 * 60 * 60); // 30 days
						rememberMeCookie.setPath("/");
						rememberMeCookie.setHttpOnly(true);
						response.addCookie(rememberMeCookie);
					}

					response.sendRedirect(request.getContextPath() + "/admin/dashboard.jsp");
					return;
				}
			}

			request.setAttribute("error", "Invalid username or password");
			request.getRequestDispatcher("/admin/login.jsp").forward(request, response);

		} catch (Exception e) {
			e.printStackTrace();
			request.setAttribute("error", "An error occurred during login");
			request.getRequestDispatcher("/admin/login.jsp").forward(request, response);
		}
	}

	private boolean isAuthenticated(HttpServletRequest request, HttpServletResponse response) {
		// First check session
		HttpSession session = request.getSession(false);
		if (session != null && session.getAttribute("adminAuthenticated") != null
				&& (boolean) session.getAttribute("adminAuthenticated")) {
	
			// Verify session in database
			String sessionName = (String) session.getAttribute("sessionName");
			if (sessionName != null) {
				SessionModel dbSession = SessionModel.getBySessionName(sessionName);
				if (dbSession != null && dbSession.isActive()) {
					return true;
				}
			}
			// Invalid session, clear it
			session.invalidate();
		}
	
		// If session is not valid, check for remember-me cookie
		Cookie[] cookies = request.getCookies();
		if (cookies != null) {
			for (Cookie cookie : cookies) {
				if (cookie.getName().equals("adminRememberMe")) {
					SessionModel dbSession = SessionModel.getBySessionName(cookie.getValue());
					if (dbSession != null && dbSession.isActive()) {
						// Valid remember-me cookie found, create new session
						session = request.getSession(true);
						session.setAttribute("adminUser", dbSession.getUsername());
						session.setAttribute("adminAuthenticated", true);
						session.setAttribute("sessionName", dbSession.getSessionName());
						return true;
					} else {
						// Invalid remember-me cookie, clear it
						cookie.setMaxAge(0);
						cookie.setPath("/");
						response.addCookie(cookie);
					}
				}
			}
		}
	
		return false;
	}

	private void handleLogout(HttpServletRequest request, HttpServletResponse response) throws IOException {
		HttpSession session = request.getSession(false);
		if (session != null) {
			String sessionName = (String) session.getAttribute("sessionName");
			if (sessionName != null) {
				SessionModel dbSession = SessionModel.getBySessionName(sessionName);
				if (dbSession != null) {
					dbSession.invalidateSession();
				}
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
}