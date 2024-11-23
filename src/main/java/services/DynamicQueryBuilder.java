package services;

import java.sql.*;
import java.util.*;

/**
 * DynamicQueryBuilder provides utilities for dynamic SQL operations
 * including querying and deleting records with their relations
 */
public class DynamicQueryBuilder {
    private static final int MAX_JOIN_DEPTH = 3; // Prevent infinite recursive joins
    private static final boolean DEBUG = true; // Enable/disable debug logging

    /**
     * Builds and executes a dynamic query for a table and its relations
     * 
     * @param baseTable  The main table to query
     * @param conditions Optional WHERE conditions as key-value pairs
     * @param joinDepth  Maximum levels of joins to perform (default is 1)
     * @return List of result maps containing the query results
     */
    public static List<Map<String, Object>> queryWithRelations(String baseTable, Map<String, Object> conditions,
            int joinDepth) {
        if (joinDepth > MAX_JOIN_DEPTH) {
            joinDepth = MAX_JOIN_DEPTH;
        }

        try {
            // Get foreign key relationships
            List<ForeignKeyInfo> foreignKeys = getForeignKeyRelationships(baseTable, false); // outgoing relationships

            // Build the query
            QueryBuilder builder = new QueryBuilder(baseTable, foreignKeys, joinDepth);
            String sql = builder.buildQuery(conditions);

            if (DEBUG) {
                System.out.println("Generated SQL: " + sql);
            }

            // Execute the query with the conditions
            return Database.query(sql, builder.getParameters().toArray());

        } catch (SQLException e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * Overloaded method with default join depth of 1
     */
    public static List<Map<String, Object>> queryWithRelations(String baseTable, Map<String, Object> conditions) {
        return queryWithRelations(baseTable, conditions, 1);
    }

    /**
     * Overloaded method with no conditions
     */
    public static List<Map<String, Object>> queryWithRelations(String baseTable) {
        return queryWithRelations(baseTable, new HashMap<>(), 1);
    }

    /**
     * Class to hold foreign key relationship information
     */
    private static class ForeignKeyInfo {
        String table;
        String column;
        String referencedTable;
        String referencedColumn;

        ForeignKeyInfo(String table, String column, String referencedTable, String referencedColumn) {
            this.table = table;
            this.column = column;
            this.referencedTable = referencedTable;
            this.referencedColumn = referencedColumn;
        }
    }

    private static class ForeignKeyRule extends ForeignKeyInfo {
        String deleteRule;

        ForeignKeyRule(String table, String column, String referencedTable, String referencedColumn,
                String deleteRule) {
            super(table, column, referencedTable, referencedColumn);
            this.deleteRule = deleteRule;
        }
    }

    /**
     * Performs a cascading delete on a table and its dependent records
     * 
     * @param tableName  The table to delete from
     * @param conditions The WHERE conditions for the delete
     * @return true if the delete was successful
     */
    public static boolean deleteWithRelations(String tableName, Map<String, Object> conditions) {
        try {
            // Start a transaction
            Database.beginTransaction();

            try {
                // Get tables that have foreign keys to this table
                List<ForeignKeyRule> rules = getForeignKeyRules(tableName);

                // Build delete statements in correct order
                List<DeleteStatement> deleteStatements = buildDeleteStatements(tableName, conditions, rules);

                // Execute deletes in reverse order (children first, then parent)
                for (int i = deleteStatements.size() - 1; i >= 0; i--) {
                    DeleteStatement stmt = deleteStatements.get(i);
                    if (DEBUG) {
                        System.out.println("Executing delete: " + stmt.sql);
                        System.out.println("Parameters: " + stmt.parameters);
                    }
                    Database.executeInTransaction(stmt.sql, stmt.parameters.toArray());
                }

                // Commit transaction
                Database.commitTransaction();
                return true;

            } catch (Exception e) {
                // Rollback on error
                Database.rollbackTransaction();
                e.printStackTrace();
                return false;
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    private static List<DeleteStatement> buildDeleteStatements(
            String tableName,
            Map<String, Object> conditions,
            List<ForeignKeyRule> rules) throws SQLException {

        List<DeleteStatement> statements = new ArrayList<>();
        Set<String> processedTables = new HashSet<>();

        // Build the main delete statement
        DeleteStatement mainDelete = new DeleteStatement();
        mainDelete.sql = buildDeleteSQL(tableName, conditions);
        mainDelete.parameters.addAll(conditions.values());
        statements.add(mainDelete);
        processedTables.add(tableName.toLowerCase());

        // Handle dependent tables based on their delete rules
        for (ForeignKeyRule rule : rules) {
            if (processedTables.contains(rule.table.toLowerCase())) {
                continue;
            }

            switch (rule.deleteRule) {
                case "CASCADE":
                    // For CASCADE, we need to delete child records
                    DeleteStatement childDelete = new DeleteStatement();
                    childDelete.sql = "DELETE child FROM " + rule.table + " child " +
                            "INNER JOIN " + tableName + " parent " +
                            "ON child." + rule.column + " = parent." + rule.referencedColumn + " " +
                            "WHERE " + buildWhereClause(tableName, conditions);
                    childDelete.parameters.addAll(conditions.values());
                    statements.add(childDelete);
                    break;

                case "SET NULL":
                    // For SET NULL, we update the foreign key to NULL
                    DeleteStatement nullUpdate = new DeleteStatement();
                    nullUpdate.sql = "UPDATE " + rule.table + " child " +
                            "INNER JOIN " + tableName + " parent " +
                            "ON child." + rule.column + " = parent." + rule.referencedColumn + " " +
                            "SET child." + rule.column + " = NULL " +
                            "WHERE " + buildWhereClause(tableName, conditions);
                    nullUpdate.parameters.addAll(conditions.values());
                    statements.add(nullUpdate);
                    break;

                case "RESTRICT":
                case "NO ACTION":
                    // These will be handled by MySQL's foreign key constraints
                    break;
            }

            processedTables.add(rule.table.toLowerCase());
        }

        return statements;
    }

    private static String buildDeleteSQL(String tableName, Map<String, Object> conditions) {
        StringBuilder sql = new StringBuilder("DELETE FROM ").append(tableName);

        if (!conditions.isEmpty()) {
            sql.append(" WHERE ").append(buildWhereClause(tableName, conditions));
        }

        return sql.toString();
    }

    private static String buildWhereClause(String tableName, Map<String, Object> conditions) {
        List<String> whereClauses = new ArrayList<>();
        for (String key : conditions.keySet()) {
            whereClauses.add(tableName + "." + key + " = ?");
        }
        return String.join(" AND ", whereClauses);
    }

    private static class DeleteStatement {
        String sql;
        List<Object> parameters = new ArrayList<>();
    }

    /**
     * Get foreign key relationships for a table
     */
    private static List<ForeignKeyInfo> getForeignKeyRelationships(String tableName, boolean incoming)
            throws SQLException {
        List<ForeignKeyInfo> relationships = new ArrayList<>();

        String sql;
        if (incoming) {
            // Get tables that reference this table (for cascading delete)
            sql = """
                        SELECT
                            TABLE_NAME,
                            COLUMN_NAME,
                            REFERENCED_TABLE_NAME,
                            REFERENCED_COLUMN_NAME
                        FROM
                            INFORMATION_SCHEMA.KEY_COLUMN_USAGE
                        WHERE
                            REFERENCED_TABLE_SCHEMA = DATABASE()
                            AND REFERENCED_TABLE_NAME = ?
                            AND TABLE_NAME != REFERENCED_TABLE_NAME
                    """;
        } else {
            // Get tables that this table references (for joins)
            sql = """
                        SELECT
                            TABLE_NAME,
                            COLUMN_NAME,
                            REFERENCED_TABLE_NAME,
                            REFERENCED_COLUMN_NAME
                        FROM
                            INFORMATION_SCHEMA.KEY_COLUMN_USAGE
                        WHERE
                            REFERENCED_TABLE_SCHEMA = DATABASE()
                            AND TABLE_NAME = ?
                            AND REFERENCED_TABLE_NAME IS NOT NULL
                    """;
        }

        List<Map<String, Object>> results = Database.query(sql, tableName);

        for (Map<String, Object> row : results) {
            relationships.add(new ForeignKeyInfo(
                    (String) row.get("TABLE_NAME"),
                    (String) row.get("COLUMN_NAME"),
                    (String) row.get("REFERENCED_TABLE_NAME"),
                    (String) row.get("REFERENCED_COLUMN_NAME")));
        }

        return relationships;
    }

    /**
     * Get foreign key constraints with their delete rules
     */
    private static List<ForeignKeyRule> getForeignKeyRules(String tableName) throws SQLException {
        List<ForeignKeyRule> rules = new ArrayList<>();

        String sql = """
                    SELECT
                        i.TABLE_NAME,
                        i.COLUMN_NAME,
                        i.REFERENCED_TABLE_NAME,
                        i.REFERENCED_COLUMN_NAME,
                        r.DELETE_RULE
                    FROM
                        INFORMATION_SCHEMA.KEY_COLUMN_USAGE i
                        JOIN INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS r
                            ON i.CONSTRAINT_NAME = r.CONSTRAINT_NAME
                            AND i.TABLE_SCHEMA = r.CONSTRAINT_SCHEMA
                    WHERE
                        i.TABLE_SCHEMA = DATABASE()
                        AND i.REFERENCED_TABLE_NAME = ?
                """;

        List<Map<String, Object>> results = Database.query(sql, tableName);

        for (Map<String, Object> row : results) {
            rules.add(new ForeignKeyRule(
                    (String) row.get("TABLE_NAME"),
                    (String) row.get("COLUMN_NAME"),
                    (String) row.get("REFERENCED_TABLE_NAME"),
                    (String) row.get("REFERENCED_COLUMN_NAME"),
                    (String) row.get("DELETE_RULE")));
        }

        return rules;
    }

    /**
     * Helper class to build the dynamic SQL query
     */
    private static class QueryBuilder {
        private final String baseTable;
        private final List<ForeignKeyInfo> foreignKeys;
        private final int maxDepth;
        private final Set<String> joinedTables;
        private final List<Object> parameters;
        private int tableCounter;

        QueryBuilder(String baseTable, List<ForeignKeyInfo> foreignKeys, int maxDepth) {
            this.baseTable = baseTable;
            this.foreignKeys = foreignKeys;
            this.maxDepth = maxDepth;
            this.joinedTables = new HashSet<>();
            this.parameters = new ArrayList<>();
            this.tableCounter = 0;
        }

        String buildQuery(Map<String, Object> conditions) {
            StringBuilder sql = new StringBuilder();

            // Start SELECT clause
            sql.append("SELECT DISTINCT ");

            // Add base table columns
            String baseAlias = "t0";
            sql.append(baseAlias).append(".* ");

            // Build FROM clause
            sql.append("FROM ").append(baseTable).append(" ").append(baseAlias).append(" ");

            // Add LEFT JOINs recursively
            joinedTables.add(baseTable.toLowerCase());
            addJoins(sql, baseAlias, foreignKeys, 1);

            // Add WHERE clause if conditions exist
            if (!conditions.isEmpty()) {
                sql.append("WHERE ");
                List<String> whereConditions = new ArrayList<>();

                for (Map.Entry<String, Object> condition : conditions.entrySet()) {
                    whereConditions.add(baseAlias + "." + condition.getKey() + " = ?");
                    parameters.add(condition.getValue());
                }

                sql.append(String.join(" AND ", whereConditions));
            }

            return sql.toString();
        }

        private void addJoins(StringBuilder sql, String parentAlias, List<ForeignKeyInfo> keys, int depth) {
            if (depth > maxDepth)
                return;

            for (ForeignKeyInfo fk : keys) {
                // Skip if we've already joined this table
                if (joinedTables.contains(fk.referencedTable.toLowerCase()))
                    continue;

                tableCounter++;
                String alias = "t" + tableCounter;

                // Add LEFT JOIN
                sql.append("LEFT JOIN ")
                        .append(fk.referencedTable).append(" ").append(alias)
                        .append(" ON ").append(parentAlias).append(".").append(fk.column)
                        .append(" = ").append(alias).append(".").append(fk.referencedColumn)
                        .append(" ");

                joinedTables.add(fk.referencedTable.toLowerCase());

                // Recursively get foreign keys for the joined table
                try {
                    List<ForeignKeyInfo> nextKeys = getForeignKeyRelationships(fk.referencedTable, false);
                    addJoins(sql, alias, nextKeys, depth + 1);
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }

        List<Object> getParameters() {
            return parameters;
        }
    }
}