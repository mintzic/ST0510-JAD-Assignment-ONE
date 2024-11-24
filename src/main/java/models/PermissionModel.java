package models;

import java.util.Map;
import services.Database;

public class PermissionModel {
    private int permissionId;
    private boolean create;
    private boolean read;
    private boolean update;
    private boolean delete;

    public PermissionModel() {
    }

    public int getPermissionId() {
        return permissionId;
    }

    public void setPermissionId(int permissionId) {
        this.permissionId = permissionId;
    }

    public boolean isCreate() {
        return create;
    }

    public void setCreate(boolean create) {
        this.create = create;
    }

    public boolean isRead() {
        return read;
    }

    public void setRead(boolean read) {
        this.read = read;
    }

    public boolean isUpdate() {
        return update;
    }

    public void setUpdate(boolean update) {
        this.update = update;
    }

    public boolean isDelete() {
        return delete;
    }

    public void setDelete(boolean delete) {
        this.delete = delete;
    }

    public boolean hasPermission(String action) {
        switch (action) {
            case "create":
                return this.create;
            case "read":
                return this.read;
            case "update":
                return this.update;
            case "delete":
                return this.delete;
            default:
                return false;
        }
    }

    public static PermissionModel create(boolean create, boolean read, boolean update, boolean delete) {
        String sql = "INSERT INTO permissions (create, read, update, delete) VALUES (?, ?, ?, ?)";

        int insertId = Database.insert(sql, create, read, update, delete);

        if (insertId == 0) {
            return null;
        }

        String selectSql = "SELECT * FROM permissions WHERE permission_id = ?";
        Map<String, Object> result = Database.queryOne(selectSql, insertId);
        return result != null ? ResultMapper(result) : null;
    }

    private static PermissionModel ResultMapper(Map<String, Object> result) {
        PermissionModel permission = new PermissionModel();

        permission.setPermissionId((int) result.get("permission_id"));
        permission.setCreate((boolean) result.get("create"));
        permission.setRead((boolean) result.get("read"));
        permission.setUpdate((boolean) result.get("update"));
        permission.setDelete((boolean) result.get("delete"));

        return permission;
    }
}
