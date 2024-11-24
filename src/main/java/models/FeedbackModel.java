package models;

import services.Database;
import java.util.*;
import java.sql.Timestamp;

public class FeedbackModel {
    
    /**
     * Get feedback types from database
     */
    public static List<Map<String, Object>> getFeedbackTypes() {
        String sql = "SELECT feedback_type_id, feedback_type FROM feedback_type WHERE feedback_type_id IS NOT NULL";
        return Database.query(sql);
    }
    
    /**
     * Get recent services that need feedback
     */
    public static List<Map<String, Object>> getServicesNeedingFeedback(int userId) {
        try {
            String sql = """
                SELECT DISTINCT
                    b.booking_id,
                    b.created_at,
                    bd.service_date,
                    s.name,
                    s.description,
                    st.status_name
                FROM profile p
                JOIN booking b ON p.profile_id = b.profile_id
                JOIN booking_detail bd ON b.booking_id = bd.booking_id
                JOIN service s ON bd.service_id = s.service_id
                JOIN status st ON b.status_id = st.status_id
                LEFT JOIN feedback f ON f.booking_id = b.booking_id
                WHERE p.user_id = ?
                    AND st.status_name = 'Completed'
                    AND f.feedback_id IS NULL
                ORDER BY bd.service_date DESC
                LIMIT 5
                """;

            List<Map<String, Object>> results = Database.query(sql, userId);
            System.out.println("Services needing feedback for user " + userId + ": " + results.size());
            return results;
        } catch (Exception e) {
            System.out.println("Error getting services needing feedback for user " + userId);
            e.printStackTrace();
            return new ArrayList<>();
        }
    }
    
    /**
     * Get user's past reviews
     */
    public static List<Map<String, Object>> getUserReviews(int userId) {
        try {
            int profileId = UserModel.getProfileId(userId);
            String sql = """
                SELECT DISTINCT f.feedback_id, f.created_at, 
                       b.booking_id, bd.service_date,
                       s.name as service_name,
                       COALESCE(AVG(fd.rating), 0) as average_rating,
                       GROUP_CONCAT(DISTINCT ft.feedback_type) as feedback_types,
                       GROUP_CONCAT(DISTINCT fd.comments) as comments
                FROM feedback f
                JOIN booking b ON f.booking_id = b.booking_id
                JOIN booking_detail bd ON b.booking_id = bd.booking_id
                JOIN service s ON bd.service_id = s.service_id
                JOIN feedback_detail fd ON f.feedback_id = fd.feedback_id
                JOIN feedback_type ft ON fd.feedback_type_id = ft.feedback_type_id
                WHERE f.profile_id = ?
                GROUP BY f.feedback_id, f.created_at, b.booking_id, 
                         bd.service_date, s.name
                ORDER BY f.created_at DESC
                """;
            
            return Database.query(sql, profileId);
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }
    
    /**
     * Get community reviews
     */
    public static List<Map<String, Object>> getCommunityReviews(int userId) {
        try {
            String sql = """
                SELECT DISTINCT f.feedback_id, f.created_at, 
                       b.booking_id, bd.service_date,
                       s.name as service_name,
                       COALESCE(AVG(fd.rating), 0) as average_rating,
                       GROUP_CONCAT(DISTINCT ft.feedback_type) as feedback_types,
                       GROUP_CONCAT(DISTINCT fd.comments) as comments
                FROM feedback f
                JOIN booking b ON f.booking_id = b.booking_id
                JOIN booking_detail bd ON b.booking_id = bd.booking_id
                JOIN service s ON bd.service_id = s.service_id
                JOIN feedback_detail fd ON f.feedback_id = fd.feedback_id
                JOIN feedback_type ft ON fd.feedback_type_id = ft.feedback_type_id
                JOIN profile p ON f.profile_id = p.profile_id
                JOIN users u ON p.user_id = u.user_id
                AND f.profile_id != ?
                GROUP BY f.feedback_id, f.created_at, b.booking_id, 
                         bd.service_date, s.name
                ORDER BY f.created_at DESC
                LIMIT 10
                """;
            
            return Database.query(sql, UserModel.getProfileId(userId));
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }
    
    public static List<Map<String, Object>> getAllReviews() {
        try {
            String sql = """
		            SELECT DISTINCT f.feedback_id, f.created_at, 
		                   b.booking_id, bd.service_date,
		                   s.name as service_name,
		                   COALESCE(AVG(fd.rating), 0) as average_rating,
		                   GROUP_CONCAT(DISTINCT ft.feedback_type) as feedback_types,
		                   GROUP_CONCAT(DISTINCT fd.comments) as comments
		            FROM feedback f
		            JOIN booking b ON f.booking_id = b.booking_id
		            JOIN booking_detail bd ON b.booking_id = bd.booking_id
		            JOIN service s ON bd.service_id = s.service_id
		            JOIN feedback_detail fd ON f.feedback_id = fd.feedback_id
		            JOIN feedback_type ft ON fd.feedback_type_id = ft.feedback_type_id
		            JOIN profile p ON f.profile_id = p.profile_id
		            JOIN users u ON p.user_id = u.user_id
		            GROUP BY f.feedback_id, f.created_at, b.booking_id, 
		                     bd.service_date, s.name
		            ORDER BY f.created_at DESC
		            LIMIT 10
                    """;

            // Debug logging
            List<Map<String, Object>> results = Database.query(sql);
            System.out.println("Number of reviews found: " + results.size());
            for (Map<String, Object> result : results) {
                System.out.println("Feedback ID: " + result.get("feedback_id") + 
                                 ", Booking ID: " + result.get("booking_id"));
            }
            return results;
        } catch (Exception e) {
            e.printStackTrace();
            return new ArrayList<>();
        }
    }
    /**
     * Check if user has already submitted feedback for a booking
     */
    public static boolean hasFeedback(int bookingId) {
        String sql = "SELECT COUNT(*) as count FROM feedback WHERE booking_id = ?";
        Map<String, Object> result = Database.queryOne(sql, bookingId);
        return result != null && ((Number) result.get("count")).intValue() > 0;
    }
    
    /**
     * Verify if the booking belongs to the user
     */
    public static boolean isBookingOwner(int bookingId, int userId) {
        try {
            int profileId = UserModel.getProfileId(userId);
            String sql = """
                SELECT COUNT(*) as count 
                FROM booking b
                WHERE b.booking_id = ? 
                AND b.profile_id = ?
                AND b.status_id = (
                    SELECT status_id 
                    FROM status 
                    WHERE status_name = 'Completed'
                )
                """;
            Map<String, Object> result = Database.queryOne(sql, bookingId, profileId);
            return result != null && ((Number) result.get("count")).intValue() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Create feedback with multiple feedback types
     */
    public static boolean createFeedback(int bookingId, int userId, 
            Map<Integer, Integer> typeRatings, Map<Integer, String> typeComments) {
        try {
            int profileId = UserModel.getProfileId(userId);
            
            // Start transaction
            String insertFeedbackSql = """
                INSERT INTO feedback (booking_id, profile_id, created_at, updated_at)
                VALUES (?, ?, NOW(), NOW())
                """;
            
            int feedbackId = Database.insert(insertFeedbackSql, bookingId, profileId);
            
            if (feedbackId == -1) {
                return false;
            }
            
            // Insert feedback details for each type
            String insertDetailSql = """
                INSERT INTO feedback_detail 
                (feedback_id, feedback_type_id, rating, comments)
                VALUES (?, ?, ?, ?)
                """;
            
            for (Map.Entry<Integer, Integer> entry : typeRatings.entrySet()) {
                int typeId = entry.getKey();
                int rating = entry.getValue();
                String comments = typeComments.get(typeId);
                
                if (!Database.update(insertDetailSql, 
                    feedbackId, typeId, rating, comments)) {
                    return false;
                }
            }
            
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * Get booking details for feedback form
     */
    public static Map<String, Object> getBookingForFeedback(int bookingId, int userId) {
        try {
            int profileId = UserModel.getProfileId(userId);
            String sql = """
                SELECT b.booking_id, b.created_at, 
                       bd.service_date, bd.hour,
                       s.name as service_name, s.description,
                       st.status_name
                FROM booking b
                JOIN booking_detail bd ON b.booking_id = bd.booking_id
                JOIN service s ON bd.service_id = s.service_id
                JOIN status st ON b.status_id = st.status_id
                WHERE b.booking_id = ?
                AND b.profile_id = ?
                AND st.status_name = 'Completed'
                """;
            
            return Database.queryOne(sql, bookingId, profileId);
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }
}