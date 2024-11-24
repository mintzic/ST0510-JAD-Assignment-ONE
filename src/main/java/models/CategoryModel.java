package models;

import java.sql.SQLException;
import java.time.LocalDateTime;
import services.Database;
import java.util.*;

public class CategoryModel {
    private int categoryId;
    private String name;
    private String description;
    private String type;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    public CategoryModel() {
    }

    public int getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(int categoryId) {
        this.categoryId = categoryId;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getType() {
        return type;
    }

    public void setType(String type) {
        this.type = type;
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

    public static CategoryModel get(int categoryId) {
        String sql = "SELECT * FROM category WHERE category_id = ?";
        Map<String, Object> result = Database.queryOne(sql, categoryId);
        return result == null ? null : ResultMapper(result);
    }

    public static CategoryModel getByName(String name) {
        String sql = "SELECT * FROM category WHERE name = ?";
        Map<String, Object> result = Database.queryOne(sql, name);
        return result == null ? null : ResultMapper(result);
    }

    public static CategoryModel create(String name, String description, String type) {
        CategoryModel category;
        if ((name == null) || (description == null && type == null)) {
            return null;
        } else {
            category = getByName(name);
        }

        String fDescription = (description != null) ? description : category.getDescription();
        String fType = (type != null) ? type : category.getType();

        String insertSql = "INSERT IGNORE INTO category (name, description, type) VALUES (?, ?, ?)";
        Database.insert(insertSql, name, fDescription, fType);
        Database.resetAutoIncrement("category");

        String selectSql = "SELECT * FROM category WHERE name = ?";

        Map<String, Object> result = Database.queryOne(selectSql, name);
        return result == null ? null : ResultMapper(result);
    }

    public static CategoryModel createWithTransaction(String name, String description, String type) {
        try {
            CategoryModel category;
            if ((name == null) || (description == null && type == null)) {
                return null;
            } else {
                category = getByName(name);
            }

            String fDescription = (description != null) ? description : category.getDescription();
            String fType = (type != null) ? type : category.getType();

            String insertSql = "INSERT IGNORE INTO category (name, description, type) VALUES (?, ?, ?)";
            Database.executeInTransaction(insertSql, name, fDescription, fType);
            Database.resetAutoIncrement("category");

            String selectSql = "SELECT * FROM category WHERE name = ?";

            Map<String, Object> result = Database.queryOneInTransaction(selectSql, name);
            return result == null ? null : ResultMapper(result);
        } catch (SQLException e) {
            e.printStackTrace();
            return null;
        }
    }

    public static boolean update(int categoryId, String name, String description, String type) {
        CategoryModel category;
        if (name == null && description == null && type == null) {
            return false;
        } else {
            category = get(categoryId);
        }

        String fName = (name != null) ? name : category.getName();
        String fDescription = (description != null) ? description : category.getDescription();
        String fType = (type != null) ? type : category.getType();

        String sql = """
                UPDATE category SET name = ?, description = ?, type = ?
                WHERE category_id = ?;
                """;

        return Database.update(sql, fName, fDescription, fType, categoryId);
    }

    public static List<Map<String, Object>> getCategoryList() {
        String sql = "SELECT * FROM category";
        return Database.query(sql);
    }

    private static CategoryModel ResultMapper(Map<String, Object> result) {
        CategoryModel category = new CategoryModel();
        category.setCategoryId((int) result.get("category_id"));
        category.setName((String) result.get("name"));
        category.setDescription((String) result.get("description"));
        category.setType((String) result.get("type"));
        category.setCreatedAt((LocalDateTime) result.get("created_at"));
        category.setUpdatedAt((LocalDateTime) result.get("updated_at"));

        return category;
    }
}