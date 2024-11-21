package models;

import java.sql.*;
import java.util.*;

public abstract class DatabaseModel {
	private static final ConfigModel config = ConfigModel.getInstance();
	private static final String DATABASE_URL = config.getProperty("DATABASE_URL");

	protected static Connection getConnection() throws SQLException, ClassNotFoundException {
		Class.forName("com.mysql.cj.jdbc.Driver");
		return DriverManager.getConnection(DATABASE_URL);
	}

//	Execute Insert Query
	protected static int executeInsert(String sql, Object... params) throws SQLException, ClassNotFoundException {
		try (Connection conn = getConnection();
				PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

			setParameters(pstmt, params);
			int affectedRows = pstmt.executeUpdate();

			if (affectedRows > 0) {
				ResultSet rs = pstmt.getGeneratedKeys();
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		}
		return -1;
	}

//	Execute Update Query
	protected static boolean executeUpdate(String sql, Object... params) throws SQLException, ClassNotFoundException {
		try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

			setParameters(pstmt, params);
			return pstmt.executeUpdate() > 0;
		}
	}

//	Execute Delete Query
	protected static boolean executeDelete(String sql, Object... params) throws SQLException, ClassNotFoundException {
		return executeUpdate(sql, params);
	}

//	Execute select Query and return single result
	protected static Map<String, Object> queryFirst(String sql, Object... params)
			throws SQLException, ClassNotFoundException {
		List<Map<String, Object>> results = query(sql, params);
		return results.isEmpty() ? null : results.get(0);
	}

//	Execute select Query and return multiple results
	protected static List<Map<String, Object>> query(String sql, Object... params)
			throws SQLException, ClassNotFoundException {
		List<Map<String, Object>> results = new ArrayList<>();

		try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

			setParameters(pstmt, params);
			ResultSet rs = pstmt.executeQuery();
			ResultSetMetaData metaData = rs.getMetaData();
			int columnCount = metaData.getColumnCount();

			while (rs.next()) {
				Map<String, Object> row = new HashMap<>();
				for (int i = 1; i <= columnCount; i++) {
					row.put(metaData.getColumnName(i), rs.getObject(i));
				}
				results.add(row);
			}
		}

		return results;
	}

//	Execute Stored Procedure with IN parameters
	protected static void executeStoredProcedure(String procedureName, Object... params)
			throws SQLException, ClassNotFoundException {
		String sql = buildStoredProcedureCall(procedureName, params.length);
		try (Connection conn = getConnection(); CallableStatement cstmt = conn.prepareCall(sql)) {

			setParameters(cstmt, params);
			cstmt.execute();
		}
	}

//	Execute Stored Procedure with IN and OUT parameters
	protected static Map<Integer, Object> executeStoredProcedureWithOutput(String procedureName,
			Map<Integer, Integer> outParams, Object... inParams) throws SQLException, ClassNotFoundException {
		String sql = buildStoredProcedureCall(procedureName, inParams.length + outParams.size());
		Map<Integer, Object> results = new HashMap<>();

		try (Connection conn = getConnection(); CallableStatement cstmt = conn.prepareCall(sql)) {
			setParameters(cstmt, inParams);

			for (Map.Entry<Integer, Integer> entry : outParams.entrySet()) {
				cstmt.registerOutParameter(entry.getKey(), entry.getKey());
			}

			cstmt.execute();

			for (Integer paramIndex : outParams.keySet()) {
				results.put(paramIndex, cstmt.getObject(paramIndex));
			}
		}

		return results;
	}

//	Execute Database Function
	protected static <T> T executeFunction(String functionName, Class<T> returnType, Object... params)
			throws SQLException, ClassNotFoundException {
		String sql = buildFunctionCall(functionName, params.length);
		System.out.println("SQL: " + sql);

		try (Connection conn = getConnection(); CallableStatement cstmt = conn.prepareCall(sql)) {

			cstmt.registerOutParameter(1, getSQLType(returnType));

			for (int i = 0; i < params.length; i++) {
				cstmt.setObject(i + 2, params[i]);
			}

			cstmt.execute();

			System.out.println(returnType.cast(cstmt.getObject(1)));

			return returnType.cast(cstmt.getObject(1));
		}
	}

//	Helper method to set parameters in PreparedStatement
	private static void setParameters(PreparedStatement pstmt, Object... params) throws SQLException {
		for (int i = 0; i < params.length; i++) {
			pstmt.setObject(i + 1, params[i]);
		}
	}

//	Helper method to build stored procedure call string
	private static String buildStoredProcedureCall(String procedureName, int paramCount) {
		StringBuilder sql = new StringBuilder("{call " + procedureName + "(");
		for (int i = 0; i < paramCount; i++) {
			sql.append(i == 0 ? "?" : ",?");
		}
		sql.append(")}");
		return sql.toString();
	}

//	Helper method to build function call string
	private static String buildFunctionCall(String functionName, int paramCount) {
		StringBuilder sql = new StringBuilder("{? = call " + functionName + "(");
		for (int i = 0; i < paramCount; i++) {
			sql.append(i == 0 ? '?' : ",?");
		}
		sql.append(")}");
		return sql.toString();
	}

//	Helper method to get SQL type from Java class
	private static int getSQLType(Class<?> type) {
		if (type == null) {
			return Types.OTHER;
		}

		return switch (type.getName()) {
		case "java.lang.String" -> Types.VARCHAR;
		case "java.lang.Integer" -> Types.INTEGER;
		case "java.lang.Long" -> Types.BIGINT;
		case "java.lang.Double" -> Types.DOUBLE;
		case "java.lang.Boolean" -> Types.BOOLEAN;
		case "java.util.Date" -> Types.DATE;
		case "java.sql.Timestamp" -> Types.TIMESTAMP;
		case "java.sql.Time" -> Types.TIME;
		case "java.math.BigDecimal" -> Types.DECIMAL;
		case "java.sql.Blob" -> Types.BLOB;
		case "java.sql.Clob" -> Types.CLOB;
		case "java.sql.Array" -> Types.ARRAY;
		case "java.util.UUID" -> Types.OTHER;
		default -> Types.OTHER;
		};
	}
}
