package models;

import java.sql.*;
import java.util.*;

public class PermissionModel extends DatabaseModel {
	private int permissionId;
	private boolean canCreate;
	private boolean canRead;
	private boolean canUpdate;
	private boolean canDelete;

	// Constructors
	public PermissionModel() {
	}

	public PermissionModel(int permissionId, boolean canCreate, boolean canRead, boolean canUpdate, boolean canDelete) {
		this.permissionId = permissionId;
		this.canCreate = canCreate;
		this.canRead = canRead;
		this.canUpdate = canUpdate;
		this.canDelete = canDelete;
	}

	// Getters and Setters
	public int getPermissionId() {
		return permissionId;
	}

	public void setPermissionId(int permissionId) {
		this.permissionId = permissionId;
	}

	public boolean getCanCreate() {
		return canCreate;
	}

	public void setCanCreate(boolean canCreate) {
		this.canCreate = canCreate;
	}

	public boolean getCanRead() {
		return canRead;
	}

	public void setCanRead(boolean canRead) {
		this.canRead = canRead;
	}

	public boolean getCanUpdate() {
		return canUpdate;
	}

	public void setCanUpdate(boolean canUpdate) {
		this.canUpdate = canUpdate;
	}

	public boolean getCanDelete() {
		return canDelete;
	}

	public void setCanDelete(boolean canDelete) {
		this.canDelete = canDelete;
	}

	// Database Operations
	public boolean create() {
		try {
			String sql = "INSERT INTO permissions (create, read, update, delete) VALUES (?, ?, ?, ?)";
			int id = executeInsert(sql, canCreate, canRead, canUpdate, canDelete);
			if (id > 0) {
				this.permissionId = id;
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
			String sql = "UPDATE permissions SET create=?, read=?, update=?, delete=? WHERE permisson_id=?";
			return executeUpdate(sql, canCreate, canRead, canUpdate, canDelete, permissionId);
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	public boolean delete() {
		try {
			String deleteRelationsSql = "DELETE FROM user_roles_permissions WHERE permission_id = ?";
			executeDelete(deleteRelationsSql, permissionId);

			String deletePermissionSql = "DELETE FROM permissions WHERE permisson_id = ?";
			return executeDelete(deletePermissionSql, permissionId);
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	public static PermissionModel getById(int id) {
		try {
			String sql = "SELECT * FROM permissions WHERE permisson_id = ?";
			Map<String, Object> result = queryFirst(sql, id);
			if (result != null) {
				return mapResultToPermission(result);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return null;
	}

	public static List<PermissionModel> getAll() {
		try {
			String sql = "SELECT * FROM permissions";
			List<Map<String, Object>> results = query(sql);
			List<PermissionModel> permissions = new ArrayList<>();

			for (Map<String, Object> result : results) {
				permissions.add(mapResultToPermission(result));
			}
			return permissions;
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return new ArrayList<>();
	}

	// Get users with this permission
	public List<UserModel> getUsers() {
		try {
			String sql = "SELECT u.* FROM users u " + "JOIN user_roles_permissions urp ON u.user_id = urp.user_id "
					+ "WHERE urp.permission_id = ?";

			List<Map<String, Object>> results = query(sql, permissionId);
			List<UserModel> users = new ArrayList<>();

			for (Map<String, Object> result : results) {
				UserModel user = new UserModel();
				user.setUserId((Integer) result.get("user_id"));
				user.setUsername((String) result.get("username"));
				user.setEmail((String) result.get("email"));
				user.setStatusId((Integer) result.get("status_id"));
				users.add(user);
			}
			return users;
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return new ArrayList<>();
	}

	// Get roles with this permission
	public List<RoleModel> getRoles() {
		try {
			String sql = "SELECT r.* FROM roles r " + "JOIN user_roles_permissions urp ON r.role_id = urp.role_id "
					+ "WHERE urp.permission_id = ?";

			List<Map<String, Object>> results = query(sql, permissionId);
			List<RoleModel> roles = new ArrayList<>();

			for (Map<String, Object> result : results) {
				RoleModel role = new RoleModel();
				role.setRoleId((Integer) result.get("role_id"));
				role.setRoleName((String) result.get("role_name"));
				role.setDescription((String) result.get("description"));
				roles.add(role);
			}
			return roles;
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return new ArrayList<>();
	}

	// Check if user has this permission through any role
	public boolean isGrantedToUser(int userId) {
		try {
			String sql = "SELECT COUNT(*) as count FROM user_roles_permissions "
					+ "WHERE user_id = ? AND permission_id = ?";

			Map<String, Object> result = queryFirst(sql, userId, permissionId);
			return result != null && ((Long) result.get("count")) > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	// Helper method to map database result to PermissionModel
	private static PermissionModel mapResultToPermission(Map<String, Object> result) {
		PermissionModel permission = new PermissionModel();
		permission.setPermissionId((Integer) result.get("permisson_id"));
		permission.setCanCreate((Boolean) result.get("create"));
		permission.setCanRead((Boolean) result.get("read"));
		permission.setCanUpdate((Boolean) result.get("update"));
		permission.setCanDelete((Boolean) result.get("delete"));
		return permission;
	}

	// Helper method to get permission string
	public String getPermissionsString() {
		List<String> permissions = new ArrayList<>();
		if (canCreate) {
			permissions.add("Create");
		}
		if (canRead) {
			permissions.add("Read");
		}
		if (canUpdate) {
			permissions.add("Update");
		}
		if (canDelete) {
			permissions.add("Delete");
		}
		return String.join(", ", permissions);
	}

	// Validation
	public boolean isValid() {
		return canCreate || canRead || canUpdate || canDelete;
	}
}