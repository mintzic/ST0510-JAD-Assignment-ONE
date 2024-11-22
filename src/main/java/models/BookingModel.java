package models;

import java.sql.*;
import java.util.*;

public class BookingModel extends DatabaseModel {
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
    public BookingModel() {}
    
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
     * @return boolean indicating success
     */
	
//    public boolean addToCart() {
//        try {
//            StatusModel statusModel = new StatusModel();
//            int cartStatusId = statusModel.getByName("In_Cart");
//            
//            String sql = "INSERT INTO booking (user_id, service_id, booking_date, booking_time, " +
//                        "frequency, property_type, hours, base_price, additional_price, total_price, status_id) " +
//                        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
//            
//            int id = executeInsert(sql, userId, serviceId, bookingDate, bookingTime, 
//                                 frequency, propertyType, hours, basePrice, additionalPrice, 
//                                 totalPrice, cartStatusId);
//            
//            if (id > 0) {
//                this.bookingId = id;
//                return true;
//            }
//        } catch (SQLException | ClassNotFoundException e) {
//            e.printStackTrace();
//        }
//        return false;
//    }

    /**
     * Get recommended services based on cart items
     */
    public static List<Map<String, Object>> getRecommendedServices(int userId) {
        try {
            String sql = "SELECT DISTINCT s.* FROM service s " +
                        "JOIN service s2 ON s.category_id = s2.category_id " +
                        "JOIN booking b ON s2.service_id = b.service_id " +
                        "WHERE b.user_id = ? AND b.status_id = ? " +
                        "AND s.service_id NOT IN (" +
                        "    SELECT service_id FROM booking " +
                        "    WHERE user_id = ? AND status_id = ?" +
                        ") LIMIT 3";
            
            int cartStatusId = new StatusModel().getByName("In_Cart");
            return query(sql, userId, cartStatusId, userId, cartStatusId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * Calculate discounts based on cart total
     */
    public static double calculateDiscount(List<Map<String, Object>> cartItems) {
        double total = cartItems.stream()
            .mapToDouble(item -> ((Number) item.get("total_price")).doubleValue())
            .sum();
        
        // Example discount tiers
        if (total >= 500) return 0.15;      // 15% off for $500+
        else if (total >= 300) return 0.10;  // 10% off for $300+
        else if (total >= 200) return 0.05;  // 5% off for $200+
        return 0.0;
    }

    /**
     * Update cart item quantity/hours
     */
    public static boolean updateCartItem(int bookingId, int userId, int hours, double totalPrice) {
        try {
            String sql = "UPDATE booking SET hours = ?, total_price = ? " +
                        "WHERE booking_id = ? AND user_id = ? AND status_id = ?";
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
    public boolean addToCart() {
        try {
            // Calculate prices if not set
            if (totalPrice == 0) {
                ServiceModel service = ServiceModel.getServiceById(serviceId);
                if (service != null) {
                    basePrice = service.getRate() * hours;
                    additionalPrice = 0; // Add any additional pricing logic here
                    totalPrice = basePrice + additionalPrice;
                } else {
                    return false;
                }
            }

            // Get "In_Cart" status ID
            StatusModel statusModel = new StatusModel();
            int cartStatusId = statusModel.getByName("In_Cart");

            String sql = "INSERT INTO booking (user_id, service_id, booking_date, booking_time, " +
                        "frequency, property_type, hours, base_price, additional_price, " +
                        "total_price, status_id, created_at) " +
                        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())";

            int id = executeInsert(sql, 
                userId, serviceId, bookingDate, bookingTime, frequency,
                propertyType, hours, basePrice, additionalPrice, totalPrice, cartStatusId);

            if (id > 0) {
                this.bookingId = id;
                return true;
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return false;
    }

    // Remove from cart function
    public static boolean removeFromCart(int bookingId, int userId) {
        try {
            // First verify this booking belongs to the user and is In_Cart
            String checkSql = "SELECT COUNT(*) as count FROM booking " +
                            "WHERE booking_id = ? AND user_id = ? AND status_id = ?";
            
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

    // Get cart items
    public static List<Map<String, Object>> getCartItems(int userId) {
        try {
            String sql = "SELECT b.*, s.name as service_name, s.description, s.rate " +
                        "FROM booking b " +
                        "JOIN service s ON b.service_id = s.service_id " +
                        "WHERE b.user_id = ? AND b.status_id = ? " +
                        "ORDER BY b.created_at DESC";
            
            StatusModel statusModel = new StatusModel();
            int cartStatusId = statusModel.getByName("In_Cart");
            
            return query(sql, userId, cartStatusId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    // Calculate cart total
    public static double getCartTotal(int userId) {
        try {
            String sql = "SELECT SUM(total_price) as total FROM booking " +
                        "WHERE user_id = ? AND status_id = ?";
            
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
     * Get upcoming bookings for a user
     */
    public static List<Map<String, Object>> getUpcomingBookings(int userId) {
        try {
            String sql = "SELECT b.*, s.name as service_name, st.status_name " +
                        "FROM booking b " +
                        "JOIN service s ON b.service_id = s.service_id " +
                        "JOIN status st ON b.status_id = st.status_id " +
                        "WHERE b.user_id = ? " +
                        "AND b.booking_date >= CURRENT_DATE " +
                        "AND b.status_id NOT IN (SELECT status_id FROM status WHERE status_name IN ('Cancelled', 'Completed', 'In Cart')) " +
                        "ORDER BY b.booking_date ASC, b.booking_time ASC";
                        
            return query(sql, userId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * Get past bookings for a user
     */
    public static List<Map<String, Object>> getPastBookings(int userId) {
        try {
            String sql = "SELECT b.*, s.name as service_name, st.status_name " +
                        "FROM booking b " +
                        "JOIN service s ON b.service_id = s.service_id " +
                        "JOIN status st ON b.status_id = st.status_id " +
                        "WHERE b.user_id = ? " +
                        "AND (b.booking_date < CURRENT_DATE OR st.status_name IN ('Cancelled', 'Completed')) " +
                        "AND st.status_name != 'In Cart' " +
                        "ORDER BY b.booking_date DESC, b.booking_time DESC";
                        
            return query(sql, userId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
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
            String sql = "UPDATE booking SET booking_date = ?, booking_time = ? " +
                        "WHERE booking_id = ? AND user_id = ? AND status_id NOT IN " +
                        "(SELECT status_id FROM status WHERE status_name IN ('Cancelled', 'Completed'))";
            return executeUpdate(sql, newDate, newTime, bookingId, userId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return false;
        }
    }
}