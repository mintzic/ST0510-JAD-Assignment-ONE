<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="models.FeedbackModel"%>
<%
    // Check if user is logged in
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    try {
        int userId = (int) session.getAttribute("userId");
        int bookingId = Integer.parseInt(request.getParameter("bookingId"));
        
        // Check if feedback already exists
        if (FeedbackModel.hasFeedback(bookingId)) {
            response.sendRedirect("feedback.jsp?error=already_submitted");
            return;
        }
        
        // Get form parameters
        int rating = Integer.parseInt(request.getParameter("rating"));
        int cleanliness = Integer.parseInt(request.getParameter("cleanliness"));
        int punctuality = Integer.parseInt(request.getParameter("punctuality"));
        int value = Integer.parseInt(request.getParameter("value"));
        String feedbackType = request.getParameter("feedbackType");
        String comments = request.getParameter("comments");
        boolean wouldRecommend = request.getParameter("wouldRecommend") != null;
        
        // Create feedback object
        FeedbackModel feedback = new FeedbackModel(
            bookingId, userId, rating, cleanliness, punctuality,
            value, feedbackType, comments, wouldRecommend
        );
        
        // Save feedback
        if (feedback.create()) {
            response.sendRedirect("feedback.jsp?success=true");
        } else {
            response.sendRedirect("feedbackForm.jsp?bookingId=" + bookingId + "&error=submit_failed");
        }
    } catch (Exception e) {
        e.printStackTrace();
        response.sendRedirect("feedback.jsp?error=system_error");
    }
%>