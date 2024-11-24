package servlets;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import models.BookingModel;

@WebServlet("/bookings")
public class BookingManagement extends HttpServlet {
	private static final long serialVersionUID = 1L;

	public BookingManagement() {
		super();
	}

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String action = request.getParameter("action");

		try {
			if ("export".equals(action)) {
				handleExport(request, response);
			} else if ("view".equals(action)) {
				getBookingDetails(request, response);
			} else {
				// Invalid action
				response.sendRedirect(
						request.getContextPath() + "/admin/dashboard.jsp?page=bookings&error=Invalid action");
			}
		} catch (Exception e) {
			e.printStackTrace();
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=bookings&error=" + e.getMessage());
		}
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String action = request.getParameter("action");

		try {
			switch (action) {
			case "cancel":
				cancelBooking(request, response);
				break;
			case "reschedule":
				rescheduleBooking(request, response);
				break;
			default:
				response.sendRedirect(
						request.getContextPath() + "/admin/dashboard.jsp?page=bookings&error=Invalid action");
			}
		} catch (Exception e) {
			e.printStackTrace();
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=bookings&error=" + e.getMessage());
		}
	}

	private void getBookingDetails(HttpServletRequest request, HttpServletResponse response)
			throws SQLException, ServletException, IOException {
		String bookingId = request.getParameter("id");

		if (bookingId == null || bookingId.isEmpty()) {
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=bookings&error=Booking ID is required");
			return;
		}

		// Get booking details including all related information
		List<Map<String, Object>> bookingDetails = BookingModel.getBookingDetails(Integer.parseInt(bookingId));

		if (bookingDetails != null && !bookingDetails.isEmpty()) {
			request.setAttribute("booking", bookingDetails);
			request.getRequestDispatcher("/admin/dashboard.jsp?page=bookingDetail").forward(request, response);
		} else {
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=bookings&error=Booking not found");
		}
	}

	private void cancelBooking(HttpServletRequest request, HttpServletResponse response)
			throws SQLException, IOException {
		String bookingId = request.getParameter("bookingId");

		if (bookingId == null || bookingId.isEmpty()) {
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=bookings&error=Booking ID is required");
			return;
		}

		// Get user ID from session
		HttpSession session = request.getSession();
		String username = (String) session.getAttribute("adminUser");
		if (username == null) {
			response.sendRedirect(request.getContextPath() + "/admin/login.jsp");
			return;
		}

		boolean cancelled = BookingModel.cancelBooking(Integer.parseInt(bookingId), 0); // Replace 0 with actual user ID

		if (cancelled) {
			response.sendRedirect(request.getContextPath()
					+ "/admin/dashboard.jsp?page=bookings&message=Booking cancelled successfully");
		} else {
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=bookings&error=Failed to cancel booking");
		}
	}

	private void rescheduleBooking(HttpServletRequest request, HttpServletResponse response)
			throws SQLException, IOException {
		String bookingId = request.getParameter("bookingId");
		String newDate = request.getParameter("newDate");
		String newTime = request.getParameter("newTime");

		if (bookingId == null || newDate == null || newTime == null) {
			response.sendRedirect(request.getContextPath()
					+ "/admin/dashboard.jsp?page=bookings&error=Booking ID, new date and time are required");
			return;
		}

		// Get user ID from session
		HttpSession session = request.getSession();
		String username = (String) session.getAttribute("adminUser");
		if (username == null) {
			response.sendRedirect(request.getContextPath() + "/admin/login.jsp");
			return;
		}

		boolean rescheduled = BookingModel.rescheduleBooking(Integer.parseInt(bookingId), 0, newDate, newTime);

		if (rescheduled) {
			response.sendRedirect(request.getContextPath()
					+ "/admin/dashboard.jsp?page=bookings&message=Booking rescheduled successfully");
		} else {
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=bookings&error=Failed to reschedule booking");
		}
	}

	private void handleExport(HttpServletRequest request, HttpServletResponse response) throws IOException {
		// Get filter parameters
		String statusFilter = request.getParameter("status");
		String searchTerm = request.getParameter("search");

		// Set response headers for CSV download
		response.setContentType("text/csv");
		response.setHeader("Content-Disposition", "attachment; filename=\"bookings.csv\"");

		// Write CSV header
		StringBuilder csv = new StringBuilder();
		csv.append("Booking Reference,Service,Date,Time,Duration,Status,Total Price,Special Requests\n");

		try {
			// Get all bookings with filters
			List<Map<String, Object>> bookings = BookingModel.getAllBookings(0); // Replace 0 with actual user ID

			// Filter if needed
			if (statusFilter != null && !statusFilter.equals("all")) {
				bookings = bookings.stream()
						.filter(booking -> booking.get("status_name").toString().equalsIgnoreCase(statusFilter))
						.toList();
			}

			// Add each booking to CSV
			for (Map<String, Object> booking : bookings) {
				csv.append(String.format("\"%s\",", booking.get("booking_reference")))
						.append(String.format("\"%s\",", booking.get("service_name")))
						.append(String.format("\"%s\",", booking.get("service_date")))
						.append(String.format("\"%s\",", booking.get("time")))
						.append(String.format("\"%s hours\",", booking.get("hours")))
						.append(String.format("\"%s\",", booking.get("status_name")))
						.append(String.format("\"$%.2f\",", booking.get("total_price")))
						.append(String.format("\"%s\"\n",
								booking.get("special_requests") != null ? booking.get("special_requests") : ""));
			}

			// Write to response
			response.getWriter().write(csv.toString());
		} catch (Exception e) {
			e.printStackTrace();
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=bookings&error=Failed to export bookings");
		}
	}
}