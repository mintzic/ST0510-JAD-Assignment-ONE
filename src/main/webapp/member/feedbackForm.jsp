<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="models.FeedbackModel"%>
<%@ page import="java.util.*"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Submit Feedback - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
    <style>
        /* Radio Button Rating Styles */
        .rating-group {
            display: flex;
            flex-direction: row-reverse;
            justify-content: flex-start;
            gap: 0.5rem;
        }
        .rating-group input[type="radio"] {
            display: none;
        }
        .rating-group label {
            cursor: pointer;
            color: #D1D5DB;
            font-size: 1.5rem;
        }
        .rating-group input[type="radio"]:checked ~ label {
            color: #FBBF24;
        }
        .rating-group label:hover,
        .rating-group label:hover ~ label {
            color: #FBBF24;
        }
    </style>
</head>
<body class="bg-gray-50">
    <%@ include file="../common/navigation_public.jsp" %>
    
    <%
        // Check if user is logged in
/*         if (session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        int userId = (int) session.getAttribute("userId"); */
        int userId = 1;
        int bookingId = Integer.parseInt(request.getParameter("bookingId"));
        
        // Get booking details
        Map<String, Object> booking = FeedbackModel.getBookingForFeedback(bookingId, userId);
        
        if (booking == null) {
            response.sendRedirect("feedback.jsp?error=Invalid+booking");
            return;
        }
        
        // Check if feedback already exists
        if (FeedbackModel.hasFeedback(bookingId)) {
            response.sendRedirect("feedback.jsp?error=Feedback+already+submitted");
            return;
        }
        
        // Get feedback types
        List<Map<String, Object>> feedbackTypes = FeedbackModel.getFeedbackTypes();
        
        // Format service date
        String serviceDate = booking.get("service_date") != null ? 
            booking.get("service_date").toString().split(" ")[0] : "N/A";
        
        // Get error message if any
        String error = request.getParameter("error");
    %>

    <main class="container mx-auto px-4 py-8">
        <div class="max-w-2xl mx-auto">
            <% if (error != null) { %>
                <div class="mb-4 p-4 bg-red-100 border border-red-400 text-red-700 rounded">
                    <%= error %>
                </div>
            <% } %>

            <!-- Feedback Form -->
            <div class="bg-white rounded-lg shadow-lg overflow-hidden">
                <!-- Header -->
                <div class="bg-gray-50 px-6 py-4 border-b">
                    <h1 class="text-2xl font-bold text-gray-900">Submit Feedback</h1>
                    <p class="mt-1 text-sm text-gray-600">
                        Your feedback helps us improve our services and recognize outstanding performance.
                        <span class="text-red-600">* Required fields</span>
                    </p>
                </div>

                <!-- Service Information -->
                <div class="px-6 py-4 border-b">
                    <div>
                        <h2 class="text-lg font-semibold text-gray-900"><%= booking.get("name") %></h2>
                        <p class="text-sm text-gray-600">Service Date: <%= serviceDate %></p>
                        <% if (booking.get("description") != null) { %>
                            <p class="mt-2 text-sm text-gray-600"><%= booking.get("description") %></p>
                        <% } %>
                    </div>
                </div>

                <!-- Form -->
                <form action="${pageContext.request.contextPath}/ProcessFeedback" method="post" class="px-6 py-4 space-y-6">
                    <input type="hidden" name="bookingId" value="<%= bookingId %>">

                    <!-- Feedback Types -->
                    <% for (Map<String, Object> type : feedbackTypes) { %>
                        <div class="space-y-4 p-4 border rounded-lg">
                            <label class="block text-sm font-medium text-gray-700">
                                <%= type.get("feedback_type") %>
                            </label>
                            
                            <!-- Rating using radio buttons -->
                            <div class="rating-group" role="radiogroup">
                                <% for(int i = 5; i >= 1; i--) { %>
                                    <input type="radio" 
                                           id="rating_<%= type.get("feedback_type_id") %>_<%= i %>" 
                                           name="rating_<%= type.get("feedback_type_id") %>" 
                                           value="<%= i %>">
                                    <label for="rating_<%= type.get("feedback_type_id") %>_<%= i %>" 
                                           title="<%= i %> stars">★</label>
                                <% } %>
                            </div>
                            <p class="text-sm text-gray-600">Click a star to rate (1-5)</p>

                            <!-- Comments -->
                            <div>
                                <label class="block text-sm font-medium text-gray-700 mb-1">
                                    Comments <span class="text-red-600">*</span>
                                </label>
                                <textarea 
                                    name="comments_<%= type.get("feedback_type_id") %>" 
                                    rows="3" 
                                    class="w-full p-2 border rounded-lg resize-none"
                                    placeholder="Please share your thoughts (minimum 10 characters)"
                                    minlength="10"
                                    maxlength="500"
                                    required
                                ></textarea>
                                <p class="text-sm text-gray-500 mt-1">
                                    Minimum 10 characters required if rating is provided
                                </p>
                            </div>
                        </div>
                    <% } %>

                    <div class="text-sm text-gray-600 mb-4">
                        <p>Please provide at least one rating with comments.</p>
                    </div>

                    <!-- Submit Buttons -->
                    <div class="flex justify-end space-x-4 pt-4 border-t">
                        <a href="feedback.jsp" 
                           class="px-6 py-2 border border-gray-300 rounded-full text-gray-700 hover:bg-gray-50 transition-colors">
                            Cancel
                        </a>
                        <button type="submit" 
                                class="px-6 py-2 bg-yellow-400 text-black rounded-full hover:bg-yellow-500 transition-colors">
                            Submit Feedback
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </main>
</body>
</html>