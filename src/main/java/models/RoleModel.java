package models;

import java.sql.*;
import java.util.*;

public class RoleModel extends DatabaseModel {
	private int roleId;
	private String roleName;
	private String description;
	private List<PermissionModel> permissions;

	// Constructors
	public RoleModel() {
	}

	public RoleModel(int roleId, String roleName, String description) {
		this.roleId = roleId;
		this.roleName = roleName;
		this.description = description;
	}

	// Getters and Setters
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

	public List<PermissionModel> getPermissions() {
		return permissions;
	}

	public void setPermissions(List<PermissionModel> permissions) {
		this.permissions = permissions;
	}

	// Database Operations
	public boolean create() {
		try {
			String sql = "INSERT INTO roles (role_name, description) VALUES (?, ?)";
			int id = executeInsert(sql, roleName, description);
			if (id > 0) {
				this.roleId = id;
				return true;
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	public boolean update() {
		try {
			String sql = "UPDATE roles SET role_name = ?, description = ? WHERE role_id = ?";
			return executeUpdate(sql, roleName, description, roleId);
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	public boolean delete() {
		try {
			// First delete related entries in user_roles_permissions
			String deletePermissionsSql = "DELETE FROM user_roles_permissions WHERE role_id = ?";
			executeDelete(deletePermissionsSql, roleId);

			// Then delete the role
			String deleteRoleSql = "DELETE FROM roles WHERE role_id = ?";
			return executeDelete(deleteRoleSql, roleId);
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	public static RoleModel getById(int id) {
		try {
			String sql = "SELECT * FROM roles WHERE role_id = ?";
			Map<String, Object> result = queryFirst(sql, id);
			if (result != null) {
				return mapResultToRole(result);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return null;
	}

	public static RoleModel getByName(String name) {
		try {
			String sql = "SELECT * FROM roles WHERE role_name = ?";
			Map<String, Object> result = queryFirst(sql, name);
			if (result != null) {
				return mapResultToRole(result);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return null;
	}

	public static List<RoleModel> getAll() {
		try {
			String sql = "SELECT * FROM roles";
			List<Map<String, Object>> results = query(sql);
			List<RoleModel> roles = new ArrayList<>();

			for (Map<String, Object> result : results) {
				roles.add(mapResultToRole(result));
			}
			return roles;
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return new ArrayList<>();
	}

	// Load permissions for this role
	public void loadPermissions() {
		try {
			String sql = "SELECT p.* FROM permissions p "
					+ "JOIN user_roles_permissions urp ON p.permisson_id = urp.permission_id "
					+ "WHERE urp.role_id = ?";

			List<Map<String, Object>> results = query(sql, roleId);
			permissions = new ArrayList<>();

			for (Map<String, Object> row : results) {
				PermissionModel permission = new PermissionModel();
				permission.setPermissionId((Integer) row.get("permisson_id"));
				permission.setCanCreate((Boolean) row.get("create"));
				permission.setCanRead((Boolean) row.get("read"));
				permission.setCanUpdate((Boolean) row.get("update"));
				permission.setCanDelete((Boolean) row.get("delete"));
				permissions.add(permission);
			}

			return;
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		permissions = new ArrayList<>();
	}

	// Assign permissions to role
	public boolean assignPermission(int permissionId, int userId) {
		try {
			String sql = "INSERT INTO user_roles_permissions (user_id, role_id, permission_id) " + "VALUES (?, ?, ?)";
			return executeUpdate(sql, userId, roleId, permissionId);
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	// Remove permission from role
	public boolean removePermission(int permissionId, int userId) {
		try {
			String sql = "DELETE FROM user_roles_permissions WHERE user_id = ? AND role_id = ? "
					+ "AND permission_id = ?";
			return executeDelete(sql, userId, roleId, permissionId);
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	// Check if role has specific permission
	public boolean hasPermission(int permissionId) {
		if (permissions == null) {
			loadPermissions();
		}
		return permissions.stream().anyMatch(p -> p.getPermissionId() == permissionId);
	}

	// Static helper method to map database result to RoleModel
	private static RoleModel mapResultToRole(Map<String, Object> result) {
		RoleModel role = new RoleModel();
		role.setRoleId((Integer) result.get("role_id"));
		role.setRoleName((String) result.get("role_name"));
		role.setDescription((String) result.get("description"));
		return role;
	}

	// Validation method
	public boolean isValid() {
		return roleName != null && !roleName.trim().isEmpty();
	}
}