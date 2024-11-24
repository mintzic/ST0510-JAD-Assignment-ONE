package models;

import java.util.List;
import java.util.Map;

import services.Database;

public class RoleModel {
    private int roleId;
    private String roleName;
    private String description;

    public RoleModel() {
    }

    public int getRoleId() {
        return roleId;
    }

    public void setRoleId(int roleId) {
        this.roleId = roleId;
    }

    public String getRoleName() {
        return roleName;
    }

    public void setRoleName(String roleName) {
        this.roleName = roleName;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public static RoleModel create(String roleName) {
        String insertSql = "INSERT IGNORE INTO roles (role_name) VALUES (?)";
        Database.insert(insertSql, roleName);

        Database.resetAutoIncrement("roles");

        String selectSql = "SELECT * FROM roles WHERE role_name = ?";
        Map<String, Object> result = Database.queryOne(selectSql, roleName);

        return result != null ? ResultMapper(result) : null;
    }

    public static RoleModel getById(int roleId) {
        String selectSql = "SELECT * FROM roles WHERE role_id = ?";
        Map<String, Object> result = Database.queryOne(selectSql, roleId);

        return result != null ? ResultMapper(result) : null;
    }

    public static List<Map<String, Object>> getAllRoles() {
        String sql = "SELECT * FROM roles ORDER BY role_name";
        return Database.query(sql);
    }

    private static RoleModel ResultMapper(Map<String, Object> result) {
        RoleModel role = new RoleModel();
        role.setRoleId((int) result.get("role_id"));
        role.setRoleName((String) result.get("role_name"));
        role.setDescription((String) result.get("description"));

        return role;
    }
}
