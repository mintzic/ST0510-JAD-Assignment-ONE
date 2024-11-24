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
    <style>
        summary {
            cursor: pointer;
        }
        summary::-webkit-details-marker {
            display: none;
        }
        .details-arrow {
            transition: transform 0.3s ease;
        }
        details[open] .details-arrow {
            transform: rotate(180deg);
        }
    </style>
</head>
<body class="bg-gray-50">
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
        if (userId != null) {
            servicesNeedingFeedback = FeedbackModel.getServicesNeedingFeedback(userId);
            userReviews = FeedbackModel.getUserReviews(userId);
            communityReviews = FeedbackModel.getCommunityReviews(userId);
        }
        communityReviews = FeedbackModel.getAllReviews();
        out.print(communityReviews);
        
        String error = request.getParameter("error");
        String success = request.getParameter("success");
    %>

    <main class="container mx-auto px-4 py-7">
        <div class="max-w-4xl mx-auto">
            <% if (error != null) { %>
                <div class="mb-4 p-4 bg-red-100 border border-red-400 text-red-700 rounded">
                    <%= error %>
                </div>
            <% } %>
            
            <% if (success != null) { %>
                <div class="mb-4 p-4 bg-green-100 border border-green-400 text-green-700 rounded">
                    <%= success %>
                </div>
            <% } %>

            <% if (userId != null) { %>
                <!-- Recent Services to Review - Only shown to logged in users -->
                <details class="mb-8" open>
                    <summary class="flex items-center justify-between bg-white p-4 rounded-lg shadow-sm mb-4">
                        <h2 class="text-2xl font-bold">Recent Services to Review</h2>
                        <svg class="details-arrow w-6 h-6 text-gray-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"/>
                        </svg>
                    </summary>
                    <div class="grid grid-cols-1 gap-6 mt-4">
                        <% if (servicesNeedingFeedback.isEmpty()) { %>
                            <div class="bg-white rounded-lg p-6 shadow-sm text-gray-600">
                                No pending services to review.
                            </div>
                        <% } else {
                            for (Map<String, Object> service : servicesNeedingFeedback) { %>
                            <div class="bg-white rounded-lg p-6 shadow-sm">
                                <div class="flex justify-between items-start mb-4">
                                    <div>
                                        <h3 class="text-xl font-bold"><%= service.get("name") %></h3>
                                        <p class="text-gray-600">Service Date: <%= service.get("service_date") %></p>
                                    </div>
                                    <a href="feedbackForm.jsp?bookingId=<%= service.get("booking_id") %>" 
                                       class="px-6 py-2 bg-yellow-400 text-black rounded-full hover:bg-yellow-500 transition-colors">
                                        Leave Feedback
                                    </a>
                                </div>
                                <% if (service.get("description") != null) { %>
                                    <p class="text-gray-700"><%= service.get("description") %></p>
                                <% } %>
                            </div>
                        <% 
                            }
                        } %>
                    </div>
                </details>

                <!-- Your Past Reviews - Only shown to logged in users -->
                <details class="mb-8" open>
                    <summary class="flex items-center justify-between bg-white p-4 rounded-lg shadow-sm mb-4">
                        <h2 class="text-2xl font-bold">Your Past Reviews</h2>
                        <svg class="details-arrow w-6 h-6 text-gray-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"/>
                        </svg>
                    </summary>
                    <div class="grid grid-cols-1 gap-6 mt-4">
                        <% if (userReviews.isEmpty()) { %>
                            <div class="bg-white rounded-lg p-6 shadow-sm text-gray-600">
                                You haven't submitted any reviews yet.
                            </div>
                        <% } else {
                            for (Map<String, Object> review : userReviews) {
                                double avgRating = ((Number) review.get("average_rating")).doubleValue();
                                String[] comments = review.get("comments").toString().split(",");
                        %>
                            <!-- User review card content remains the same -->
                        <div class="bg-white rounded-lg p-6 shadow-sm">
                            <div class="flex justify-between items-start mb-4">
                                <div>
                                    <h3 class="text-xl font-bold"><%= review.get("name") %></h3>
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
                                Feedback types: <%= review.get("feedback_types") %>
                            </div>
                        </div>
                        <% 
                            }
                        } %>
                    </div>
                </details>
            <% } %>

            <!-- Community Reviews - Shown to all users -->
            <details class="mb-8" open>
                <summary class="flex items-center justify-between bg-white p-4 rounded-lg shadow-sm mb-4">
                    <h2 class="text-2xl font-bold">Community Reviews</h2>
                    <svg class="details-arrow w-6 h-6 text-gray-500" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"/>
                    </svg>
                </summary>
                <div class="grid grid-cols-1 gap-6 mt-4">
                    <% if (communityReviews.isEmpty()) { %>
                        <div class="bg-white rounded-lg p-6 shadow-sm text-gray-600">
                            No community reviews available.
                        </div>
                    <% } else {
                        for (Map<String, Object> review : communityReviews) {
                            double avgRating = ((Number) review.get("average_rating")).doubleValue();
                            String[] comments = review.get("comments").toString().split(",");
                    %>
                        <div class="bg-white rounded-lg p-6 shadow-sm">
                            <div class="flex justify-between items-start mb-4">
                                <div>
                                    <h3 class="text-xl font-bold"><%= review.get("name") %></h3>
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
                                Feedback types: <%= review.get("feedback_types") %>
                            </div>
                        </div>
                    <% 
                        }
                    } %>
                </div>
            </details>

            <% if (userId == null) { %>
                <!-- Call to action for non-logged in users -->
                <div class="text-center mt-8 p-6 bg-white rounded-lg shadow-sm">
                    <h3 class="text-xl font-bold mb-4">Want to share your experience?</h3>
                    <p class="mb-4 text-gray-600">Log in to leave reviews and see your feedback history.</p>
                    <a href="${pageContext.request.contextPath}/public/login.jsp" 
                       class="inline-block px-6 py-2 bg-yellow-400 text-black rounded-full hover:bg-yellow-500 transition-colors">
                        Login Now
                    </a>
                </div>
            <% } %>
        </div>
    </main>
</body>
</html>