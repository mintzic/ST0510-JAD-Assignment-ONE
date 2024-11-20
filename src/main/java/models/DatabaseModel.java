package models;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.function.Function;

public abstract class DatabaseModel {
	private static final ConfigModel config = ConfigModel.getInstance();
	private static final String DATABASE_URL = config.getProperty("DATABASE_URL");

	protected static Connection getConnection() throws SQLException {
		return DriverManager.getConnection(DATABASE_URL);
	}

//	Execute Insert Query
	protected static int executeInsert(String sql, Object... params) throws SQLException {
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
	protected static boolean executeUpdate(String sql, Object... params) throws SQLException {
		try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

			setParameters(pstmt, params);
			return pstmt.executeUpdate() > 0;
		}
	}

//	Execute Delete Query
	protected static boolean executeDelete(String sql, Object... params) throws SQLException {
		return executeUpdate(sql, params);
	}

//	Execute select Query and return single result
	protected static <T> T querySingle(String sql, Function<ResultSet, T> mapper, Object... params)
			throws SQLException {
		try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {

			setParameters(pstmt, params);
			ResultSet rs = pstmt.executeQuery();

			if (rs.next()) {
				return mapper.apply(rs);
			}
		}

		return null;
	}

//	Execute select Query and return multiple results
	protected static <T> List<T> queryList(String sql, Function<ResultSet, T> mapper, Object... params)
			throws SQLException {
		List<T> resutls = new ArrayList<>();

		try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
			setParameters(pstmt, params);
			ResultSet rs = pstmt.executeQuery();

			while (rs.next()) {
				resutls.add(mapper.apply(rs));
			}
		}

		return resutls;
	}

//	Execute Stored Procedure with IN parameters
	protected static void executeStoredProcedure(String procedureName, Object... params) throws SQLException {
		String sql = buildStoredProcedureCall(procedureName, params.length);
		try (Connection conn = getConnection(); CallableStatement cstmt = conn.prepareCall(sql)) {

			setParameters(cstmt, params);
			cstmt.execute();
		}
	}

//	Execute Stored Procedure with IN and OUT parameters
	protected static Map<Integer, Object> executeStoredProcedureWithOutput(String procedureName,
			Map<Integer, Integer> outParams, Object... inParams) throws SQLException {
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
			throws SQLException {
		String sql = buildFunctionCall(functionName, params.length);

		try (Connection conn = getConnection(); CallableStatement cstmt = conn.prepareCall(sql)) {
			cstmt.registerOutParameter(1, getSQLType(returnType));

			for (int i = 0; i < params.length; i++) {
				cstmt.setObject(i + 2, params[i]);
			}

			cstmt.execute();
			return returnType.cast(cstmt.getObject(2));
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
