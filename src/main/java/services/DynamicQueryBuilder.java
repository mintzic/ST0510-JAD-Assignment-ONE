package services;

import java.sql.*;
import java.util.*;

/**
 * DynamicQueryBuilder provides utilities for dynamic SQL operations
 * including querying and deleting records with their relations.
 */
public class DynamicQueryBuilder {
    private static final int MAX_JOIN_DEPTH = 3;
    private static final boolean DEBUG = true;

    /**
     * Queries a table and its related tables through foreign key relationships
     * 
     * @param baseTable  The main table to query
     * @param conditions Optional WHERE conditions
     * @param joinDepth  Maximum levels of joins to perform
     * @return List of results with joined data
     */
    public static List<Map<String, Object>> queryWithRelations(String baseTable, Map<String, Object> conditions,
            int joinDepth) {
        try {
            joinDepth = Math.min(joinDepth, MAX_JOIN_DEPTH);

            // Get foreign key relationships
            List<ForeignKeyInfo> relations = getForeignKeyRelationships(baseTable);

            // Build query
            StringBuilder sql = new StringBuilder();
            List<Object> params = new ArrayList<>();
            buildSelectQuery(sql, params, baseTable, conditions, relations, joinDepth);

            if (DEBUG) {
                System.out.println("Generated SQL: " + sql);
                System.out.println("Parameters: " + params);
            }

            return Database.query(sql.toString(), params.toArray());

        } catch (SQLException e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    // Overloaded methods for convenience
    public static List<Map<String, Object>> queryWithRelations(String baseTable, Map<String, Object> conditions) {
        return queryWithRelations(baseTable, conditions, 1);
    }

    public static List<Map<String, Object>> queryWithRelations(String baseTable) {
        return queryWithRelations(baseTable, new HashMap<>(), 1);
    }

    /**
     * Deletes a record and its related records based on foreign key constraints
     * 
     * @param tableName  The table to delete from
     * @param conditions The WHERE conditions for identifying records to delete
     * @return true if deletion was successful
     */
    public static boolean deleteWithRelations(String tableName, Map<String, Object> conditions) {
        try {
            // Start transaction
            Database.beginTransaction();

            try {
                List<ForeignKeyRule> rules = getForeignKeyRules(tableName);

                if (DEBUG) {
                    System.out.println("Building delete statements for table: " + tableName);
                    System.out.println("Found " + rules.size() + " foreign key rules");
                    for (ForeignKeyRule rule : rules) {
                        System.out.println("Rule: " + rule.table + " -> " + rule.deleteRule);
                    }
                }

                // Process NO ACTION/RESTRICT tables first
                for (ForeignKeyRule rule : rules) {
                    if ("NO ACTION".equals(rule.deleteRule) || "RESTRICT".equals(rule.deleteRule)) {
                        String sql = String.format(
                                "DELETE FROM %s WHERE %s IN (SELECT %s FROM %s WHERE %s)",
                                rule.table,
                                rule.column,
                                rule.referencedColumn,
                                tableName,
                                buildWhereClause(conditions));
                        Database.executeInTransaction(sql, conditions.values().toArray());
                    }
                }

                // Process SET NULL tables
                for (ForeignKeyRule rule : rules) {
                    if ("SET NULL".equals(rule.deleteRule)) {
                        String sql = String.format(
                                "UPDATE %s SET %s = NULL WHERE %s IN (SELECT %s FROM %s WHERE %s)",
                                rule.table,
                                rule.column,
                                rule.column,
                                rule.referencedColumn,
                                tableName,
                                buildWhereClause(conditions));
                        Database.executeInTransaction(sql, conditions.values().toArray());
                    }
                }

                // Delete the main record (CASCADE handled automatically by DB)
                String sql = String.format("DELETE FROM %s WHERE %s", tableName, buildWhereClause(conditions));
                boolean success = Database.executeInTransaction(sql, conditions.values().toArray());

                if (DEBUG) {
                    System.out.println("Executing delete: " + sql);
                    System.out.println("Parameters: " + conditions.values());
                }

                // Commit if successful
                if (success) {
                    Database.commitTransaction();
                    return true;
                } else {
                    Database.rollbackTransaction();
                    return false;
                }

            } catch (Exception e) {
                Database.rollbackTransaction();
                throw e;
            }

        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    private static void buildSelectQuery(StringBuilder sql, List<Object> params,
            String baseTable, Map<String, Object> conditions,
            List<ForeignKeyInfo> relations, int joinDepth) {

        if (relations.isEmpty()) {
            // If no relations, do a simple query
            sql.append("SELECT * FROM ").append(baseTable);
            if (!conditions.isEmpty()) {
                sql.append(" WHERE ").append(buildWhereClause(conditions));
                params.addAll(conditions.values());
            }
            return;
        }

        Map<String, String> tableAliases = new HashMap<>();
        Set<String> processedTables = new HashSet<>();
        int aliasCounter = 0;

        // Start with base table
        String baseAlias = "t" + aliasCounter++;
        tableAliases.put(baseTable.toLowerCase(), baseAlias);

        // SELECT clause
        sql.append("SELECT DISTINCT ").append(baseAlias).append(".*");

        // FROM clause
        sql.append(" FROM ").append(baseTable).append(" ").append(baseAlias);

        // Process joins recursively
        processJoins(sql, relations, tableAliases, baseAlias, processedTables, aliasCounter, joinDepth);

        // WHERE clause
        if (!conditions.isEmpty()) {
            sql.append(" WHERE ");
            buildWhereClauseWithParams(sql, params, conditions, baseAlias);
        }
    }

    private static void processJoins(StringBuilder sql, List<ForeignKeyInfo> relations,
            Map<String, String> tableAliases, String parentAlias,
            Set<String> processedTables, int aliasCounter, int depth) {

        if (depth <= 0)
            return;

        for (ForeignKeyInfo fk : relations) {
            String refTable = fk.referencedTable.toLowerCase();

            // Only process if we haven't joined this table yet
            if (!processedTables.contains(refTable)) {
                String alias = "t" + aliasCounter++;
                tableAliases.put(refTable, alias);
                processedTables.add(refTable);

                // Add JOIN clause
                sql.append(" LEFT JOIN ")
                        .append(fk.referencedTable).append(" ").append(alias)
                        .append(" ON ").append(parentAlias).append(".").append(fk.column)
                        .append(" = ").append(alias).append(".").append(fk.referencedColumn);

                // Add columns from joined table
                sql.append(" ");

                // Get next level relations if within depth limit
                try {
                    if (depth > 1) {
                        List<ForeignKeyInfo> nextRelations = getForeignKeyRelationships(fk.referencedTable);
                        processJoins(sql, nextRelations, tableAliases, alias, processedTables, aliasCounter, depth - 1);
                    }
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }

    private static List<ForeignKeyInfo> getForeignKeyRelationships(String tableName) throws SQLException {
        String sql = """
                    SELECT
                        TABLE_NAME,
                        COLUMN_NAME,
                        REFERENCED_TABLE_NAME,
                        REFERENCED_COLUMN_NAME
                    FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
                    WHERE TABLE_SCHEMA = DATABASE()
                        AND TABLE_NAME = ?
                        AND REFERENCED_TABLE_NAME IS NOT NULL
                """;

        List<Map<String, Object>> results = Database.query(sql, tableName);
        List<ForeignKeyInfo> relations = new ArrayList<>();

        for (Map<String, Object> row : results) {
            relations.add(new ForeignKeyInfo(
                    (String) row.get("TABLE_NAME"),
                    (String) row.get("COLUMN_NAME"),
                    (String) row.get("REFERENCED_TABLE_NAME"),
                    (String) row.get("REFERENCED_COLUMN_NAME")));
        }

        return relations;
    }

    private static List<ForeignKeyRule> getForeignKeyRules(String tableName) throws SQLException {
        String sql = """
                    SELECT
                        k.TABLE_NAME,
                        k.COLUMN_NAME,
                        k.REFERENCED_TABLE_NAME,
                        k.REFERENCED_COLUMN_NAME,
                        r.DELETE_RULE
                    FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE k
                    JOIN INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS r
                        ON k.CONSTRAINT_NAME = r.CONSTRAINT_NAME
                        AND k.TABLE_SCHEMA = r.CONSTRAINT_SCHEMA
                    WHERE k.TABLE_SCHEMA = DATABASE()
                        AND k.REFERENCED_TABLE_NAME = ?
                """;

        List<Map<String, Object>> results = Database.query(sql, tableName);
        List<ForeignKeyRule> rules = new ArrayList<>();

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

    private static String buildWhereClause(Map<String, Object> conditions) {
        List<String> clauses = new ArrayList<>();
        for (String key : conditions.keySet()) {
            clauses.add(key + " = ?");
        }
        return String.join(" AND ", clauses);
    }

    private static void buildWhereClauseWithParams(StringBuilder sql, List<Object> params,
            Map<String, Object> conditions, String tableAlias) {
        List<String> clauses = new ArrayList<>();
        for (Map.Entry<String, Object> entry : conditions.entrySet()) {
            clauses.add(tableAlias + "." + entry.getKey() + " = ?");
            params.add(entry.getValue());
        }
        sql.append(String.join(" AND ", clauses));
    }

    private static class ForeignKeyInfo {
        final String table;
        final String column;
        final String referencedTable;
        final String referencedColumn;

        ForeignKeyInfo(String table, String column, String referencedTable, String referencedColumn) {
            this.table = table;
            this.column = column;
            this.referencedTable = referencedTable;
            this.referencedColumn = referencedColumn;
        }
    }

    private static class ForeignKeyRule extends ForeignKeyInfo {
        final String deleteRule;

        ForeignKeyRule(String table, String column, String referencedTable,
                String referencedColumn, String deleteRule) {
            super(table, column, referencedTable, referencedColumn);
            this.deleteRule = deleteRule;
        }
    }
}