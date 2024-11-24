<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="models.FeedbackModel"%>
<%@ page import="java.util.*"%>
<%@ page import="java.text.SimpleDateFormat"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Submit Feedback - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
    <style>
        /* Star Rating Styles */
        .star-rating {
            display: inline-flex;
            flex-direction: row-reverse;
            justify-content: flex-end;
        }
        .star-rating input {
            display: none;
        }
        .star-rating label {
            cursor: pointer;
            width: 2rem;
            height: 2rem;
            margin: 0 2px;
        }
        .star-rating label svg {
            width: 100%;
            height: 100%;
            transition: color 0.2s ease-in-out;
        }
        .star-rating input:checked ~ label svg,
        .star-rating input:hover ~ label svg {
            color: #FBBF24;
        }
        
        /* Radio Button Rating Styles */
        .radio-rating {
            display: flex;
            gap: 1rem;
            align-items: center;
        }
        .radio-rating input[type="radio"] {
            appearance: none;
            width: 1.5rem;
            height: 1.5rem;
            border: 2px solid #D1D5DB;
            border-radius: 50%;
            margin: 0;
            cursor: pointer;
            position: relative;
        }
        .radio-rating input[type="radio"]:checked {
            border-color: #FBBF24;
            background-color: #FBBF24;
        }
        .radio-rating input[type="radio"]:checked::after {
            content: '';
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 0.75rem;
            height: 0.75rem;
            border-radius: 50%;
            background-color: white;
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
        
        SimpleDateFormat dateFormat = new SimpleDateFormat("MMM dd, yyyy");
        String serviceDate = dateFormat.format(((java.sql.Timestamp)booking.get("service_date")).getTime());
        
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
                    </p>
                </div>

                <!-- Service Information -->
                <div class="px-6 py-4 border-b">
                    <div>
                        <h2 class="text-lg font-semibold text-gray-900"><%= booking.get("service_name") %></h2>
                        <p class="text-sm text-gray-600">Service Date: <%= serviceDate %></p>
                        <% if (booking.get("description") != null) { %>
                            <p class="mt-2 text-sm text-gray-600"><%= booking.get("description") %></p>
                        <% } %>
                    </div>
                </div>

                <!-- Form -->
                <form action="ProcessFeedback" method="post" class="px-6 py-4 space-y-6">
                    <input type="hidden" name="bookingId" value="<%= bookingId %>">

                    <!-- Feedback Types -->
                    <% for (Map<String, Object> type : feedbackTypes) { %>
                        <div class="space-y-4">
                            <label class="block text-sm font-medium text-gray-700">
                                <%= type.get("feedback_type") %>
                            </label>
                            
                            <!-- Star Rating UI (JavaScript version) -->
                            <div class="star-rating mb-4">
                                <% for(int i = 5; i >= 1; i--) { %>
                                    <input type="radio" 
                                           id="star<%= type.get("feedback_type_id") %>_<%= i %>" 
                                           name="rating_<%= type.get("feedback_type_id") %>" 
                                           value="<%= i %>">
                                    <label for="star<%= type.get("feedback_type_id") %>_<%= i %>">
                                        <svg class="text-gray-300" fill="currentColor" viewBox="0 0 20 20">
                                            <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                                        </svg>
                                    </label>
                                <% } %>
                            </div>
                            
                            <!-- Alternative Radio Button UI (No JavaScript needed) -->
                            <div class="radio-rating hidden">
                                <% for(int i = 1; i <= 5; i++) { %>
                                    <div class="flex items-center">
                                        <input type="radio" 
                                               id="radio<%= type.get("feedback_type_id") %>_<%= i %>" 
                                               name="rating_<%= type.get("feedback_type_id") %>" 
                                               value="<%= i %>"
                                               class="mr-2">
                                        <label for="radio<%= type.get("feedback_type_id") %>_<%= i %>" 
                                               class="text-sm text-gray-700">
                                            <%= i %>
                                        </label>
                                    </div>
                                <% } %>
                            </div>

                            <!-- Comments -->
                            <div>
                                <label class="block text-sm font-medium text-gray-700 mb-1">
                                    Comments for <%= type.get("feedback_type") %>
                                </label>
                                <textarea 
                                    name="comments_<%= type.get("feedback_type_id") %>" 
                                    rows="3" 
                                    class="w-full p-2 border rounded-lg resize-none"
                                    placeholder="Please share your thoughts..."
                                    minlength="10"
                                    maxlength="500"
                                ></textarea>
                            </div>
                        </div>
                    <% } %>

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

    <script>
        // Simple form validation
        document.querySelector('form').addEventListener('submit', function(e) {
            let valid = false;
            let errorMessage = '';
            
            // Check if at least one rating is provided
            const ratingInputs = document.querySelectorAll('input[type="radio"]:checked');
            if (ratingInputs.length === 0) {
                errorMessage = 'Please provide at least one rating';
                valid = false;
            } else {
                valid = true;
            }
            
            // Check if comments are provided for rated items
            ratingInputs.forEach(input => {
                const typeId = input.name.split('_')[1];
                const comments = document.querySelector(`textarea[name="comments_${typeId}"]`).value;
                if (comments.length < 10) {
                    errorMessage = 'Please provide comments (minimum 10 characters) for each rating';
                    valid = false;
                }
            });
            
            if (!valid) {
                e.preventDefault();
                alert(errorMessage);
            }
        });
    </script>
</body>
</html>