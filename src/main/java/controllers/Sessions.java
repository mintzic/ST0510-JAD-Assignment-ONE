package controllers;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import models.SessionModel;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;
import java.io.PrintWriter;

/**
 * Servlet implementation class Sessions
 */
@WebServlet("/admin-sessions")
public class Sessions extends HttpServlet {
	private static final long serialVersionUID = 1L;

	/**
	 * @see HttpServlet#HttpServlet()
	 */
	public Sessions() {
		super();
		// TODO Auto-generated constructor stub
	}

	/**
	 * @see HttpServlet#doGet(HttpServletRequest request, HttpServletResponse
	 *      response)
	 */
	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		// TODO Auto-generated method stub
		try {
			// Get pagination parameters
			int page = 1;
			String searchTerm = "";

			if (request.getParameter("page") != null) {
				page = Integer.parseInt(request.getParameter("page"));
			}
			if (request.getParameter("search") != null) {
				searchTerm = request.getParameter("search");
			}

			// Get sessions with pagination
			Map<String, Object> result = SessionModel.getPaginatedSessions(page, searchTerm);
			if (result == null) {
				result = new HashMap<>();
				result.put("sessions", new ArrayList<>());
				result.put("currentPage", 1);
				result.put("totalPages", 1);
				result.put("totalRecords", 0);
			}

			// Get session statistics
			Map<String, Object> stats = SessionModel.getSessionStats();
			if (stats == null) {
				stats = new HashMap<>();
				stats.put("total_sessions", 0);
				stats.put("active_sessions", 0);
				stats.put("unique_users", 0);
			}

			// Set attributes for JSP
			request.setAttribute("sessions", result.get("sessions"));
			request.setAttribute("currentPage", result.get("currentPage"));
			request.setAttribute("totalPages", result.get("totalPages"));
			request.setAttribute("totalRecords", result.get("totalRecords"));
			request.setAttribute("searchTerm", searchTerm);
			request.setAttribute("sessionStats", stats);

			// Handle AJAX requests
			if ("XMLHttpRequest".equals(request.getHeader("X-Requested-With"))) {
				sendJsonResponse(response, buildJsonResponse(true, result, null));
				return;
			}

			// Forward to JSP page
			request.getRequestDispatcher("/admin/sessions.jsp").forward(request, response);

		} catch (Exception e) {
			e.printStackTrace();
			if ("XMLHttpRequest".equals(request.getHeader("X-Requested-With"))) {
				sendJsonResponse(response, buildJsonResponse(false, null, "Failed to load sessions"));
			} else {
				response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
			}
		}
	}

	/**
	 * @see HttpServlet#doPost(HttpServletRequest request, HttpServletResponse
	 *      response)
	 */
	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		// TODO Auto-generated method stub
		String action = request.getParameter("action");
		boolean success = false;
		String message = "";

		try {
			switch (action) {
			case "terminate":
				success = handleTerminateSession(request);
				message = success ? "Session terminated successfully" : "Failed to terminate session";
				break;

			case "cleanup":
				success = handleCleanupSessions(request);
				message = success ? "Old sessions cleaned up successfully" : "Failed to clean up sessions";
				break;

			default:
				message = "Invalid action";
			}
		} catch (NumberFormatException e) {
			message = "Invalid numeric parameter";
			e.printStackTrace();
		} catch (Exception e) {
			message = "Operation failed: " + e.getMessage();
			e.printStackTrace();
		}

		sendJsonResponse(response, buildJsonResponse(success, null, message));
	}

	private boolean handleTerminateSession(HttpServletRequest request) {
		String sessionId = request.getParameter("sessionId");
		if (sessionId != null && !sessionId.trim().isEmpty()) {
			SessionModel session = new SessionModel();
			session.setSessionId(Integer.parseInt(sessionId));
			return session.invalidateSession();
		}
		return false;
	}

	private boolean handleCleanupSessions(HttpServletRequest request) {
		String hoursStr = request.getParameter("hours");
		int hours = hoursStr != null ? Integer.parseInt(hoursStr) : 24;
		return SessionModel.cleanupInactiveSessions(hours);
	}

	private void sendJsonResponse(HttpServletResponse response, String jsonString) throws IOException {
		response.setContentType("application/json");
		response.setCharacterEncoding("UTF-8");
		PrintWriter out = response.getWriter();
		out.print(jsonString);
		out.flush();
	}

	private String buildJsonResponse(boolean success, Map<String, Object> data, String message) {
		StringBuilder json = new StringBuilder();
		json.append("{");

		// Add success status
		json.append("\"success\":").append(success);

		// Add message if present
		if (message != null && !message.isEmpty()) {
			json.append(",\"message\":\"").append(escapeJsonString(message)).append("\"");
		}

		// Add data if present
		if (data != null && !data.isEmpty()) {
			json.append(",\"data\":{");
			boolean first = true;
			for (Map.Entry<String, Object> entry : data.entrySet()) {
				if (!first) {
					json.append(",");
				}
				json.append("\"").append(entry.getKey()).append("\":");

				Object value = entry.getValue();
				if (value instanceof String) {
					json.append("\"").append(escapeJsonString(value.toString())).append("\"");
				} else if (value instanceof Number) {
					json.append(value);
				} else if (value instanceof Boolean) {
					json.append(value);
				} else if (value == null) {
					json.append("null");
				} else {
					json.append("\"").append(escapeJsonString(value.toString())).append("\"");
				}
				first = false;
			}
			json.append("}");
		}

		json.append("}");
		return json.toString();
	}

	private String escapeJsonString(String input) {
		if (input == null) {
			return "";
		}

		StringBuilder escaped = new StringBuilder();
		for (char ch : input.toCharArray()) {
			switch (ch) {
			case '"':
				escaped.append("\\\"");
				break;
			case '\\':
				escaped.append("\\\\");
				break;
			case '\b':
				escaped.append("\\b");
				break;
			case '\f':
				escaped.append("\\f");
				break;
			case '\n':
				escaped.append("\\n");
				break;
			case '\r':
				escaped.append("\\r");
				break;
			case '\t':
				escaped.append("\\t");
				break;
			default:
				// Handle unicode characters
				if (ch < ' ') {
					String hex = String.format("\\u%04x", (int) ch);
					escaped.append(hex);
				} else {
					escaped.append(ch);
				}
			}
		}
		return escaped.toString();
	}
}
