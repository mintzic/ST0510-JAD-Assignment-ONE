<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Feedback - JanitorPro</title>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
    <style>
        .rating-star {
            @apply w-8 h-8 cursor-pointer text-gray-300;
        }
        .rating-star.active {
            @apply text-yellow-400;
        }
    </style>
</head>
<body class="bg-gray-50">
<%@ include file="../common/navigation_public.jsp" %>
<main class="container mx-auto px-4 py-7">
    <div class="max-w-4xl mx-auto">
        <!-- Recent Bookings to Review -->
        <section class="mb-12">
            <h2 class="text-2xl font-bold mb-6">Recent Services to Review</h2>
            <div class="grid grid-cols-1 gap-6">
                <% 
                    // TODO: Replace with actual database query
                    class Service {
                        public String name;
                        public String date;
                        public int id;
                        
                        public Service(String name, String date, int id) {
                            this.name = name;
                            this.date = date;
                            this.id = id;
                        }
                    }
                    
                    Service[] recentServices = {
                        new Service("House Cleaning", "Dec 18, 2024", 1),
                        new Service("Office Cleaning", "Dec 11, 2024", 2)
                    };
                    
                    for(Service service : recentServices) {
                %>
                <div class="bg-white rounded-lg p-6 shadow-sm">
                    <div class="flex justify-between items-start mb-4">
                        <div>
                            <h3 class="text-xl font-bold"><%=service.name%></h3>
                            <p class="text-gray-600">Service Date: <%=service.date%></p>
                        </div>
                        <form action="feedbackForm.jsp" method="post">
                            <input type="hidden" name="serviceId" value="<%=service.id%>">
                            <button type="submit" 
                                    class="px-6 py-2 bg-yellow-400 text-black rounded-full hover:bg-yellow-500 transition-colors">
                                Leave Feedback
                            </button>
                        </form>
                    </div>
                </div>
                <% } %>
            </div>
        </section>

        <!-- Your Past Reviews -->
        <section class="mb-12">
            <h2 class="text-2xl font-bold mb-6">Your Past Reviews</h2>
            <div class="grid grid-cols-1 gap-6">
                <% 
                    // TODO: Replace with actual database query
                    class Review {
                        public String serviceName;
                        public String date;
                        public int rating;
                        public String comment;
                        public int cleanliness;
                        public int punctuality;
                        public int value;
                        
                        public Review(String serviceName, String date, int rating, 
                                    String comment, int cleanliness, int punctuality, int value) {
                            this.serviceName = serviceName;
                            this.date = date;
                            this.rating = rating;
                            this.comment = comment;
                            this.cleanliness = cleanliness;
                            this.punctuality = punctuality;
                            this.value = value;
                        }
                    }
                    
                    Review[] userReviews = {
                        new Review("House Cleaning", "Dec 4, 2024", 5, 
                                 "Great service! The cleaner was very professional and thorough.", 5, 5, 4)
                    };
                    
                    for(Review review : userReviews) {
                %>
                <div class="bg-white rounded-lg p-6 shadow-sm">
                    <div class="flex justify-between items-start mb-4">
                        <div>
                            <h3 class="text-xl font-bold"><%=review.serviceName%></h3>
                            <p class="text-gray-600">Service Date: <%=review.date%></p>
                        </div>
                        <div class="flex gap-1">
                            <% for(int i = 0; i < review.rating; i++) { %>
                            <svg class="w-5 h-5 text-yellow-400" fill="currentColor" viewBox="0 0 20 20">
                                <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                            </svg>
                            <% } %>
                        </div>
                    </div>
                    <p class="text-gray-700 mb-4"><%=review.comment%></p>
                    <div class="flex gap-4 text-sm text-gray-500">
                        <span>Cleanliness: <%=review.cleanliness%>/5</span>
                        <span>Punctuality: <%=review.punctuality%>/5</span>
                        <span>Value: <%=review.value%>/5</span>
                    </div>
                </div>
                <% } %>
            </div>
        </section>

        <!-- Other People's Reviews -->
        <section>
            <h2 class="text-2xl font-bold mb-6">Community Reviews</h2>
            <div class="grid grid-cols-1 gap-6">
                <% 
                    // TODO: Replace with actual database query
                    Review[] communityReviews = {
                        new Review("Office Cleaning", "Dec 15, 2024", 4, 
                                 "Very satisfied with the cleaning service. Would recommend!", 4, 5, 4),
                        new Review("House Cleaning", "Dec 14, 2024", 5, 
                                 "Excellent attention to detail. The team was very professional.", 5, 5, 5)
                    };
                    
                    for(Review review : communityReviews) {
                %>
                <div class="bg-white rounded-lg p-6 shadow-sm">
                    <div class="flex justify-between items-start mb-4">
                        <div>
                            <h3 class="text-xl font-bold"><%=review.serviceName%></h3>
                            <p class="text-gray-600">Service Date: <%=review.date%></p>
                        </div>
                        <div class="flex gap-1">
                            <% for(int i = 0; i < review.rating; i++) { %>
                            <svg class="w-5 h-5 text-yellow-400" fill="currentColor" viewBox="0 0 20 20">
                                <path d="M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z"/>
                            </svg>
                            <% } %>
                        </div>
                    </div>
                    <p class="text-gray-700 mb-4"><%=review.comment%></p>
                    <div class="flex gap-4 text-sm text-gray-500">
                        <span>Cleanliness: <%=review.cleanliness%>/5</span>
                        <span>Punctuality: <%=review.punctuality%>/5</span>
                        <span>Value: <%=review.value%>/5</span>
                    </div>
                </div>
                <% } %>
            </div>
        </section>
    </div>
</main>

</body>
</html>