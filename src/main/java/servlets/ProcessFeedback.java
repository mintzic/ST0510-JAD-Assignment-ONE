package servlets;

import models.FeedbackModel;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/ProcessFeedback")
public class ProcessFeedback extends HttpServlet {
    private static final long serialVersionUID = 1L;
       
    /**
     * @see HttpServlet#HttpServlet()
     */
    public ProcessFeedback() {
        super();
    }

    /**
     * @see HttpServlet#doGet(HttpServletRequest request, HttpServletResponse response)
     */
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/member/feedback.jsp");
    }

    /**
     * @see HttpServlet#doPost(HttpServletRequest request, HttpServletResponse response)
     */
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {    
	        // Get userId from session
	        HttpSession session = request.getSession();
	        Integer userId = (Integer) session.getAttribute("userId");
            
            // Get basic parameters
            int bookingId = Integer.parseInt(request.getParameter("bookingId"));
            
            // Get feedback types to validate against
            List<Map<String, Object>> feedbackTypes = FeedbackModel.getFeedbackTypes();
            
            // Maps to store ratings and comments
            Map<Integer, Integer> typeRatings = new HashMap<>();
            Map<Integer, String> typeComments = new HashMap<>();
            boolean hasAtLeastOneRating = false;
            
            // Process each feedback type
            for (Map<String, Object> type : feedbackTypes) {
                int typeId = ((Number) type.get("feedback_type_id")).intValue();
                String ratingParam = request.getParameter("rating_" + typeId);
                String comments = request.getParameter("comments_" + typeId);
                
                // If rating is provided
                if (ratingParam != null && !ratingParam.trim().isEmpty()) {
                    int rating = Integer.parseInt(ratingParam);
                    if (rating < 1 || rating > 5) {
                        System.out.println("Invalid rating value: " + rating);
                        request.setAttribute("error", "Invalid rating value");
                        request.getRequestDispatcher("/member/feedbackForm.jsp").forward(request, response);
                        return;
                    }
                    
                    // Store rating and associated comments
                    typeRatings.put(typeId, rating);
                    hasAtLeastOneRating = true;
                    
                    // Validate comments for rated items
                    if (comments == null || comments.trim().length() < 10) {
                        System.out.println("Comments validation failed");
                        request.setAttribute("error", "Please provide comments (minimum 10 characters) for each rating");
                        request.getRequestDispatcher("/member/feedbackForm.jsp").forward(request, response);
                        return;
                    }
                    typeComments.put(typeId, comments.trim());
                }
            }
            
            // Ensure at least one rating was provided
            if (!hasAtLeastOneRating) {
                System.out.println("No ratings provided");
                request.setAttribute("error", "Please provide at least one rating");
                request.getRequestDispatcher("/member/feedbackForm.jsp").forward(request, response);
                return;
            }
            
            // Verify booking ownership and status
            if (!FeedbackModel.isBookingOwner(bookingId, userId)) {
                System.out.println("Invalid booking or unauthorized");
                request.setAttribute("error", "Invalid booking or unauthorized");
                request.getRequestDispatcher("/member/feedbackForm.jsp").forward(request, response);
                return;
            }
            
            // Check if feedback already exists
            if (FeedbackModel.hasFeedback(bookingId)) {
                System.out.println("Feedback already exists");
                request.setAttribute("error", "Feedback already submitted");
                request.getRequestDispatcher("/member/feedback.jsp").forward(request, response);
                return;
            }
            
            // Submit feedback
            Boolean success = FeedbackModel.createFeedback(bookingId, userId, typeRatings, typeComments);
            System.out.println("Feedback submission result: " + success);
            
            if (success != null && success) {
                response.sendRedirect(request.getContextPath() + "/member/feedback.jsp?success=Thank+you+for+your+feedback");
            } else {
                request.setAttribute("error", "Failed to submit feedback");
                request.getRequestDispatcher("/member/feedbackForm.jsp").forward(request, response);
            }
            
        } catch (NumberFormatException e) {
            System.out.println("Error parsing numbers: " + e.getMessage());
            request.setAttribute("error", "Invalid input format");
            request.getRequestDispatcher("/member/feedbackForm.jsp").forward(request, response);
        } catch (Exception e) {
            System.out.println("Error in doPost: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("error", "An unexpected error occurred");
            request.getRequestDispatcher("/member/feedbackForm.jsp").forward(request, response);
        }
    }
}