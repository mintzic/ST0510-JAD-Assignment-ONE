package models;

import java.sql.*;
import java.util.*;

public class FeedbackModel extends DatabaseModel {
    private int feedbackId;
    private int bookingId;
    private int userId;
    private int rating;
    private int cleanliness;
    private int punctuality;
    private int value;
    private String feedbackType;
    private String comments;
    private boolean wouldRecommend;
    private Timestamp createdAt;
    private Timestamp updatedAt;

    // Constructors
    public FeedbackModel() {}

    public FeedbackModel(int bookingId, int userId, int rating, int cleanliness, 
                        int punctuality, int value, String feedbackType, 
                        String comments, boolean wouldRecommend) {
        this.bookingId = bookingId;
        this.userId = userId;
        this.rating = rating;
        this.cleanliness = cleanliness;
        this.punctuality = punctuality;
        this.value = value;
        this.feedbackType = feedbackType;
        this.comments = comments;
        this.wouldRecommend = wouldRecommend;
    }

    // Getters and Setters
    // [Add standard getters and setters for all fields]

    // Database Operations
    public boolean create() {
        try {
            String sql = "INSERT INTO feedback (booking_id, user_id, rating, cleanliness, " +
                        "punctuality, value, feedback_type, comments, would_recommend) " +
                        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
            
            int id = executeInsert(sql, bookingId, userId, rating, cleanliness, 
                                 punctuality, value, feedbackType, comments, wouldRecommend);
            
            if (id > 0) {
                this.feedbackId = id;
                return true;
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Get pending feedback bookings for a user
     */
    public static List<Map<String, Object>> getPendingFeedbackBookings(int userId) {
        try {
            String sql = "SELECT b.*, s.name as service_name, s.description " +
                        "FROM booking b " +
                        "JOIN service s ON b.service_id = s.service_id " +
                        "LEFT JOIN feedback f ON b.booking_id = f.booking_id " +
                        "WHERE b.user_id = ? " +
                        "AND b.status_id = ? " +  // Completed status
                        "AND f.feedback_id IS NULL " +
                        "ORDER BY b.booking_date DESC";
            
            int completedStatusId = new StatusModel().getByName("Completed");
            return query(sql, userId, completedStatusId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * Get user's past feedback
     */
    public static List<Map<String, Object>> getUserFeedback(int userId) {
        try {
            String sql = "SELECT f.*, b.booking_date, s.name as service_name " +
                        "FROM feedback f " +
                        "JOIN booking b ON f.booking_id = b.booking_id " +
                        "JOIN service s ON b.service_id = s.service_id " +
                        "WHERE f.user_id = ? " +
                        "ORDER BY f.created_at DESC";
            
            return query(sql, userId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * Get community feedback (excluding user's own feedback)
     */
    public static List<Map<String, Object>> getCommunityFeedback(int userId) {
        try {
            String sql = "SELECT f.*, b.booking_date, s.name as service_name " +
                        "FROM feedback f " +
                        "JOIN booking b ON f.booking_id = b.booking_id " +
                        "JOIN service s ON b.service_id = s.service_id " +
                        "WHERE f.user_id != ? " +
                        "ORDER BY f.created_at DESC " +
                        "LIMIT 10";  // Limit to recent 10 reviews
            
            return query(sql, userId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }

    /**
     * Check if feedback exists for a booking
     */
    public static boolean hasFeedback(int bookingId) {
        try {
            String sql = "SELECT COUNT(*) as count FROM feedback WHERE booking_id = ?";
            Map<String, Object> result = queryFirst(sql, bookingId);
            
            if (result != null) {
                return ((Number) result.get("count")).intValue() > 0;
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Get booking details for feedback
     */
    public static Map<String, Object> getBookingForFeedback(int bookingId, int userId) {
        try {
            String sql = "SELECT b.*, s.name as service_name, s.description " +
                        "FROM booking b " +
                        "JOIN service s ON b.service_id = s.service_id " +
                        "WHERE b.booking_id = ? AND b.user_id = ? " +
                        "AND b.status_id = ?";  // Completed status
            
            int completedStatusId = new StatusModel().getByName("Completed");
            return queryFirst(sql, bookingId, userId, completedStatusId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            return null;
        }
    }

	public int getFeedbackId() {
		return feedbackId;
	}

	public void setFeedbackId(int feedbackId) {
		this.feedbackId = feedbackId;
	}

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

	public int getRating() {
		return rating;
	}

	public void setRating(int rating) {
		this.rating = rating;
	}

	public int getCleanliness() {
		return cleanliness;
	}

	public void setCleanliness(int cleanliness) {
		this.cleanliness = cleanliness;
	}

	public int getPunctuality() {
		return punctuality;
	}

	public void setPunctuality(int punctuality) {
		this.punctuality = punctuality;
	}

	public int getValue() {
		return value;
	}

	public void setValue(int value) {
		this.value = value;
	}

	public String getFeedbackType() {
		return feedbackType;
	}

	public void setFeedbackType(String feedbackType) {
		this.feedbackType = feedbackType;
	}

	public String getComments() {
		return comments;
	}

	public void setComments(String comments) {
		this.comments = comments;
	}

	public boolean isWouldRecommend() {
		return wouldRecommend;
	}

	public void setWouldRecommend(boolean wouldRecommend) {
		this.wouldRecommend = wouldRecommend;
	}

	public Timestamp getUpdatedAt() {
		return updatedAt;
	}

	public void setUpdatedAt(Timestamp updatedAt) {
		this.updatedAt = updatedAt;
	}
}