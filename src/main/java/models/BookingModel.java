package models;

import java.sql.*;
import java.sql.Date;
import java.util.*;

import services.Database;

public class BookingModel {
    private int bookingId;
    private int userId;
    private int serviceId;
    private String bookingDate;
    private String bookingTime;
    private String frequency;
    private String propertyType;
    private int hours;
    private double basePrice;
    private double additionalPrice;
    private double totalPrice;
    private int statusId;

    // Constructor
    public BookingModel() {
    }

    // Getters and Setters...
    // [Standard getters and setters for all fields]
    public int getBookingId() {
        return bookingId;
    }

    public void setBookingId(int bookingId) {
        this.bookingId = bookingId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public int getServiceId() {
        return serviceId;
    }

    public void setServiceId(int serviceId) {
        this.serviceId = serviceId;
    }

    public String getBookingDate() {
        return bookingDate;
    }

    public void setBookingDate(String bookingDate) {
        this.bookingDate = bookingDate;
    }

    public String getBookingTime() {
        return bookingTime;
    }

    public void setBookingTime(String bookingTime) {
        this.bookingTime = bookingTime;
    }

    public String getFrequency() {
        return frequency;
    }

    public void setFrequency(String frequency) {
        this.frequency = frequency;
    }

    public String getPropertyType() {
        return propertyType;
    }

    public void setPropertyType(String propertyType) {
        this.propertyType = propertyType;
    }

    public int getHours() {
        return hours;
    }

    public void setHours(int hours) {
        this.hours = hours;
    }

    public double getBasePrice() {
        return basePrice;
    }

    public void setBasePrice(double basePrice) {
        this.basePrice = basePrice;
    }

    public double getAdditionalPrice() {
        return additionalPrice;
    }

    public void setAdditionalPrice(double additionalPrice) {
        this.additionalPrice = additionalPrice;
    }

    public double getTotalPrice() {
        return totalPrice;
    }

    public void setTotalPrice(double totalPrice) {
        this.totalPrice = totalPrice;
    }

    public int getStatusId() {
        return statusId;
    }

    public void setStatusId(int statusId) {
        this.statusId = statusId;
    }

    /**
     * Add service to cart
     * 
     * @return boolean indicating success
     */

    /**
     * Get recommended services based on cart items
     */
    public static List<Map<String, Object>> getRecommendedServices(int userId) {
        try {
            String sql = "SELECT DISTINCT s.service_id, s.name, s.description, s.rate, s.category_id "
                    + "FROM service s " + "JOIN service s2 ON s.category_id = s2.category_id "
                    + "JOIN booking_detail bd2 ON s2.service_id = bd2.service_id "
                    + "JOIN booking b ON bd2.booking_id = b.booking_id "
                    + "JOIN profile p ON b.profile_id = p.profile_id " + "WHERE p.user_id = ? "
                    + "AND b.status_id = (SELECT status_id FROM status WHERE status_name = 'In Cart') "
                    + "AND s.service_id NOT IN ( " + "    SELECT s3.service_id " + "    FROM service s3 "
                    + "    JOIN booking_detail bd3 ON s3.service_id = bd3.service_id "
                    + "    JOIN booking b3 ON bd3.booking_id = b3.booking_id "
                    + "    JOIN profile p3 ON b3.profile_id = p3.profile_id " + "    WHERE p3.user_id = ? "
                    + "    AND b3.status_id = (SELECT status_id FROM status WHERE status_name = 'In Cart') " + ") "
                    + "AND s.status_id = (SELECT status_id FROM status WHERE status_name = 'Active') " + "LIMIT 3";

            return Database.query(sql, userId, userId);
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * Calculate discounts based on cart total
     */
    public static double calculateDiscount(List<Map<String, Object>> cartItems) {
        double total = cartItems.stream().mapToDouble(item -> ((Number) item.get("total_price")).doubleValue()).sum();

        // Example discount tiers
        if (total >= 500) {
            return 0.15; // 15% off for $500+
        } else if (total >= 300) {
            return 0.10; // 10% off for $300+
        } else if (total >= 200) {
            return 0.05; // 5% off for $200+
        }
        return 0.0;
    }

    /**
     * Update cart item quantity/hours
     */
    public static boolean updateCartItem(int bookingId, int userId, int hours, double totalPrice) {
        try {
            String sql = "UPDATE booking SET hours = ?, total_price = ? "
                    + "WHERE booking_id = ? AND user_id = ? AND status_id = ?";
            int cartStatusId = new StatusModel().getByName("In_Cart");
            return executeUpdate(sql, hours, totalPrice, bookingId, userId, cartStatusId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Convert cart items to confirmed bookings
     */
    public static boolean confirmBookings(int userId) {
        try {
            String sql = "UPDATE booking SET status_id = ? WHERE user_id = ? AND status_id = ?";
            int cartStatusId = new StatusModel().getByName("In_Cart");
            int confirmedStatusId = new StatusModel().getByName("Confirmed");
            return executeUpdate(sql, confirmedStatusId, userId, cartStatusId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    // Add to cart function
    public static boolean addToCart(int userId, int serviceId, String plan, Date date, Time time, int hours,
            int categoryId) {
        try {
            String procName = "add_to_cart";
            Map<Integer, Integer> outParams = new HashMap<>();
            outParams.put(8, Types.BOOLEAN);

            System.out.println("Input Parameters:");
            System.out.println("User ID: " + userId);
            System.out.println("Service ID: " + serviceId);
            System.out.println("Plan: " + plan);
            System.out.println("Date: " + date);
            System.out.println("Time: " + time);
            System.out.println("Hours: " + hours);
            System.out.println("Category ID: " + categoryId);

            // Execute stored procedure
            Map<Integer, Object> results = Database.executeStoredProcedureWithOutput(procName, outParams, userId,
                    serviceId, plan, date, time, hours, categoryId);

            // Check result
            boolean success = (Boolean) results.get(8);
            System.out.println("Stored Procedure Success: " + success);
            return success;

        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // Add to cart function
    public static boolean bookService(int userId, int serviceId, String plan, Date date, Time time, int hours,
            int categoryId) {
        try {
            String procName = "book_service";
            Map<Integer, Integer> outParams = new HashMap<>();
            outParams.put(8, Types.BOOLEAN);

            System.out.println("Input Parameters:");
            System.out.println("User ID: " + userId);
            System.out.println("Service ID: " + serviceId);
            System.out.println("Plan: " + plan);
            System.out.println("Date: " + date);
            System.out.println("Time: " + time);
            System.out.println("Hours: " + hours);
            System.out.println("Category ID: " + categoryId);

            // Execute stored procedure
            Map<Integer, Object> results = Database.executeStoredProcedureWithOutput(procName, outParams, userId,
                    serviceId, plan, date, time, hours, categoryId);

            // Check result
            boolean success = (Boolean) results.get(8);
            System.out.println("Stored Procedure Success: " + success);
            return success;

        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // Remove from cart function
    public static boolean removeFromCart(int bookingId, int userId) {
        try {
            // First verify this booking belongs to the user and is In_Cart
            String checkSql = "SELECT COUNT(*) as count FROM booking "
                    + "WHERE booking_id = ? AND user_id = ? AND status_id = ?";

            StatusModel statusModel = new StatusModel();
            int cartStatusId = statusModel.getByName("In_Cart");

            Map<String, Object> result = queryFirst(checkSql, bookingId, userId, cartStatusId);

            if (result == null || ((Number) result.get("count")).intValue() == 0) {
                return false;
            }

            // If verified, proceed with deletion
            String sql = "DELETE FROM booking WHERE booking_id = ? AND user_id = ? AND status_id = ?";
            return executeDelete(sql, bookingId, userId, cartStatusId);

        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return false;
    }

    public static List<Map<String, Object>> getCartItems(int userId) {
        try {
            String sql = "SELECT b.booking_id, b.booking_reference, b.created_at, "
                    + "       bd.quantity, bd.hour, bd.service_date, bd.special_requests, "
                    + "       s.service_id, s.name as service_name, s.description, s.rate, "
                    + "       sp.plan_name, sp.rate_modifier, "
                    + "       (s.rate * bd.hour * sp.rate_modifier) as total_price " + "FROM booking b "
                    + "JOIN profile p ON b.profile_id = p.profile_id "
                    + "JOIN booking_detail bd ON b.booking_id = bd.booking_id "
                    + "JOIN service s ON bd.service_id = s.service_id "
                    + "JOIN service_plan sp ON bd.plan_id = sp.plan_id " + "WHERE p.user_id = ? "
                    + "AND b.status_id = (SELECT status_id FROM status WHERE LOWER(status_name) = LOWER('In_Cart')) "
                    + "ORDER BY b.created_at DESC";

            List<Map<String, Object>> cartItems = Database.query(sql, userId);

            // Debug logging
            System.out.println("Cart Items Query: " + sql);
            System.out.println("User ID: " + userId);
            System.out.println("Number of items found: " + cartItems.size());

            return cartItems;
        } catch (Exception e) {
            System.out.println("Error in getCartItems: " + e.getMessage());
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    // Calculate cart total
    public static double getCartTotal(int userId) {
        try {
            String sql = "SELECT SUM(total_price) as total FROM booking " + "WHERE user_id = ? AND status_id = ?";

            StatusModel statusModel = new StatusModel();
            int cartStatusId = statusModel.getByName("In_Cart");

            Map<String, Object> result = queryFirst(sql, userId, cartStatusId);

            if (result != null && result.get("total") != null) {
                return ((Number) result.get("total")).doubleValue();
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return 0.0;
    }

    /**
     * Get all bookings for a user's profile with detailed information
     */
    public static List<Map<String, Object>> getAllBookings(int userId) {
        try {
            int profileId = UserModel.getProfileId(userId);
            String sql = "SELECT b.*, bd.service_date, bd.hour as hours, " + "s.name as service_name, s.service_id, "
                    + "st.status_name, st.status_id, " + "bd.special_requests, sp.plan_name, "
                    + "(s.rate * bd.hour * sp.rate_modifier) as total_price " + "FROM booking b "
                    + "JOIN booking_detail bd ON b.booking_id = bd.booking_id "
                    + "JOIN service s ON bd.service_id = s.service_id "
                    + "JOIN service_plan sp ON bd.plan_id = sp.plan_id "
                    + "JOIN status st ON b.status_id = st.status_id " + "WHERE b.profile_id = ? " +
                    // Removed the In_Cart exclusion
                    "ORDER BY bd.service_date DESC";

            return Database.query(sql, profileId);
        } catch (Exception e) {
            System.err.println("Error executing getAllBookings query:");
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * Check if a booking is completed based on its status
     */
    public static boolean isCompletedBooking(String statusName) {
        return statusName.equalsIgnoreCase("Completed") || statusName.equalsIgnoreCase("Cancelled");
    }

    /**
     * Cancel a booking
     */
    public static boolean cancelBooking(int bookingId, int userId) {
        try {
            String sql = "UPDATE booking SET status_id = ? WHERE booking_id = ? AND user_id = ?";
            int cancelledStatusId = new StatusModel().getByName("Cancelled");
            return executeUpdate(sql, cancelledStatusId, bookingId, userId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Update booking date and time
     */
    public static boolean rescheduleBooking(int bookingId, int userId, String newDate, String newTime) {
        try {
            String sql = "UPDATE booking SET booking_date = ?, booking_time = ? "
                    + "WHERE booking_id = ? AND user_id = ? AND status_id NOT IN "
                    + "(SELECT status_id FROM status WHERE status_name IN ('Cancelled', 'Completed'))";
            return executeUpdate(sql, newDate, newTime, bookingId, userId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }

    public static List<Map<String, Object>> getPaginatedBookings(int page, int pageSize, String statusFilter,
            String searchTerm) {
        try {
            StringBuilder sql = new StringBuilder();
            List<Object> params = new ArrayList<>();

            sql.append("SELECT b.*, bd.service_date, bd.hour as hours, ")
                    .append("s.name as service_name, s.service_id, ").append("st.status_name, st.status_id, ")
                    .append("bd.special_requests, sp.plan_name, ")
                    .append("(s.rate * bd.hour * sp.rate_modifier) as total_price ").append("FROM booking b ")
                    .append("JOIN booking_detail bd ON b.booking_id = bd.booking_id ")
                    .append("JOIN service s ON bd.service_id = s.service_id ")
                    .append("JOIN service_plan sp ON bd.plan_id = sp.plan_id ")
                    .append("JOIN status st ON b.status_id = st.status_id ");

            if (statusFilter != null && !statusFilter.equals("all")) {
                sql.append("AND st.status_name = ? ");
                params.add(statusFilter);
            }

            if (searchTerm != null && !searchTerm.isEmpty()) {
                sql.append("AND (s.name LIKE ? OR b.booking_reference LIKE ?) ");
                params.add("%" + searchTerm + "%");
                params.add("%" + searchTerm + "%");
            }

            sql.append("ORDER BY bd.service_date DESC ").append("LIMIT ? OFFSET ?");

            params.add(pageSize);
            params.add((page - 1) * pageSize);

            return Database.query(sql.toString(), params.toArray());
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    public static int getTotalBookingsCount(String statusFilter, String searchTerm) {
        try {
            StringBuilder sql = new StringBuilder();
            List<Object> params = new ArrayList<>();

            sql.append("SELECT COUNT(*) as total FROM booking b ")
                    .append("JOIN booking_detail bd ON b.booking_id = bd.booking_id ")
                    .append("JOIN service s ON bd.service_id = s.service_id ")
                    .append("JOIN status st ON b.status_id = st.status_id ");

            if (statusFilter != null && !statusFilter.equals("all")) {
                sql.append("AND st.status_name = ? ");
                params.add(statusFilter);
            }

            if (searchTerm != null && !searchTerm.isEmpty()) {
                sql.append("AND (s.name LIKE ? OR b.booking_reference LIKE ?) ");
                params.add("%" + searchTerm + "%");
                params.add("%" + searchTerm + "%");
            }

            Map<String, Object> result = Database.queryOne(sql.toString(), params.toArray());
            return result != null ? ((Number) result.get("total")).intValue() : 0;
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }

    public static List<Map<String, Object>> getBookingDetails(int bookingId) {
        try {
            String sql = """
                    SELECT b.*, bd.service_date, bd.hour as hours,
                           s.name as service_name, s.description,
                           st.status_name, sp.plan_name,
                           p.first_name, p.last_name,
                           a.address_line1, a.address_line2, a.postal_code, a.city,
                           c.contact_value as phone,
                           (s.rate * bd.hour * sp.rate_modifier) as total_price
                    FROM booking b
                    JOIN booking_detail bd ON b.booking_id = bd.booking_id
                    JOIN service s ON bd.service_id = s.service_id
                    JOIN service_plan sp ON bd.plan_id = sp.plan_id
                    JOIN status st ON b.status_id = st.status_id
                    JOIN profile p ON b.profile_id = p.profile_id
                    LEFT JOIN address a ON p.profile_id = a.profile_id AND a.is_primary = true
                    LEFT JOIN contact c ON p.profile_id = c.profile_id
                        AND c.contact_type_id = (
                            SELECT content_type_id
                            FROM content_type
                            WHERE content_type_name = 'Phone'
                            LIMIT 1
                        )
                    WHERE b.booking_id = ?
                    """;

            return Database.query(sql, bookingId);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

}