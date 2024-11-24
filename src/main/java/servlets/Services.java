package servlets;

import java.io.IOException;
import java.io.InputStream;
import java.sql.SQLException;
import java.util.Collection;
import java.util.List;
import java.util.Map;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import models.AssetModel;
import models.CategoryModel;
import models.ServiceModel;
import models.StatusModel;
import services.Database;
import services.ImageUploadService;
import services.ImageUploadService.UploadResponse;

@WebServlet("/services")
@MultipartConfig(fileSizeThreshold = 1024 * 1024 * 5, // 5 MB
		maxFileSize = 1024 * 1024 * 30, // 30 MB
		maxRequestSize = 1024 * 1024 * 100 // 100 MB
)
public class Services extends HttpServlet {
	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String action = request.getParameter("action");
		String id = request.getParameter("id");

		try {
			if ("edit".equals(action) && id != null) {
				prepareEditService(request, response, id);
			} else if ("delete".equals(action) && id != null) {
				deleteService(request, response, id);
			} else {
				response.sendRedirect(
						request.getContextPath() + "/admin/dashboard.jsp?page=services&error=Invalid action");
			}
		} catch (Exception e) {
			e.printStackTrace();
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=services&error=" + e.getMessage());
		}
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String action = request.getParameter("action");
		System.out.println("Action: " + action);

		try {
			switch (action) {
				case "update":
					updateService(request, response);
					break;
				case "create":
					createService(request, response);
					break;
				case "deleteAsset":
					deleteAsset(request, response);
					break;
				default:
					response.sendRedirect(
							request.getContextPath() + "/admin/dashboard.jsp?page=services&error=Invalid action");
			}
		} catch (Exception e) {
			e.printStackTrace();
			response.sendRedirect(
					request.getContextPath() + "/admin/dashboard.jsp?page=services&error=" + e.getMessage());
		}
	}

	private void prepareEditService(HttpServletRequest request, HttpServletResponse response, String id)
			throws SQLException, ServletException, IOException {
		List<Map<String, Object>> service = null;
		if (id != null) {
			service = ServiceModel.get(Integer.parseInt(id));

			if (service == null) {
				response.sendRedirect(
						request.getContextPath() + "/admin/dashboard.jsp?page=services&error=Service not found");
				return;
			}
		}

		// Get categories for dropdown
		List<Map<String, Object>> categories = CategoryModel.getCategoryList();
		// Get statuses for dropdown
		List<Map<String, Object>> statuses = StatusModel.getStatusList();
		// Get service assets if editing
		List<Map<String, Object>> assets = null;
		if (id != null) {
			assets = AssetModel.getServiceAssetsList(Integer.parseInt(id));
		}

		request.setAttribute("service", service);
		request.setAttribute("categories", categories);
		request.setAttribute("statuses", statuses);
		request.setAttribute("assets", assets);
		request.setAttribute("edit", true);
		request.getRequestDispatcher("/admin/dashboard.jsp?page=serviceForm").forward(request, response);
	}

	private void updateService(HttpServletRequest request, HttpServletResponse response)
			throws SQLException, IOException, ServletException {
		String id = request.getParameter("id");
		String name = request.getParameter("name");
		String rate = request.getParameter("rate");
		String categoryName = request.getParameter("categorySelect");
		String description = request.getParameter("description");

		String statusName = request.getParameter("statusSelect");
		String newCategoryName = request.getParameter("newCategoryName");
		String newCategoryType = request.getParameter("newCategoryType");
		String newStatusName = request.getParameter("newStatusName");

		// Log the received values for debugging
		System.out.println("Id: " + id);
		System.out.println("Name: " + name);
		System.out.println("Rate: " + rate);
		System.out.println("Category: " + categoryName);
		System.out.println("Description: " + description);
		System.out.println("Status: " + statusName);
		System.out.println("New Category Name: " + newCategoryName);
		System.out.println("New Category Type: " + newCategoryType);
		System.out.println("New Status Name: " + newStatusName);

		// Check if status is provided or use the new one
		if (statusName == null || statusName.isEmpty()) {
			if (newStatusName != null && !newStatusName.isEmpty()) {
				statusName = newStatusName;
			} else {
				System.out.println("Error: No status selected and no new status provided.");
				response.sendRedirect(request.getContextPath()
						+ "/admin/dashboard.jsp?page=services&error.jsp?message=Please select or provide a status.");
				return;
			}
		}

		// Check if category is provided or use the new one
		if (categoryName == null || categoryName.isEmpty()) {
			if (newCategoryName != null && !newCategoryName.isEmpty() && newCategoryType != null
					&& !newCategoryType.isEmpty()) {
				categoryName = newCategoryName;
			} else {
				System.out.println("Error: No category selected and no new category provided.");
				response.sendRedirect(request.getContextPath()
						+ "/admin/dashboard.jsp?page=services&error.jsp?message=Please select or provide a category.");
				return;
			}
		}

		boolean updated = ServiceModel.update(Integer.parseInt(id), name, Double.parseDouble(rate), description,
				statusName, categoryName, newCategoryType);

		Collection<Part> parts = request.getParts();
		for (Part part : parts) {
			// System.out.println(part.getName() + " " + part.getSize());
			if ("images".equals(part.getName()) && part.getSize() > 0) {
				processImageUpload(part, Integer.parseInt(id));
			}
		}

		if (updated) {
			// AJAX Redirect
			response.setContentType("application/json");
			response.getWriter().write("{\"success\": true, \"redirect\": \"" + request.getContextPath()
					+ "/admin/dashboard.jsp?page=services&message=Service updated successfully\"}");
		} else {
			response.setContentType("application/json");
			response.getWriter().write("{\"success\": false, \"error\": \"Failed to update service\"}");
		}
	}

	private void createService(HttpServletRequest request, HttpServletResponse response)
			throws SQLException, IOException, ServletException {
		// Retrieve form parameters
		String name = request.getParameter("name");
		String rate = request.getParameter("rate");
		String categoryName = request.getParameter("categorySelect");
		String description = request.getParameter("description");

		String statusName = request.getParameter("statusSelect");
		String newCategoryName = request.getParameter("newCategoryName");
		String newCategoryType = request.getParameter("newCategoryType");
		String newStatusName = request.getParameter("newStatusName");

		// Check if status is provided or use the new one
		if (statusName == null || statusName.isEmpty()) {
			if (newStatusName != null && !newStatusName.isEmpty()) {
				statusName = newStatusName;
			} else {
				System.out.println("Error: No status selected and no new status provided.");
				response.sendRedirect(request.getContextPath()
						+ "/admin/dashboard.jsp?page=services&error.jsp?message=Please select or provide a status.");
				return;
			}
		}

		// Check if category is provided or use the new one
		if (categoryName == null || categoryName.isEmpty()) {
			if (newCategoryName != null && !newCategoryName.isEmpty() && newCategoryType != null
					&& !newCategoryType.isEmpty()) {
				categoryName = newCategoryName;
			} else {
				System.out.println("Error: No category selected and no new category provided.");
				response.sendRedirect(request.getContextPath()
						+ "/admin/dashboard.jsp?page=services&error.jsp?message=Please select or provide a category.");
				return;
			}
		}

		// Create the ServiceModel
		ServiceModel service = ServiceModel.create(name, Double.parseDouble(rate), description, statusName,
				categoryName, newCategoryType);

		// If service creation is successful, redirect to the dashboard page
		if (service != null) {
			// System.out.println(request.getParts());
			Collection<Part> parts = request.getParts();
			for (Part part : parts) {
				// System.out.println(part.getName() + " " + part.getSize());
				if ("images".equals(part.getName()) && part.getSize() > 0) {
					processImageUpload(part, service.getServiceId());
				}
			}

			// AJAX Redirect
			response.setContentType("application/json");
			response.getWriter().write("{\"success\": true, \"redirect\": \"" + request.getContextPath()
					+ "/admin/dashboard.jsp?page=services&message=Service created successfully\"}");
		} else {
			response.setContentType("application/json");
			response.getWriter().write("{\"success\": false, \"error\": \"Failed to create service\"}");
		}
	}

	private void processImageUpload(Part imagePart, int serviceId) throws IOException {
		// Validate file type
		String contentType = imagePart.getContentType();
		if (!contentType.startsWith("image/")) {
			System.out.println("Not Image");
			return;
		}

		// Read the image data
		byte[] imageData;
		try (InputStream imageInputStream = imagePart.getInputStream()) {
			imageData = imageInputStream.readAllBytes();
		}

		try {
			UploadResponse uploadResponse = ImageUploadService.uploadImage(imageData);

			// Create asset record
			AssetModel assetResult = AssetModel.create(uploadResponse.getUrl(), uploadResponse.getDeleteHash(), "");

			if (assetResult != null) {
				int assetId = assetResult.getAssetId();

				AssetModel.createServiceAsset(serviceId, assetId);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
	}

	private void deleteService(HttpServletRequest request, HttpServletResponse response, String id)
			throws SQLException, IOException {
		// Get all assets to delete from Imgur
		List<Map<String, Object>> assets = Database.query("SELECT a.* FROM service_asset sa "
				+ "JOIN asset a ON sa.asset_id = a.asset_id " + "WHERE sa.service_id = ?", id);

		// Delete service_asset links
		Database.delete("DELETE FROM service_asset WHERE service_id = ?", id);

		// Delete the service
		boolean deleted = Database.delete("DELETE FROM service WHERE service_id = ?", id);

		if (deleted) {
			// Try to delete images from Imgur in background
			for (Map<String, Object> asset : assets) {
				String deleteHash = (String) asset.get("delete_hash");
				if (deleteHash != null && !deleteHash.isEmpty()) {
					try {
						ImageUploadService.deleteImage(deleteHash);
					} catch (Exception e) {
						e.printStackTrace();
					}
				}
			}

			// AJAX Redirect
			response.setContentType("application/json");
			response.getWriter().write("{\"success\": true, \"redirect\": \"" + request.getContextPath()
					+ "/admin/dashboard.jsp?page=services&message=Image deleted successfully\"}");
		} else {
			response.setContentType("application/json");
			response.getWriter().write("{\"success\": false, \"error\": \"Failed to delete image\"}");
		}
	}

	private void deleteAsset(HttpServletRequest request, HttpServletResponse response)
			throws SQLException, IOException {
		String assetId = request.getParameter("assetId");

		Map<String, Object> asset = Database.queryOne("SELECT * FROM asset WHERE asset_id = ?", assetId);

		if (asset != null) {
			String deleteHash = (String) asset.get("delete_hash");

			// Delete from database first
			Database.delete("DELETE FROM service_asset WHERE asset_id = ?", assetId);
			Database.delete("DELETE FROM asset WHERE asset_id = ?", assetId);

			// Try to delete from Imgur
			if (deleteHash != null && !deleteHash.isEmpty()) {
				try {
					ImageUploadService.deleteImage(deleteHash);
				} catch (Exception e) {
					e.printStackTrace();
				}
			}

			response.setStatus(HttpServletResponse.SC_OK);
		} else {
			response.setStatus(HttpServletResponse.SC_NOT_FOUND);
			response.getWriter().write("Asset not found");
		}
	}
}