<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="models.FeedbackModel"%>
<%@ page import="java.util.*"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Feedback - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
</head>
<body class="bg-yellow-50">
    <%@ include file="../common/navigation_public.jsp" %>
    
    <%
        // Get userId if logged in
        userId = (session.getAttribute("userId") != null) ? 
            (Integer)session.getAttribute("userId") : null;
        
        // Initialize variables
        List<Map<String, Object>> servicesNeedingFeedback = new ArrayList<>();
        List<Map<String, Object>> userReviews = new ArrayList<>();
        List<Map<String, Object>> communityReviews = new ArrayList<>();
        
        // Only get user-specific data if logged in
        out.print("User"+ userId);
        if (userId != null) {
            servicesNeedingFeedback = FeedbackModel.getServicesNeedingFeedback(userId);
            userReviews = FeedbackModel.getUserReviews(userId);
            communityReviews = FeedbackModel.getCommunityReviews(userId);
        } else{
            communityReviews = FeedbackModel.getAllReviews();
        }
        out.print(servicesNeedingFeedback);
        String error = request.getParameter("error");
        String success = request.getParameter("success");
    %>

    <main class="container mx-auto px-4 py-20">
        <div class="max-w-4xl mx-auto">
            <!-- Header -->
            <div class="text-center mb-12">
                <h1 class="text-4xl font-bold text-gray-800 mb-4">Customer Feedback</h1>
                <p class="text-lg text-gray-600">Your feedback helps us improve our services</p>
            </div>

            <!-- Alert Messages -->
            <% if (error != null) { %>
                <div class="mb-8 p-4 bg-red-50 border border-red-200 text-red-600 rounded-lg">
                    <%= error %>
                </div>
            <% } %>
            
            <% if (success != null) { %>
                <div class="mb-8 p-4 bg-green-50 border border-green-200 text-green-600 rounded-lg">
                    <%= success %>
                </div>
            <% } %>

            <% if (userId != null) { %>
                <!-- Pending Reviews Section -->
                <div class="bg-white rounded-lg shadow-sm overflow-hidden mb-8">
                    <div class="p-6 border-b border-gray-100">
                        <h2 class="text-2xl font-bold text-gray-800">Pending Reviews</h2>
                        <p class="text-gray-600 mt-1">Services waiting for your feedback</p>
                    </div>
                    
                    <div class="divide-y divide-gray-100">
                        <% if (servicesNeedingFeedback.isEmpty()) { %>
                            <div class="p-6 text-gray-600">
                                No pending services to review.
                            </div>
                        <% } else {
                            for (Map<String, Object> service : servicesNeedingFeedback) { %>
                                <div class="p-6 hover:bg-gray-50 transition-colors">
                                    <div class="flex justify-between items-start">
                                        <div>
                                            <h3 class="text-xl font-bold text-gray-800 mb-2"><%= service.get("name") %></h3>
                                            <p class="text-gray-600">Service Date: <%= service.get("service_date") %></p>
                                            <% if (service.get("description") != null) { %>
                                                <p class="text-gray-600 mt-2"><%= service.get("description") %></p>
                                            <% } %>
                                        </div>
                                        <a href="feedbackForm.jsp?bookingId=<%= service.get("booking_id") %>" 
                                           class="px-6 py-2 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500 transition-colors">
                                            Leave Feedback
                                        </a>
                                    </div>
                                </div>
                            <% }
                        } %>
                    </div>
                </div>

                <!-- Your Reviews Section -->
                <div class="bg-white rounded-lg shadow-sm overflow-hidden mb-8">
                    <div class="p-6 border-b border-gray-100">
                        <h2 class="text-2xl font-bold text-gray-800">Your Reviews</h2>
                        <p class="text-gray-600 mt-1">Feedback you've provided</p>
                    </div>

                    <div class="divide-y divide-gray-100">
                        <% if (userReviews.isEmpty()) { %>
                            <div class="p-6 text-gray-600">
                                You haven't submitted any reviews yet.
                            </div>
                        <% } else {
                            for (Map<String, Object> review : userReviews) {
                                double avgRating = ((Number) review.get("average_rating")).doubleValue();
                                String[] comments = review.get("comments").toString().split(",");
                        %>
                            <div class="p-6">
                                <div class="flex justify-between items-start mb-4">
                                    <div>
                                        <h3 class="text-xl font-bold text-gray-800 mb-1"><%= review.get("name") %></h3>
                                        <p class="text-gray-600">Service Date: <%= review.get("service_date") %></p>
                                    </div>
                                    <div class="flex gap-1">
                                        <% for (int i = 0; i < Math.round(avgRating); i++) { %>
                                            <svg class="w-5 h-5 text-yellow-400" fill="currentColor" viewBox="0 0 20 20">
                                                <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                                            </svg>
                                        <% } %>
                                    </div>
                                </div>
                                <% for (String comment : comments) { %>
                                    <p class="text-gray-700 mb-2"><%= comment.trim() %></p>
                                <% } %>
                                <div class="mt-4 text-sm text-gray-500">
                                    Categories: <%= review.get("feedback_types") %>
                                </div>
                            </div>
                        <% }
                        } %>
                    </div>
                </div>
            <% } %>

            <!-- Community Reviews Section -->
            <div class="bg-white rounded-lg shadow-sm overflow-hidden">
                <div class="p-6 border-b border-gray-100">
                    <h2 class="text-2xl font-bold text-gray-800">Community Reviews</h2>
                    <p class="text-gray-600 mt-1">What our customers are saying</p>
                </div>

                <div class="divide-y divide-gray-100">
                    <% if (communityReviews.isEmpty()) { %>
                        <div class="p-6 text-gray-600">
                            No community reviews available yet.
                        </div>
                    <% } else {
                        for (Map<String, Object> review : communityReviews) {
                            double avgRating = ((Number) review.get("average_rating")).doubleValue();
                            String[] comments = review.get("comments").toString().split(",");
                    %>
                        <div class="p-6">
                            <div class="flex justify-between items-start mb-4">
                                <div>
                                    <h3 class="text-xl font-bold text-gray-800 mb-1"><%= review.get("name") %></h3>
                                    <p class="text-gray-600">Service Date: <%= review.get("service_date") %></p>
                                </div>
                                <div class="flex gap-1">
                                    <% for (int i = 0; i < Math.round(avgRating); i++) { %>
                                        <svg class="w-5 h-5 text-yellow-400" fill="currentColor" viewBox="0 0 20 20">
                                            <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                                        </svg>
                                    <% } %>
                                </div>
                            </div>
                            <% for (String comment : comments) { %>
                                <p class="text-gray-700 mb-2"><%= comment.trim() %></p>
                            <% } %>
                            <div class="mt-4 text-sm text-gray-500">
                                Categories: <%= review.get("feedback_types") %>
                            </div>
                        </div>
                    <% }
                    } %>
                </div>
            </div>

            <% if (userId == null) { %>
                <!-- Login CTA -->
                <div class="mt-8 bg-white rounded-lg shadow-sm p-8 text-center">
                    <h3 class="text-2xl font-bold text-gray-800 mb-4">Share Your Experience</h3>
                    <p class="text-gray-600 mb-6">Log in to leave reviews and see your feedback history.</p>
                    <a href="${pageContext.request.contextPath}/public/login.jsp" 
                       class="inline-block px-8 py-3 bg-yellow-400 text-black font-bold rounded-full hover:bg-yellow-500 transition-colors">
                        Login Now
                    </a>
                </div>
            <% } %>
        </div>
    </main>
</body>
</html>