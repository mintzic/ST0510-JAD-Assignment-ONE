package servlets;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import services.Database;
import services.PasswordHasher;
import java.io.IOException;
import java.sql.*;
import java.util.*;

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

			// Your existing authentication code remains the same...
			String sql = """
					SELECT r.*, u.* FROM roles r
					JOIN user_roles_permissions urp ON r.role_id = urp.role_id
					JOIN users u ON urp.user_id = u.user_id
					WHERE u.username = ? AND role_name = ?
					""";
			Map<String, Object> user = Database.queryOne(sql, username, "Admin");
			// Get the user's status
			Integer statusId = getStatus("active");

			if (user != null && PasswordHasher.verifyPassword(password, (String) user.get("password"))) {
				// Create database session
				String sessionName = UUID.randomUUID().toString();
				sql = "INSERT INTO sessions (user_id, session_name, status_id) VALUES (?, ?, ?)";

				int sessionId = Database.insert(sql, user.get("user_id"), sessionName, statusId);

				if (sessionId > 0) {
					// Create HTTP session
					HttpSession session = request.getSession(true);
					session.setAttribute("adminUser", user.get("username"));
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
				// Invalidate database session
				String sql = "UPDATE sessions SET status_id = 2 WHERE session_name = ?";
				Database.update(sql, sessionName);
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

	private Integer getStatus(String statusName) {

		String procName = "get_status";

		Map<Integer, Integer> outParams = new HashMap<>();
		outParams.put(2, Types.INTEGER);

		Map<Integer, Object> results = Database.executeStoredProcedureWithOutput(procName, outParams, statusName);

		Object result = results.get(2);
		if (result instanceof Number) {
			return ((Number) result).intValue();
		}

		return null;
	}
}