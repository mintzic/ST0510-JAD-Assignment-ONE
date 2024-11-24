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
import models.StatusModel;
import models.UserModel;

@WebServlet("/members")
public class Members extends HttpServlet {
	private static final long serialVersionUID = 1L;

	public Members() {
		super();
	}

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		String action = request.getParameter("action");
		String userId = request.getParameter("userId");

		try {
			switch (action) {
			case "get":
				getMember(request, response, userId);
				break;
			case "ban":
				banMember(request, response, userId);
				break;
			case "delete":
				deleteMember(request, response, userId);
				break;
			default:
				response.sendRedirect(
						request.getContextPath() + "/admin/dashboard.jsp?page=members&error=Invalid action");
			}
		} catch (Exception e) {
			e.printStackTrace();
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=members&error=" + e.getMessage());
		}
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		String action = request.getParameter("action");

		try {
			if ("update".equals(action)) {
				updateMember(request, response);
			} else {
				response.sendRedirect(
						request.getContextPath() + "/admin/dashboard.jsp?page=members&error=Invalid action");
			}
		} catch (Exception e) {
			e.printStackTrace();
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=members&error=" + e.getMessage());
		}
	}

	private void getMember(HttpServletRequest request, HttpServletResponse response, String userId)
			throws SQLException, ServletException, IOException {
		List<Map<String, Object>> member = UserModel.getAll(Integer.parseInt(userId));

		if (member != null) {
			request.setAttribute("editMember", member);
			request.getRequestDispatcher("/admin/dashboard.jsp?page=members&action=edit").forward(request, response);
		} else {
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=members&error=Member not found");
		}
	}

	private void updateMember(HttpServletRequest request, HttpServletResponse response)
			throws SQLException, IOException {
		String userId = request.getParameter("userId");
		String username = request.getParameter("username");
		String email = request.getParameter("email");
		String status = request.getParameter("status");

		int statusId = StatusModel.create(status).getStatusId();

		boolean updated = UserModel.update(Integer.parseInt(userId), username, email, statusId);

		if (updated) {
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=members&message=Member updated successfully");
		} else {
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=members&error=Failed to update member");
		}
	}

	private void banMember(HttpServletRequest request, HttpServletResponse response, String userId)
			throws SQLException, IOException {
		int status = StatusModel.create("Banned").getStatusId();

		Boolean banned = UserModel.update(Integer.parseInt(userId), null, null, status);

		if (banned) {
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=members&message=Member banned successfully");
		} else {
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=members&error=Failed to ban member");
		}
	}

	private void deleteMember(HttpServletRequest request, HttpServletResponse response, String userId)
			throws SQLException, IOException {

		// Then delete the user
		boolean deleted = UserModel.delete(Integer.parseInt(userId));

		if (deleted) {
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=members&message=Member deleted successfully");
		} else {
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=members&error=Failed to delete member");
		}
	}
}