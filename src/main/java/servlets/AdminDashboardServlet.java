package servlets;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import services.Database;
import java.io.IOException;
import java.util.*;

@WebServlet("/admin-dashboard/*")
public class AdminDashboardServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	public AdminDashboardServlet() {
		super();
	}

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		String pathInfo = request.getPathInfo();
		try {
			switch (pathInfo) {
			case "/home" -> handleDashboard(request, response);
			case "/sessions" -> handleSessions(request, response);
			case "/members" -> handleMembers(request, response);
			default -> sendError(response, "Page not found");
			}
		} catch (Exception e) {
			e.printStackTrace();
			sendError(response, "Server error: " + e.getMessage());
		}
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		String pathInfo = request.getPathInfo();
		String action = request.getParameter("action");

		try {
			if ("/sessions".equals(pathInfo)) {
				switch (action) {
				case "terminate" -> handleTerminateSession(request, response);
				case "cleanup" -> handleCleanupSessions(request, response);
				default -> sendJsonError(response, "Invalid action");
				}
			} else {
				sendJsonError(response, "Invalid endpoint");
			}
		} catch (Exception e) {
			e.printStackTrace();
			sendJsonError(response, "Operation failed: " + e.getMessage());
		}
	}

	private void handleDashboard(HttpServletRequest request, HttpServletResponse response) throws Exception {
		// Get dashboard stats
		Map<String, Object> stats = Database.queryOne("""
				    SELECT
				        COUNT(*) as total_users,
				        (SELECT COUNT(*) FROM sessions WHERE status_id = 1) as active_sessions,
				        (SELECT COUNT(DISTINCT user_id) FROM sessions) as unique_users
				    FROM users
				""");

		// Set attributes for JSP
		request.setAttribute("stats", stats);
		request.setAttribute("activePage", "dashboard");

		// Forward to dashboard content JSP
		request.getRequestDispatcher("/admin/content/dashboard.jsp").forward(request, response);
	}

	private void handleSessions(HttpServletRequest request, HttpServletResponse response) throws Exception {
		// Get pagination parameters
		int page = getIntParameter(request, "page", 1);
		String search = request.getParameter("search");
		int pageSize = 10;

		// Get sessions with pagination
		String sql = """
				    SELECT s.*, u.username, u.email, st.name as status_name
				    FROM sessions s
				    JOIN users u ON s.user_id = u.user_id
				    JOIN status st ON s.status_id = st.status_id
				    WHERE u.email LIKE ? OR u.username LIKE ?
				    ORDER BY s.created_at DESC
				    LIMIT ? OFFSET ?
				""";

		List<Map<String, Object>> sessions = Database.query(sql, "%" + (search != null ? search : "") + "%",
				"%" + (search != null ? search : "") + "%", pageSize, (page - 1) * pageSize);

		// Get total count for pagination
		Map<String, Object> countResult = Database.queryOne("""
				    SELECT COUNT(*) as total
				    FROM sessions s
				    JOIN users u ON s.user_id = u.user_id
				    WHERE u.email LIKE ? OR u.username LIKE ?
				""", "%" + (search != null ? search : "") + "%", "%" + (search != null ? search : "") + "%");

		int totalRecords = ((Number) countResult.get("total")).intValue();
		int totalPages = (int) Math.ceil(totalRecords * 1.0 / pageSize);

		// Get session stats
		Map<String, Object> stats = Database.queryOne("""
				    SELECT
				        COUNT(*) as total_sessions,
				        SUM(CASE WHEN status_id = 1 THEN 1 ELSE 0 END) as active_sessions,
				        COUNT(DISTINCT user_id) as unique_users
				    FROM sessions
				""");

		// Set attributes for JSP
		request.setAttribute("sessions", sessions);
		request.setAttribute("stats", stats);
		request.setAttribute("currentPage", page);
		request.setAttribute("totalPages", totalPages);
		request.setAttribute("totalRecords", totalRecords);
		request.setAttribute("searchTerm", search);
		request.setAttribute("activePage", "sessions");

		// Forward to sessions content JSP
		request.getRequestDispatcher("/admin/content/sessions.jsp").forward(request, response);
	}

	private void handleMembers(HttpServletRequest request, HttpServletResponse response) throws Exception {
		// Set active page
		request.setAttribute("activePage", "members");

		// Forward to members content JSP
		request.getRequestDispatcher("/admin/content/members.jsp").forward(request, response);
	}

	private void handleTerminateSession(HttpServletRequest request, HttpServletResponse response) throws Exception {
		String sessionId = request.getParameter("sessionId");
		boolean success = false;
		String message = "Failed to terminate session";

		if (sessionId != null && !sessionId.trim().isEmpty()) {
			success = Database.update("UPDATE sessions SET status_id = 2 WHERE session_id = ?",
					Integer.parseInt(sessionId));
			if (success) {
				message = "Session terminated successfully";
			}
		}

		sendJsonResponse(response, success, message);
	}

	private void handleCleanupSessions(HttpServletRequest request, HttpServletResponse response) throws Exception {
		int hours = Integer.parseInt(request.getParameter("hours"));
		boolean success = Database.update("""
				    UPDATE sessions SET status_id = 2
				    WHERE created_at < DATE_SUB(NOW(), INTERVAL ? HOUR)
				    AND status_id = 1
				""", hours);

		sendJsonResponse(response, success,
				success ? "Sessions cleaned up successfully" : "Failed to clean up sessions");
	}

	private int getIntParameter(HttpServletRequest request, String param, int defaultValue) {
		try {
			String value = request.getParameter(param);
			return value != null ? Integer.parseInt(value) : defaultValue;
		} catch (NumberFormatException e) {
			return defaultValue;
		}
	}

	private void sendError(HttpServletResponse response, String message) throws IOException {
		response.setContentType("text/html");
		response.getWriter().write("<div class='text-red-600'>" + message + "</div>");
	}

	private void sendJsonError(HttpServletResponse response, String message) throws IOException {
		response.setContentType("application/json");
		response.getWriter().write(String.format("{\"success\":false,\"message\":\"%s\"}", escapeJsonString(message)));
	}

	private void sendJsonResponse(HttpServletResponse response, boolean success, String message) throws IOException {
		response.setContentType("application/json");
		response.getWriter()
				.write(String.format("{\"success\":%s,\"message\":\"%s\"}", success, escapeJsonString(message)));
	}

	private String escapeJsonString(String input) {
		if (input == null) {
			return "";
		}

		StringBuilder escaped = new StringBuilder();
		for (char ch : input.toCharArray()) {
			switch (ch) {
			case '"' -> escaped.append("\\\"");
			case '\\' -> escaped.append("\\\\");
			case '\b' -> escaped.append("\\b");
			case '\f' -> escaped.append("\\f");
			case '\n' -> escaped.append("\\n");
			case '\r' -> escaped.append("\\r");
			case '\t' -> escaped.append("\\t");
			default -> {
				if (ch < ' ') {
					escaped.append(String.format("\\u%04x", (int) ch));
				} else {
					escaped.append(ch);
				}
			}
			}
		}
		return escaped.toString();
	}
}