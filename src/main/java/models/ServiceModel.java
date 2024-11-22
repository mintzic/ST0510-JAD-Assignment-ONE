package models;

import java.sql.*;
import java.util.*;

public class ServiceModel extends DatabaseModel {
    private int serviceId;
    private String name;
    private String description;
    private double rate;
    private int categoryId;
    private int statusId;
    private String categoryName;
    
    // Default constructor
    public ServiceModel() {
    }
    
    // Constructor with fields
    public ServiceModel(String name, String description, double rate, int categoryId) {
        this.name = name;
        this.description = description;
        this.rate = rate;
        this.categoryId = categoryId;
        this.statusId = new StatusModel().getByName("Active");
    }
    
    // Getters and Setters
    public int getServiceId() { return serviceId; }
    public void setServiceId(int serviceId) { this.serviceId = serviceId; }
    
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public double getRate() { return rate; }
    public void setRate(double rate) { this.rate = rate; }
    
    public int getCategoryId() { return categoryId; }
    public void setCategoryId(int categoryId) { this.categoryId = categoryId; }
    
    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }
    
    public int getStatusId() { return statusId; }
    public void setStatusId(int statusId) { this.statusId = statusId; }
    
    // Database Operations
//    public static List<Map<String, Object>> getAllCategories() {
//        try {
//            String sql = "SELECT * FROM category";
//            return query(sql);
//        } catch (SQLException | ClassNotFoundException e) {
//            e.printStackTrace();
//            return new ArrayList<>();
//        }
//    }
    
    public static List<Map<String, Object>> getServicesCategory(){
    	try {
    		String sql = "SELECT DISTINCT c.* " + // Space after `c.*`
    	             "FROM category c " +      // Space after `c`
    	             "JOIN service s ON c.category_id = s.category_id"; // Proper spacing
    		return query(sql); 		
    	} catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }
    
    public static List<Map<String, Object>> getAllServices() {
        try {
            String sql = "SELECT s.*, c.name as category_name " +
                        "FROM service s " +
                        "JOIN category c ON s.category_id = c.category_id ";
            return query(sql);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }
    
    public static List<Map<String, Object>> getServicesByCategory(int categoryId) {
        try {
            String sql = "SELECT s.*, c.name as category_name " +
                        "FROM service s " +
                        "JOIN category c ON s.category_id = c.category_id " +
                        "WHERE s.category_id = ?";
            return query(sql, categoryId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }
    
    public static ServiceModel getServiceById(int serviceId) {
        try {
            String sql = "SELECT s.*, c.name as category_name " +
                        "FROM service s " +
                        "JOIN category c ON s.category_id = c.category_id " +
                        "WHERE s.service_id = ?";
                        
            Map<String, Object> result = queryFirst(sql, serviceId);
            
            if (result != null) {
				ServiceModel service = new ServiceModel();
				service.setServiceId((Integer) result.get("service_id"));
				service.setDescription((String) result.get("description"));
				service.setName((String) result.get("name"));
				service.setRate((Double) result.get("rate"));
				service.setCategoryId((Integer) result.get("category_id"));
				service.setCategoryName((String) result.get("category_name"));
				
				return service;
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    public boolean create() {
        try {
            String sql = "INSERT INTO service (name, description, rate, category_id, status_id) VALUES (?, ?, ?, ?, ?)";
            int id = executeInsert(sql, name, description, rate, categoryId, statusId);
            if (id > 0) {
                this.serviceId = id;
                return true;
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    public boolean update() {
        try {
            String sql = "UPDATE service SET name=?, description=?, rate=?, category_id=?, status_id=?, updated_at=NOW() WHERE service_id=?";
            return executeUpdate(sql, name, description, rate, categoryId, statusId, serviceId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return false;
    }
}