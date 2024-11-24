package models;

import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import services.Database;
import services.DynamicQueryBuilder;

public class ServiceModel {
	private int serviceId;
	private String name;
	private double rate;
	private String description;
	private int categoryId;
	private int statusId;
	private LocalDateTime createdAt;
	private LocalDateTime updatedAt;
	private String assetUrl;

	public ServiceModel() {
	}

	public int getServiceId() {
		return serviceId;
	}

	public void setServiceId(int serviceId) {
		this.serviceId = serviceId;
	}

	// Add getter and setter
	public String getAssetUrl() {
	    return assetUrl;
	}

	public void setAssetUrl(String assetUrl) {
	    this.assetUrl = assetUrl;
	}
	
	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public double getRate() {
		return rate;
	}

	public void setRate(double rate) {
		this.rate = rate;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public int getCategoryId() {
		return categoryId;
	}

	public void setCategoryId(int categoryId) {
		this.categoryId = categoryId;
	}

	public int getStatusId() {
		return statusId;
	}

	public void setStatusId(int statusId) {
		this.statusId = statusId;
	}

	public LocalDateTime getCreatedAt() {
		return createdAt;
	}

	public void setCreatedAt(LocalDateTime createdAt) {
		this.createdAt = createdAt;
	}

	public LocalDateTime getUpdatedAt() {
		return updatedAt;
	}

	public void setUpdatedAt(LocalDateTime updatedAt) {
		this.updatedAt = updatedAt;
	}

	public static List<Map<String, Object>> get(int serviceId) {
		Map<String, Object> conditions = new HashMap<>();
		conditions.put("service_id", serviceId);
		List<Map<String, Object>> result = DynamicQueryBuilder.queryWithRelations("service", conditions);

		return result;
	}

	public static ServiceModel create(String name, double rate, String description, String status, String category,
			String category_type) {
		int categoryId = CategoryModel.create(category, description, category_type).getCategoryId();
		int statusId = StatusModel.create(status).getStatusId();
		String insertSql = "INSERT INTO service (name, rate, description, category_id, status_id) VALUES (?, ?, ?, ?, ?)";
		int serviceId = Database.insert(insertSql, name, rate, description, categoryId, statusId);

		if (serviceId == 0) {
			return null;
		}

		String selectSql = "SELECT * FROM service WHERE service_id = ?";
		Map<String, Object> result = Database.queryOne(selectSql, serviceId);

		return result != null ? ResultMapper(result) : null;
	}

	public static ServiceModel createWithTransaction(String name, double rate, String description, String status,
			String category, String category_type) {
		try {
			Database.beginTransaction();

			int categoryId = CategoryModel.createWithTransaction(category, description, category_type).getCategoryId();
			int statusId = StatusModel.createWithTransaction(status).getStatusId();
			String insertSql = "INSERT INTO service (name, rate, description, category_id, status_id) VALUES (?, ?, ?, ?, ?)";
			Integer serviceId = Database.insertInTransaction(insertSql, name, rate, description, categoryId, statusId);

			if (serviceId == 0) {
				Database.rollbackTransaction();
				return null;
			}

			String selectSql = "SELECT * FROM service WHERE service_id = ?";
			Map<String, Object> result = Database.queryOneInTransaction(selectSql, serviceId);

			Database.commitTransaction();

			return result != null ? ResultMapper(result) : null;
		} catch (SQLException e) {
			e.printStackTrace();
			return null;
		}
	}

	public static boolean update(int serviceId, String name, double rate, String description, String status,
			String category, String category_type) {
		int categoryId = CategoryModel.create(category, description, category_type).getCategoryId();
		int statusId = StatusModel.create(status).getStatusId();
		String insertSql = "UPDATE service SET name = ?, rate = ?, description = ?, status_id = ?, category_id = ? WHERE service_id = ?";
		;

		return Database.update(insertSql, name, rate, description, statusId, categoryId, serviceId);
	}

	public static Boolean updateWithTransaction(int serviceId, String name, double rate, String description,
			String status, String category, String category_type) {
		try {
			Database.beginTransaction();

			int categoryId = CategoryModel.create(category, description, category_type).getCategoryId();
			int statusId = StatusModel.create(status).getStatusId();
			String insertSql = "UPDATE service SET name = ?, rate = ?, description = ?, status_id = ?, category_id = ? WHERE service_id = ?";
			;

			Boolean result = Database.executeInTransaction(insertSql, name, rate, description, statusId, categoryId,
					serviceId);
			if (result) {
				Database.commitTransaction();
				return true;
			} else {
				Database.rollbackTransaction();
				return false;
			}
		} catch (SQLException e) {
			e.printStackTrace();
			return null;
		}
	}

	public static boolean delete(int serviceId) {
		Map<String, Object> conditions = new HashMap<>();
		conditions.put("service_id", serviceId);
		return DynamicQueryBuilder.deleteWithRelations("service", conditions);
	}

	// public static List<Map<String, Object>> paginate(int page, int limit) {
	// return DynamicQueryBuilder.paginate("service", page, limit);
	// }

	private static ServiceModel ResultMapper(Map<String, Object> result) {
		ServiceModel service = new ServiceModel();
		service.setServiceId((int) result.get("service_id"));
		service.setName((String) result.get("name"));
		service.setRate((double) result.get("rate"));
		service.setDescription((String) result.get("description"));
		service.setCategoryId((int) result.get("category_id"));
		service.setStatusId((int) result.get("status_id"));
		service.setCreatedAt((LocalDateTime) result.get("created_at"));
		service.setUpdatedAt((LocalDateTime) result.get("updated_at"));

		return service;
	}

	public static List<Map<String, Object>> getServicesCategory() {
		try {
			System.out.println("im here");
			String sql = "SELECT DISTINCT c.* " + "FROM category c "
					+ "JOIN service s ON c.category_id = s.category_id";
			return Database.query(sql);
		} catch (Exception e) {
			e.printStackTrace();
			return new ArrayList<>();
		}
	}

	public static List<Map<String, Object>> getAllServices() {
		try {
	        String sql = """
	                SELECT s.*, s.name, a.asset_url 
	                FROM service s 
	                JOIN category c ON s.category_id = c.category_id 
	                LEFT JOIN service_asset sa ON s.service_id = sa.service_id 
	                LEFT JOIN asset a ON sa.asset_id = a.asset_id
	                """;
			return Database.query(sql);
		} catch (Exception e) {
			e.printStackTrace();
			return new ArrayList<>();
		}
	}

	public static List<Map<String, Object>> getServicesByCategory(int categoryId) {
		try {
			String sql = "SELECT s.*, c.name as category_name " + "FROM service s "
					+ "JOIN category c ON s.category_id = c.category_id " + "WHERE s.category_id = ?";
			return Database.query(sql, categoryId);
		} catch (Exception e) {
			e.printStackTrace();
			return new ArrayList<>();
		}
	}

	public static ServiceModel getServiceById(int serviceId) {
		try {
			String sql = "SELECT s.*, c.name as category_name " + "FROM service s "
					+ "JOIN category c ON s.category_id = c.category_id " + "WHERE s.service_id = ?";

			Map<String, Object> result = Database.queryOne(sql, serviceId);

			if (result != null) {
				ServiceModel service = new ServiceModel();
				service.setServiceId((Integer) result.get("service_id"));
				service.setDescription((String) result.get("description"));
				service.setName((String) result.get("name"));
				service.setRate((Double) result.get("rate"));
				service.setCategoryId((Integer) result.get("category_id"));
				/* service.setCategoryName((String) result.get("category_name")); */

				return service;
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}

	public boolean create() {
		try {
			String sql = "INSERT INTO service (name, description, rate, category_id, status_id) VALUES (?, ?, ?, ?, ?)";
			int id = Database.insert(sql, name, description, rate, categoryId, statusId);
			if (id > 0) {
				this.serviceId = id;
				return true;
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return false;
	}

	public boolean update() {
		try {
			String sql = "UPDATE service SET name=?, description=?, rate=?, category_id=?, status_id=?, updated_at=NOW() WHERE service_id=?";
			return Database.update(sql, name, description, rate, categoryId, statusId, serviceId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return false;
	}
}