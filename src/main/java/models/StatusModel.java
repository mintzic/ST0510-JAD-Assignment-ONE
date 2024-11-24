package models;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import services.Database;

public class StatusModel {
    private int statusId;
    private String statusName;

    public StatusModel() {
    }

    public int getStatusId() {
        return statusId;
    }

    public void setStatusId(int statusId) {
        this.statusId = statusId;
    }

    public String getStatusName() {
        return statusName;
    }

    public void setStatusName(String statusName) {
        this.statusName = statusName;
    }

    public static StatusModel create(String statusName) {
        String insertSql = "INSERT IGNORE INTO status (status_name) VALUES (?)";
        Database.insert(insertSql, statusName);
        Database.resetAutoIncrement("status");

        String selectSql = "SELECT * FROM status WHERE status_name = ?";

        Map<String, Object> result = Database.queryOne(selectSql, statusName);
        return result == null ? null : ResultMapper(result);
    }

    public static boolean update(int statusId, String statusName) {
        String sql = "UPDATE status SET status_name = ? WHERE status_id = ?";

        return Database.update(sql, statusName, statusId);
    }

    public static boolean delete(int statusId) {
        String sql = "DELETE FROM status WHERE status_id = ?";

        return Database.delete(sql, statusId);
    }

    public static List<Map<String, Object>> getStatusListFilter(List<String> roleNames) {
        if (roleNames == null || roleNames.isEmpty()) {
            return new ArrayList<>();
        }

        StringBuilder sqlBuilder = new StringBuilder();
        sqlBuilder.append("SELECT st.* FROM status st ")
                .append("JOIN users u ON u.status_id = st.status_id ")
                .append("JOIN user_roles_permissions urp ON urp.user_id = u.user_id ")
                .append("JOIN roles r ON r.role_id = urp.role_id ")
                .append("WHERE role_name IN (");

        String placeholders = String.join(",", Collections.nCopies(roleNames.size(), "?"));
        sqlBuilder.append(placeholders)
                .append(") ")
                .append("ORDER BY status_id");

        return Database.query(sqlBuilder.toString(), roleNames.toArray());
    }

    public static List<Map<String, Object>> getStatusList() {
        String sql = "SELECT * FROM status ORDER BY status_id";

        return Database.query(sql);
    }

    private static StatusModel ResultMapper(Map<String, Object> result) {
        StatusModel status = new StatusModel();
        status.setStatusId((int) result.get("status_id"));
        status.setStatusName((String) result.get("status_name"));
        return status;
    }
}
=======
import java.sql.DatabaseMetaData;
import java.sql.SQLException;
import java.sql.Types;
import java.util.HashMap;
import java.util.Map;

import services.Database;

public class StatusModel {
	private int statusId;
	private String statusName;

	public StatusModel() {
	}

	public StatusModel(int statusId, String statusName) {
		this.statusId = statusId;
		this.statusName = statusName;
	}

	public int getStatusId() {
		return statusId;
	}

	public void setStatusId(int statusId) {
		this.statusId = statusId;
	}

	public String getStatusName() {
		return statusName;
	}

	public void setStatusName(String statusName) {
		this.statusName = statusName;
	}

	public Integer getByName(String statusName) {
		try {
			String procName = "get_status";
			System.out.println("Executing get_status Procedure");

			Map<Integer, Integer> outParams = new HashMap<>();
			outParams.put(2, Types.INTEGER);

			Map<Integer, Object> results = Database.executeStoredProcedureWithOutput(procName, outParams, statusName);

			Object result = results.get(2);

			System.out.println(result);
			if (result instanceof Number) {
				return ((Number) result).intValue();
			}

			return null;
		} catch (Exception e) {
			e.printStackTrace();
		} 
		return null;
	}

	public boolean deleleById() {
		try {
			String sql = "DELETE FROM status WHERE status_id = ?";

			return executeDelete(sql, statusId);
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}

	public boolean deleleByName() {
		try {
			String sql = "DELETE FROM status WHERE status_name = ?";

			return executeDelete(sql, statusName);
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
		return false;
	}
}
