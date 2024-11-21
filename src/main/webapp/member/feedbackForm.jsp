<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Submit Feedback - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
    <style>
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
        .error-message {
            color: #DC2626;
            font-size: 0.875rem;
            margin-top: 0.25rem;
        }
    </style>
</head>
<body class="bg-gray-50">
    <%@ include file="../common/navigation_public.jsp" %>
    <%@ include file="../common/header.jsp" %>

    <%
        // Get service details from request parameters or database
        String serviceId = request.getParameter("serviceId");
        
        // TODO: Replace with actual database query
        String serviceName = "House Cleaning"; // Example
        String serviceDate = "Dec 18, 2024";   // Example
        String providerName = "John Doe";      // Example

        // Handle form submission
        String errorMessage = "";
        String successMessage = "";
        
        if ("POST".equalsIgnoreCase(request.getMethod())) {
            try {
                // Get form data
                String rating = request.getParameter("rating");
                String cleanliness = request.getParameter("cleanliness");
                String punctuality = request.getParameter("punctuality");
                String value = request.getParameter("value");
                String feedbackType = request.getParameter("feedbackType");
                String comments = request.getParameter("comments");
                
                // Validate form data
                if (rating == null || rating.isEmpty()) {
                    errorMessage = "Please provide an overall rating";
                } else {
                    // TODO: Save feedback to database
                    successMessage = "Thank you22222222222222222222222222 for your feedback!";
                    // Redirect after successful submission
                    response.sendRedirect("feedback.jsp?success=true");
                }
            } catch (Exception e) {
                errorMessage = "An error occurred. Please try again.";
            }
        }
    %>

    <main class="container mx-auto px-4 py-8">
        <div class="max-w-2xl mx-auto">
            <!-- Error/Success Messages -->
            <% if (!errorMessage.isEmpty()) { %>
                <div class="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded relative mb-4" role="alert">
                    <span class="block sm:inline"><%=errorMessage%></span>
                </div>
            <% } %>
            
            <% if (!successMessage.isEmpty()) { %>
                <div class="bg-green-100 border border-green-400 text-green-700 px-4 py-3 rounded relative mb-4" role="alert">
                    <span class="block sm:inline"><%=successMessage%></span>
                </div>
            <% } %>

            <!-- Feedback Form -->
            <div class="bg-white rounded-lg shadow-lg overflow-hidden">
                <!-- Service Details Header -->
                <div class="bg-gray-50 px-6 py-4 border-b">
                    <h1 class="text-2xl font-bold text-gray-900">Submit Feedback</h1>
                    <p class="mt-1 text-sm text-gray-600">
                        Your feedback helps us improve our services and recognize outstanding performance.
                    </p>
                </div>

                <!-- Service Information -->
                <div class="px-6 py-4 border-b">
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                        <div>
                            <h2 class="text-lg font-semibold text-gray-900"><%=serviceName%></h2>
                            <p class="text-sm text-gray-600">Service Date: <%=serviceDate%></p>
                        </div>
                        <div class="text-right">
                            <p class="text-sm text-gray-600">Provider: <%=providerName%></p>
                        </div>
                    </div>
                </div>

                <!-- Feedback Form -->
                <form action="feedback.jsp" method="post" class="px-6 py-4 space-y-6">
                    <input type="hidden" name="serviceId" value="<%=serviceId%>">

                    <!-- Overall Rating -->
                    <div>
                        <label class="block text-sm font-medium text-gray-700 mb-2">
                            Overall Rating <span class="text-red-500">*</span>
                        </label>
                        <div class="star-rating">
                            <% for(int i = 5; i >= 1; i--) { %>
                                <input type="radio" id="star<%=i%>" name="rating" value="<%=i%>" required>
                                <label for="star<%=i%>" title="<%=i%> stars">
                                    <svg class="text-gray-300" fill="currentColor" viewBox="0 0 20 20">
                                        <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                                    </svg>
                                </label>
                            <% } %>
                        </div>
                    </div>

                    <!-- Category Ratings -->
                    <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
                        <div>
                            <label class="block text-sm font-medium text-gray-700 mb-2">
                                Cleanliness <span class="text-red-500">*</span>
                            </label>
                            <select name="cleanliness" class="w-full p-2 border rounded-lg" required>
                                <option value="">Select rating</option>
                                <% for(int i = 1; i <= 5; i++) { %>
                                    <option value="<%=i%>"><%=i%>/5</option>
                                <% } %>
                            </select>
                        </div>
                        <div>
                            <label class="block text-sm font-medium text-gray-700 mb-2">
                                Punctuality <span class="text-red-500">*</span>
                            </label>
                            <select name="punctuality" class="w-full p-2 border rounded-lg" required>
                                <option value="">Select rating</option>
                                <% for(int i = 1; i <= 5; i++) { %>
                                    <option value="<%=i%>"><%=i%>/5</option>
                                <% } %>
                            </select>
                        </div>
                        <div>
                            <label class="block text-sm font-medium text-gray-700 mb-2">
                                Value <span class="text-red-500">*</span>
                            </label>
                            <select name="value" class="w-full p-2 border rounded-lg" required>
                                <option value="">Select rating</option>
                                <% for(int i = 1; i <= 5; i++) { %>
                                    <option value="<%=i%>"><%=i%>/5</option>
                                <% } %>
                            </select>
                        </div>
                    </div>

                    <!-- Feedback Type -->
                    <div>
                        <label class="block text-sm font-medium text-gray-700 mb-2">
                            Feedback Type <span class="text-red-500">*</span>
                        </label>
                        <select name="feedbackType" class="w-full p-2 border rounded-lg" required>
                            <option value="">Select type</option>
                            <option value="compliment">Compliment</option>
                            <option value="suggestion">Suggestion</option>
                            <option value="complaint">Complaint</option>
                            <option value="general">General Feedback</option>
                        </select>
                    </div>

                    <!-- Comments -->
                    <div>
                        <label class="block text-sm font-medium text-gray-700 mb-2">
                            Comments <span class="text-red-500">*</span>
                        </label>
                        <textarea 
                            name="comments" 
                            rows="4" 
                            class="w-full p-3 border rounded-lg resize-none"
                            placeholder="Please share your experience with our service..."
                            required
                            minlength="10"
                            maxlength="1000"
                        ></textarea>
                        <p class="text-sm text-gray-500 mt-1">Minimum 10 characters, maximum 1000 characters</p>
                    </div>

                    <!-- Would Recommend -->
                    <div>
                        <label class="flex items-center space-x-3">
                            <input type="checkbox" name="wouldRecommend" class="rounded border-gray-300 text-yellow-400 focus:ring-yellow-400">
                            <span class="text-sm text-gray-700">I would recommend this service to others</span>
                        </label>
                    </div>

                    <!-- Buttons -->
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

    <%@ include file="../common/footer.jsp" %>

    <script>
        // Optional: Add client-side validation if needed
        document.querySelector('form').addEventListener('submit', function(e) {
            const rating = document.querySelector('input[name="rating"]:checked');
            if (!rating) {
                e.preventDefault();
                alert('Please provide an overall rating');
            }
        });
    </script>
</body>
</html>