package models;

import java.sql.SQLException;

public class StatusModel extends DatabaseModel {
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
			String FuncName = "get_status";
			int status = executeFunction(FuncName, Integer.class, statusName);
			return status;
		} catch (SQLException e) {
			e.printStackTrace();
		} catch (ClassNotFoundException e) {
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
