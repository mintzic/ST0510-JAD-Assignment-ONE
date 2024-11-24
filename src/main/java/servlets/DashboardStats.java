package servlets;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import services.Database;
import java.util.*;

/**
 * Servlet implementation class DashboardStats
 */
@WebServlet("/DashboardStats")
public class DashboardStats extends HttpServlet {
	private static final long serialVersionUID = 1L;

	/**
	 * @see HttpServlet#HttpServlet()
	 */
	public DashboardStats() {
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
		String type = request.getParameter("type");
		// Set content type and character encoding
		response.setContentType("application/json");
		response.setCharacterEncoding("UTF-8");
		// Prevent caching
		response.setHeader("Cache-Control", "no-cache");
		response.setHeader("Pragma", "no-cache");
		response.setDateHeader("Expires", 0);

		try {
			String jsonResponse = "";

			switch (type) {
			case "bookings":
				// Get monthly booking stats
				List<Map<String, Object>> bookingStats = Database
						.query("SELECT " + "DATE_FORMAT(b.created_at, '%Y-%u') as week, "
								+ "MIN(DATE_FORMAT(b.created_at, '%d/%m')) as week_start, "
								+ "COUNT(*) as total_bookings, " + "COALESCE(SUM(bd.hour * s.rate), 0) as revenue, "
								+ "(SELECT COUNT(*) FROM service WHERE status_id = 1) as active_services "
								+ "FROM booking b " + "LEFT JOIN booking_detail bd ON b.booking_id = bd.booking_id "
								+ "LEFT JOIN service s ON bd.service_id = s.service_id "
								+ "WHERE b.created_at >= DATE_SUB(CURRENT_DATE, INTERVAL 6 WEEK) "
								+ "GROUP BY DATE_FORMAT(b.created_at, '%Y-%u') " + "ORDER BY week ASC");
				jsonResponse = convertToJson(bookingStats);
				break;
			case "categories":
				// Get category distribution
				List<Map<String, Object>> categoryStats = Database
						.query("SELECT c.name, COUNT(b.booking_id) as booking_count " + "FROM category c "
								+ "LEFT JOIN booking b ON c.category_id = b.category_id " + "GROUP BY c.name "
								+ "ORDER BY booking_count DESC");
				jsonResponse = convertToJson(categoryStats);
				break;
			}

			response.getWriter().write(jsonResponse);

		} catch (Exception e) {
			String errorJson = "{\"error\": \"" + e.getMessage().replace("\"", "'") + "\"}";
			response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
			response.getWriter().write(errorJson);
		}
	}

	private String convertToJson(List<Map<String, Object>> data) {
		StringBuilder json = new StringBuilder("[");
		for (int i = 0; i < data.size(); i++) {
			if (i > 0) {
				json.append(",");
			}
			json.append("{");

			Map<String, Object> row = data.get(i);
			int j = 0;
			for (Map.Entry<String, Object> entry : row.entrySet()) {
				if (j > 0) {
					json.append(",");
				}
				json.append("\"").append(entry.getKey()).append("\":");

				Object value = entry.getValue();
				if (value == null) {
					json.append("null");
				} else if (value instanceof String) {
					json.append("\"").append(value.toString().replace("\"", "\\\"")).append("\"");
				} else if (value instanceof Date) {
					json.append("\"").append(value.toString()).append("\"");
				} else {
					json.append(value.toString());
				}
				j++;
			}
			json.append("}");
		}
		json.append("]");
		System.out.println(json.toString());
		return json.toString();
	}
}
