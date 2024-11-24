package services;

import java.sql.*;
import java.util.*;

public class Database {
	private static final Config config = Config.getInstance();
	private static final String DATABASE_URL = config.getProperty("DATABASE_URL");
	private static final int MAX_POOL_SIZE = 10;
	private static final ThreadLocal<Connection> currentTransaction = new ThreadLocal<>();

	// Connection pool
	private static final Queue<Connection> connectionPool = new LinkedList<>();
	private static int activeConnections = 0;

	static {
		try {
			Class.forName("com.mysql.cj.jdbc.Driver");
		} catch (ClassNotFoundException e) {
			throw new RuntimeException("MySQL Driver not found", e);
		}
	}

	public static void resetAutoIncrement(String tableName) {
		Connection conn = null;
		try {
			conn = getConnection();

			// First get the primary key column name
			String getPkSql = """
					SELECT COLUMN_NAME
					FROM information_schema.KEY_COLUMN_USAGE
					WHERE TABLE_SCHEMA = DATABASE()
					AND TABLE_NAME = ?
					AND CONSTRAINT_NAME = 'PRIMARY'
					""";

			String pkColumn = "";
			try (PreparedStatement pkStmt = conn.prepareStatement(getPkSql)) {
				pkStmt.setString(1, tableName);
				ResultSet pkRs = pkStmt.executeQuery();
				if (pkRs.next()) {
					pkColumn = pkRs.getString("COLUMN_NAME");
				} else {
					// If no primary key found, exit
					return;
				}
			}

			// Check current AUTO_INCREMENT value
			String checkGapsSql = """
					SELECT AUTO_INCREMENT
					FROM information_schema.TABLES
					WHERE TABLE_SCHEMA = DATABASE()
					AND TABLE_NAME = ?
					""";

			try (PreparedStatement checkStmt = conn.prepareStatement(checkGapsSql)) {
				checkStmt.setString(1, tableName);
				ResultSet checkRs = checkStmt.executeQuery();

				if (checkRs.next()) {
					long currentAutoIncrement = checkRs.getLong("AUTO_INCREMENT");

					// Get max ID + 1 using the correct primary key column
					String maxIdSql = "SELECT COALESCE(MAX(" + pkColumn + "), 0) + 1 AS next_id FROM " + tableName;
					try (PreparedStatement maxStmt = conn.prepareStatement(maxIdSql)) {
						ResultSet maxRs = maxStmt.executeQuery();
						if (maxRs.next()) {
							long nextId = maxRs.getLong("next_id");

							// Only reset if current auto_increment is not equal to max_id + 1
							if (currentAutoIncrement != nextId) {
								String resetSql = "ALTER TABLE " + tableName + " AUTO_INCREMENT = " + nextId;
								try (PreparedStatement resetStmt = conn.prepareStatement(resetSql)) {
									resetStmt.executeUpdate();
								}
							}
						}
					}
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			releaseConnection(conn);
		}
	}

	// Transaction Management
	public static Connection beginTransaction() throws SQLException {
		Connection conn = currentTransaction.get();
		if (conn == null || conn.isClosed()) {
			conn = getConnection();
			conn.setAutoCommit(false);
			currentTransaction.set(conn);
		}
		return conn;
	}

	public static void commitTransaction() throws SQLException {
		Connection conn = currentTransaction.get();
		if (conn != null) {
			try {
				conn.commit();
			} finally {
				cleanupTransaction(conn);
			}
		}
	}

	public static void rollbackTransaction() throws SQLException {
		Connection conn = currentTransaction.get();
		if (conn != null) {
			try {
				conn.rollback();
			} finally {
				cleanupTransaction(conn);
			}
		}
	}

	private static void cleanupTransaction(Connection conn) throws SQLException {
		try {
			conn.setAutoCommit(true);
			releaseConnection(conn);
		} finally {
			currentTransaction.remove();
		}
	}

	// Transactional Operations
	public static boolean executeInTransaction(String sql, Object... params) throws SQLException {
		Connection conn = currentTransaction.get();
		if (conn == null) {
			throw new SQLException("No active transaction");
		}

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			setParameters(pstmt, params);
			return pstmt.executeUpdate() > 0;
		}
	}
	
	public static Integer insertInTransaction(String sql, Object... params) throws SQLException {
		Connection conn = currentTransaction.get();
		if (conn == null) {
			throw new SQLException("No active transaction");
		}

		try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
			setParameters(pstmt, params);
			int affectedRows = pstmt.executeUpdate();

			if (affectedRows > 0) {
				ResultSet rs = pstmt.getGeneratedKeys();
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		}
		return null;
	}

	public static Integer insertInTransaction(String sql, Object... params) throws SQLException {
		Connection conn = currentTransaction.get();
		if (conn == null) {
			throw new SQLException("No active transaction");
		}

		try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
			setParameters(pstmt, params);
			int affectedRows = pstmt.executeUpdate();

			if (affectedRows > 0) {
				ResultSet rs = pstmt.getGeneratedKeys();
				if (rs.next()) {
					return rs.getInt(1);
				}
			}
		}
		return null;
	}

	public static Map<String, Object> queryOneInTransaction(String sql, Object... params) throws SQLException {
		List<Map<String, Object>> results = queryInTransaction(sql, params);
		return results.isEmpty() ? null : results.get(0);
	}

	public static List<Map<String, Object>> queryInTransaction(String sql, Object... params) throws SQLException {
		Connection conn = currentTransaction.get();
		if (conn == null) {
			throw new SQLException("No active transaction");
		}

		try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
			setParameters(pstmt, params);
			ResultSet rs = pstmt.executeQuery();
			return mapResultSet(rs);
		}
	}

	// Basic Connection Management
	private static synchronized Connection getConnection() throws SQLException {
		Connection conn = connectionPool.poll();
		try {
			if (conn == null || conn.isClosed()) {
				if (activeConnections < MAX_POOL_SIZE) {
					conn = DriverManager.getConnection(DATABASE_URL);
					activeConnections++;
				} else {
					throw new SQLException("Maximum pool size reached");
				}
			}
		} catch (SQLException e) {
			if (conn != null) {
				activeConnections--;
			}
			throw e;
		}
		return conn;
	}

	private static void releaseConnection(Connection conn) {
		if (conn != null) {
			connectionPool.offer(conn);
		}
	}

	// Basic CRUD Operations
	public static Map<String, Object> queryOne(String sql, Object... params) {
		List<Map<String, Object>> results = query(sql, params);
		return results.isEmpty() ? null : results.get(0);
	}

	public static List<Map<String, Object>> query(String sql, Object... params) {
		List<Map<String, Object>> results = new ArrayList<>();
		Connection conn = null;

		try {
			conn = getConnection();
			try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
				setParameters(pstmt, params);
				ResultSet rs = pstmt.executeQuery();
				results = mapResultSet(rs);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			releaseConnection(conn);
		}

		return results;
	}

	public static int insert(String sql, Object... params) {
		Connection conn = null;
		try {
			conn = getConnection();
			try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
				setParameters(pstmt, params);
				int affectedRows = pstmt.executeUpdate();

				if (affectedRows > 0) {
					ResultSet rs = pstmt.getGeneratedKeys();
					if (rs.next()) {
						return rs.getInt(1);
					}
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			releaseConnection(conn);
		}
		return -1;
	}

	public static boolean update(String sql, Object... params) {
		Connection conn = null;
		try {
			conn = getConnection();
			try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
				setParameters(pstmt, params);
				return pstmt.executeUpdate() > 0;
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			releaseConnection(conn);
		}
		return false;
	}

	public static Integer updateWithOutput(String sql, Object... params) {
		Connection conn = null;
		try {
			conn = getConnection();
			try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
				setParameters(pstmt, params);
				return pstmt.executeUpdate();
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			releaseConnection(conn);
		}
		return null;
	}

	public static boolean delete(String sql, Object... params) {
		return update(sql, params);
	}

	// Stored Procedure Operations
	public static boolean executeStoredProcedure(String procedureName, Object... params) {
		Connection conn = null;
		try {
			conn = getConnection();
			String sql = buildStoredProcedureCall(procedureName, params.length);
			try (CallableStatement cstmt = conn.prepareCall(sql)) {
				setParameters(cstmt, params);
				return cstmt.execute();
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			releaseConnection(conn);
		}
		return false;
	}

	public static Map<Integer, Object> executeStoredProcedureWithOutput(String procedureName,
			Map<Integer, Integer> outParams, Object... inParams) {

		Connection conn = null;
		Map<Integer, Object> results = new HashMap<>();

		try {
			conn = getConnection();
			String sql = buildStoredProcedureCall(procedureName, inParams.length + outParams.size());

			try (CallableStatement cstmt = conn.prepareCall(sql)) {
				// Set input parameters
				setParameters(cstmt, inParams);

				// Register output parameters
				for (Map.Entry<Integer, Integer> entry : outParams.entrySet()) {
					cstmt.registerOutParameter(entry.getKey(), entry.getValue());
				}

				cstmt.execute();

				// Get output parameters
				for (Integer paramIndex : outParams.keySet()) {
					results.put(paramIndex, cstmt.getObject(paramIndex));
				}
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			releaseConnection(conn);
		}

		return results;
	}

	// Database Function Operations
	public static <T> T executeFunction(String functionName, Class<T> returnType, Object... params) {
		Connection conn = null;
		try {
			conn = getConnection();
			String sql = buildFunctionCall(functionName, params.length);

			try (CallableStatement cstmt = conn.prepareCall(sql)) {
				cstmt.registerOutParameter(1, getSQLType(returnType));

				// Set function parameters starting from index 2
				for (int i = 0; i < params.length; i++) {
					cstmt.setObject(i + 2, params[i]);
				}

				cstmt.execute();
				return returnType.cast(cstmt.getObject(1));
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			releaseConnection(conn);
		}
		return null;
	}

	// Helper Methods
	private static void setParameters(PreparedStatement pstmt, Object... params) throws SQLException {
		for (int i = 0; i < params.length; i++) {
			pstmt.setObject(i + 1, params[i]);
		}
	}

	private static List<Map<String, Object>> mapResultSet(ResultSet rs) throws SQLException {
		List<Map<String, Object>> results = new ArrayList<>();
		ResultSetMetaData metaData = rs.getMetaData();
		int columnCount = metaData.getColumnCount();

		while (rs.next()) {
			Map<String, Object> row = new HashMap<>();
			for (int i = 1; i <= columnCount; i++) {
				row.put(metaData.getColumnName(i), rs.getObject(i));
			}
			results.add(row);
		}

		return results;
	}

	private static String buildStoredProcedureCall(String procedureName, int paramCount) {
		StringBuilder sql = new StringBuilder("{call " + procedureName + "(");
		for (int i = 0; i < paramCount; i++) {
			sql.append(i == 0 ? "?" : ",?");
		}
		sql.append(")}");
		return sql.toString();
	}

	private static String buildFunctionCall(String functionName, int paramCount) {
		StringBuilder sql = new StringBuilder("{? = call " + functionName + "(");
		for (int i = 0; i < paramCount; i++) {
			sql.append(i == 0 ? "?" : ",?");
		}
		sql.append(")}");
		return sql.toString();
	}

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
			case "java.time.LocalDateTime" -> Types.TIMESTAMP;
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