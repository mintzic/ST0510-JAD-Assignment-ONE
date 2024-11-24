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
        if (session.getAttribute("userId") == null) {
            response.sendRedirect("../public/login.jsp");
            return;
        }
        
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

   <main class="container mx-auto px-4 py-20">
        <div class="max-w-2xl mx-auto">
            <% if (error != null) { %>
                <div class="mb-8 p-4 bg-red-50 border border-red-200 text-red-600 rounded-lg">
                    <%= error %>
                </div>
            <% } %>

            <!-- Feedback Form Card -->
            <div class="bg-white rounded-lg shadow-sm overflow-hidden">
                <!-- Header -->
                <div class="bg-gray-50 px-6 py-4 border-b">
                    <h1 class="text-2xl font-bold text-gray-800">Submit Feedback</h1>
                    <p class="mt-2 text-gray-600">
                        Your feedback helps us improve and deliver better service
                    </p>
                </div>

                <!-- Service Details -->
                <div class="px-6 py-4 border-b bg-yellow-50">
                    <div class="flex justify-between items-start">
                        <div>
                            <h2 class="text-lg font-bold text-gray-800"><%= booking.get("name") %></h2>
                            <p class="text-gray-600">Service Date: <%= serviceDate %></p>
                        </div>
                        <span class="px-3 py-1 bg-yellow-100 text-yellow-800 rounded-full text-sm">
                            Completed
                        </span>
                    </div>
                    <% if (booking.get("description") != null) { %>
                        <p class="mt-2 text-gray-600"><%= booking.get("description") %></p>
                    <% } %>
                </div>

                <!-- Feedback Form -->
                <form action="${pageContext.request.contextPath}/ProcessFeedback" method="post" class="p-6 space-y-6">
                    <input type="hidden" name="bookingId" value="<%= bookingId %>">

                    <!-- Feedback Types -->
                    <% for (Map<String, Object> type : feedbackTypes) { %>
                        <div class="p-6 border border-gray-100 rounded-lg space-y-4 hover:border-yellow-200 transition-colors">
                            <label class="block text-lg font-bold text-gray-800">
                                <%= type.get("feedback_type") %>
                            </label>
                            
                            <!-- Star Rating -->
                            <div class="rating-group mb-4" role="radiogroup">
                                <% for(int i = 5; i >= 1; i--) { %>
                                    <input type="radio" 
                                           id="rating_<%= type.get("feedback_type_id") %>_<%= i %>" 
                                           name="rating_<%= type.get("feedback_type_id") %>" 
                                           value="<%= i %>">
                                    <label for="rating_<%= type.get("feedback_type_id") %>_<%= i %>" 
                                           title="<%= i %> stars">★</label>
                                <% } %>
                            </div>

                            <!-- Comments -->
                            <div>
                                <label class="block text-gray-700 font-medium mb-2">
                                    Your Comments <span class="text-red-600">*</span>
                                </label>
                                <textarea 
                                    name="comments_<%= type.get("feedback_type_id") %>" 
                                    rows="3" 
                                    class="w-full px-4 py-3 rounded-lg border border-gray-200 focus:ring-2 focus:ring-yellow-200 focus:border-yellow-400 transition-colors"
                                    placeholder="Please share your experience (minimum 10 characters)"
                                    minlength="10"
                                    maxlength="500"
                                    required
                                ></textarea>
                                <p class="mt-1 text-sm text-gray-500">
                                    Required for each rating provided (minimum 10 characters)
                                </p>
                            </div>
                        </div>
                    <% } %>

                    <!-- Form Actions -->
                    <div class="flex justify-end gap-4 pt-6 border-t">
                        <a href="feedback.jsp" 
                           class="px-6 py-3 border border-gray-200 rounded-full text-gray-700 font-bold hover:bg-gray-50 transition-colors">
                            Cancel
                        </a>
                        <button type="submit" 
                                class="px-8 py-3 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500 transition-colors">
                            Submit Feedback
                        </button>
                    </div>
                </form>
            </div>

            <!-- Note Card -->
            <div class="mt-6 p-4 bg-blue-50 border border-blue-200 rounded-lg">
                <p class="text-blue-800 text-sm">
                    <span class="font-medium">Note:</span> Please provide honest and constructive feedback. 
                    Your input helps us maintain and improve our service quality.
                </p>
            </div>
        </div>
    </main>
</body>
</html>